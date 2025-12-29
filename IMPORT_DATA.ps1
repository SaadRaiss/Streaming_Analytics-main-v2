# Import rapide des donnees

Write-Host "Import des donnees dans MongoDB..." -ForegroundColor Cyan

# Import events
Write-Host "Import des evenements..." -ForegroundColor Yellow
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker exec streaming-mongodb mongoimport --uri="mongodb://admin:admin123@localhost:27017/streaming_analytics?authSource=admin" --collection=events --file=/tmp/events_100k.json --jsonArray --drop

# Create videos catalog
Write-Host "Creation du catalogue videos..." -ForegroundColor Yellow
$mongoCommand = @"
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
print('Videos created:', db.videos.countDocuments());
"@

docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval $mongoCommand

# Verify
Write-Host "Verification..." -ForegroundColor Yellow
$verifyCommand = @"
print('Events:', db.events.countDocuments());
print('Videos:', db.videos.countDocuments());
print('Users:', db.events.distinct('userId').length);
"@

docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval $verifyCommand

Write-Host ""
Write-Host "Import termine!" -ForegroundColor Green

