@echo off
chcp 65001 >nul
echo.
echo ╔═══════════════════════════════════════════════════════════╗
echo ║     IMPORTATION DES DONNÉES DANS MONGODB               ║
echo ╚═══════════════════════════════════════════════════════════╝
echo.

REM Vérifier si les fichiers existent
if not exist "events_100k.json" (
    echo ✗ events_100k.json n'existe pas!
    echo.
    echo Génération des données...
    java -jar data-generator\target\data-generator-1.0-SNAPSHOT.jar
    echo.
)

if not exist "videos_catalog.json" (
    echo ✗ videos_catalog.json n'existe pas!
    echo   Relancez ce script après la génération.
    pause
    exit /b 1
)

echo [1/4] Vérification de MongoDB...
docker ps | findstr "streaming-mongodb" >nul
if %ERRORLEVEL% NEQ 0 (
    echo ✗ MongoDB n'est pas démarré!
    echo.
    echo Démarrage de MongoDB...
    docker-compose up -d mongodb
    echo Attente de 10 secondes...
    timeout /t 10 /nobreak >nul
)

echo ✓ MongoDB est démarré
echo.

echo [2/4] Copie des fichiers dans le conteneur...
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json
echo ✓ Fichiers copiés
echo.

echo [3/4] Importation des événements (100 000)...
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin --drop
echo.

echo [4/4] Importation du catalogue vidéo (10 000)...
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin --drop
echo.

echo ═══════════════════════════════════════════════════════════
echo   VÉRIFICATION
echo ═══════════════════════════════════════════════════════════
echo.

echo Nombre d'événements importés :
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet

echo.
echo Nombre de vidéos importées :
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.videos.countDocuments()" --quiet

echo.
echo ═══════════════════════════════════════════════════════════
echo   PROCHAINES ÉTAPES
echo ═══════════════════════════════════════════════════════════
echo.
echo Les données sont maintenant dans MongoDB!
echo.
echo Si les stats affichent toujours 0 :
echo.
echo 1. Recompilez le projet :
echo    mvn clean package
echo.
echo 2. Redémarrez Tomcat :
echo    docker-compose restart tomcat
echo.
echo 3. Attendez 20 secondes puis ouvrez :
echo    http://localhost:8080/analytics-dashboard/stats
echo.
echo 4. Videz le cache du navigateur : Ctrl + F5
echo.
pause

