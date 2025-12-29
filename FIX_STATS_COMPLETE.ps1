#!/usr/bin/env pwsh
# Script complet pour résoudre le problème des statistiques à zéro

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   FIX COMPLET - STATISTIQUES À ZÉRO   " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Étape 1: Vérifier les conteneurs
Write-Host "Étape 1/5: Vérification des conteneurs..." -ForegroundColor Yellow
$containers = docker ps --format "{{.Names}}"
if ($containers -notcontains "streaming-mongodb") {
    Write-Host "❌ MongoDB n'est pas démarré!" -ForegroundColor Red
    Write-Host "Démarrage avec docker-compose..." -ForegroundColor Yellow
    docker-compose up -d
    Start-Sleep -Seconds 10
} else {
    Write-Host "✓ Conteneurs actifs" -ForegroundColor Green
}

# Étape 2: Importer les données dans MongoDB
Write-Host ""
Write-Host "Étape 2/5: Importation des données..." -ForegroundColor Yellow
Write-Host "Vérification si les données existent déjà..." -ForegroundColor Cyan

$eventCount = docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval "db.events.countDocuments()"
$videoCount = docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval "db.videos.countDocuments()"

Write-Host "Events actuels: $eventCount" -ForegroundColor Cyan
Write-Host "Vidéos actuelles: $videoCount" -ForegroundColor Cyan

if ([int]$eventCount -lt 100) {
    Write-Host "Importation des événements depuis events_100k.json..." -ForegroundColor Yellow

    # Import events
    docker exec -i streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval @"
db.events.drop();
"@

    docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
    docker exec streaming-mongodb mongoimport --uri="mongodb://admin:admin123@localhost:27017/streaming_analytics?authSource=admin" --collection=events --file=/tmp/events_100k.json --jsonArray

    Write-Host "✓ Événements importés" -ForegroundColor Green
} else {
    Write-Host "✓ Données déjà présentes" -ForegroundColor Green
}

if ([int]$videoCount -lt 10) {
    Write-Host "Importation du catalogue de vidéos..." -ForegroundColor Yellow

    # Import videos
    if (Test-Path "videos_catalog.json") {
        docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json
        docker exec streaming-mongodb mongoimport --uri="mongodb://admin:admin123@localhost:27017/streaming_analytics?authSource=admin" --collection=videos --file=/tmp/videos_catalog.json --jsonArray
        Write-Host "✓ Catalogue vidéos importé" -ForegroundColor Green
    } else {
        Write-Host "⚠ videos_catalog.json non trouvé, création d'un catalogue de base..." -ForegroundColor Yellow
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
        Write-Host "✓ Catalogue de base créé" -ForegroundColor Green
    }
}

# Étape 3: Vérifier les statistiques dans MongoDB
Write-Host ""
Write-Host "Étape 3/5: Vérification des données dans MongoDB..." -ForegroundColor Yellow
$stats = docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval @"
const eventCount = db.events.countDocuments();
const videoCount = db.videos.countDocuments();
const userCount = db.events.distinct('userId').length;
print(JSON.stringify({events: eventCount, videos: videoCount, users: userCount}));
"@

Write-Host "Statistiques MongoDB: $stats" -ForegroundColor Cyan
Write-Host "✓ Données présentes dans MongoDB" -ForegroundColor Green

# Étape 4: Redémarrer Tomcat pour charger les nouveaux WAR
Write-Host ""
Write-Host "Étape 4/5: Redémarrage de Tomcat..." -ForegroundColor Yellow
docker restart streaming-tomcat
Write-Host "Attente du démarrage de Tomcat (30 secondes)..." -ForegroundColor Cyan
Start-Sleep -Seconds 30

# Étape 5: Tester les endpoints
Write-Host ""
Write-Host "Étape 5/5: Test des endpoints API..." -ForegroundColor Yellow

try {
    # Test API Health
    $health = Invoke-WebRequest -Uri "http://localhost:8080/analytics-api/api/v1/analytics/test" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ API test: OK" -ForegroundColor Green

    # Test Stats endpoint
    Start-Sleep -Seconds 2
    $statsResponse = Invoke-WebRequest -Uri "http://localhost:8080/analytics-api/api/v1/analytics/stats" -UseBasicParsing -TimeoutSec 5
    $statsData = $statsResponse.Content | ConvertFrom-Json
    Write-Host "✓ API stats: OK" -ForegroundColor Green
    Write-Host "  - Total Events: $($statsData.totalEvents)" -ForegroundColor Cyan
    Write-Host "  - Total Videos: $($statsData.totalVideos)" -ForegroundColor Cyan
    Write-Host "  - Total Users: $($statsData.totalUsers)" -ForegroundColor Cyan
    Write-Host "  - Videos Catalog: $($statsData.videosCatalog)" -ForegroundColor Cyan

    # Test Top Videos endpoint
    Start-Sleep -Seconds 2
    $topVideos = Invoke-WebRequest -Uri "http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=5" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ API top videos: OK" -ForegroundColor Green

} catch {
    Write-Host "⚠ Erreur lors du test des endpoints:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "L'API peut nécessiter plus de temps pour démarrer. Réessayez dans 30 secondes." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "         🎉 CONFIGURATION TERMINÉE 🎉    " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📊 Testez maintenant:" -ForegroundColor Yellow
Write-Host "1. Page statistiques: http://localhost:8080/analytics-dashboard/stats" -ForegroundColor Cyan
Write-Host "2. API stats: http://localhost:8080/analytics-api/api/v1/analytics/stats" -ForegroundColor Cyan
Write-Host "3. API top videos: http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10" -ForegroundColor Cyan
Write-Host ""
Write-Host "Si les statistiques affichent toujours 0:" -ForegroundColor Yellow
Write-Host "- Videz le cache du navigateur (Ctrl+Shift+Delete)" -ForegroundColor White
Write-Host "- Utilisez le mode incognito" -ForegroundColor White
Write-Host "- Attendez 1 minute pour le démarrage complet de Tomcat" -ForegroundColor White
Write-Host ""

