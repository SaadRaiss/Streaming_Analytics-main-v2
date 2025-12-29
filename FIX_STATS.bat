@echo off
echo ========================================
echo   FIX COMPLET - STATISTIQUES A ZERO
echo ========================================
echo.

echo Etape 1: Import des donnees MongoDB...
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker exec streaming-mongodb mongoimport --uri="mongodb://admin:admin123@localhost:27017/streaming_analytics?authSource=admin" --collection=events --file=/tmp/events_100k.json --jsonArray --drop

echo.
echo Etape 2: Creation du catalogue videos...
docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval "db.videos.drop(); for (let i = 1; i <= 100; i++) { db.videos.insertOne({ videoId: 'video_' + i.toString().padStart(3, '0'), title: 'Video Title ' + i, category: ['Tech', 'Gaming', 'Music', 'Education', 'Entertainment'][i %% 5], duration: Math.floor(Math.random() * 3600) + 300, uploadDate: new Date() }); } print('Videos:', db.videos.countDocuments());"

echo.
echo Etape 3: Verification des donnees...
docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --quiet --eval "print('Events:', db.events.countDocuments()); print('Videos:', db.videos.countDocuments()); print('Users:', db.events.distinct('userId').length);"

echo.
echo Etape 4: Redemarrage de Tomcat...
docker restart streaming-tomcat

echo.
echo Attente du demarrage de Tomcat (30 secondes)...
timeout /t 30 /nobreak

echo.
echo ========================================
echo   CONFIGURATION TERMINEE
echo ========================================
echo.
echo Testez maintenant:
echo 1. http://localhost:8080/analytics-dashboard/stats
echo 2. http://localhost:8080/analytics-api/api/v1/analytics/stats
echo 3. http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10
echo.
echo Si les stats affichent toujours 0:
echo - Videz le cache du navigateur (Ctrl+Shift+Delete)
echo - Utilisez le mode incognito
echo.
pause

