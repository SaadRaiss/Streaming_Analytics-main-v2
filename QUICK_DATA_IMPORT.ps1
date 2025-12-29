#!/usr/bin/env pwsh
# Import rapide des données

Write-Host "🔄 Importation des données dans MongoDB..." -ForegroundColor Cyan

# Vérifier si les fichiers existent
if (-not (Test-Path "events_100k.json")) {
    Write-Host "❌ events_100k.json non trouvé!" -ForegroundColor Red
    exit 1
}

# Copier et importer events
Write-Host "📥 Import des événements..." -ForegroundColor Yellow
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker exec streaming-mongodb mongoimport --uri="mongodb://admin:admin123@localhost:27017/streaming_analytics?authSource=admin" --collection=events --file=/tmp/events_100k.json --jsonArray --drop

# Import videos catalog
if (Test-Path "videos_catalog.json") {
    Write-Host "📥 Import du catalogue vidéos..." -ForegroundColor Yellow
    docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json
    docker exec streaming-mongodb mongoimport --uri="mongodb://admin:admin123@localhost:27017/streaming_analytics?authSource=admin" --collection=videos --file=/tmp/videos_catalog.json --jsonArray --drop
} else {
    Write-Host "📝 Création du catalogue vidéos..." -ForegroundColor Yellow
    docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval @"
db.videos.drop();
for (let i = 1; i <= 100; i++) {
    db.videos.insertOne({
        videoId: 'video_' + i.toString().padStart(3, '0'),
        title: 'Video Title ' + i,
        category: ['Tech', 'Gaming', 'Music', 'Education', 'Entertainment'][i % 5],
        duration: Math.floor(Math.random() * 3600) + 300,
        uploadDate: new Date()
    });
}
"@
}

# Vérifier
Write-Host "✅ Vérification..." -ForegroundColor Yellow
docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval @"
print('Events:', db.events.countDocuments());
print('Videos:', db.videos.countDocuments());
print('Users uniques:', db.events.distinct('userId').length);
"@

Write-Host ""
Write-Host "✅ Import terminé!" -ForegroundColor Green
Write-Host "Accédez à: http://localhost:8080/analytics-dashboard/stats" -ForegroundColor Cyan

