@echo off
chcp 65001 >nul
cls
echo.
echo ╔═══════════════════════════════════════════════════════════════════╗
echo ║                                                                   ║
echo ║    🔍 DEBUG COMPLET - POURQUOI LES STATS AFFICHENT 0           ║
echo ║                                                                   ║
echo ╚═══════════════════════════════════════════════════════════════════╝
echo.

echo [TEST 1/10] Vérification de Docker...
docker --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo    ✓ Docker fonctionne
) else (
    echo    ✗ Docker ne fonctionne pas!
    pause
    exit /b 1
)
echo.

echo [TEST 2/10] Vérification des conteneurs...
docker ps | findstr "streaming-mongodb" >nul
if %ERRORLEVEL% EQU 0 (
    echo    ✓ MongoDB est démarré
) else (
    echo    ✗ MongoDB n'est PAS démarré!
    echo    → Démarrage en cours...
    docker-compose up -d mongodb
    timeout /t 15 /nobreak >nul
)

docker ps | findstr "streaming-tomcat" >nul
if %ERRORLEVEL% EQU 0 (
    echo    ✓ Tomcat est démarré
) else (
    echo    ✗ Tomcat n'est PAS démarré!
    echo    → Démarrage en cours...
    docker-compose up -d tomcat
    timeout /t 15 /nobreak >nul
)
echo.

echo [TEST 3/10] Test de connexion à MongoDB...
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "db.version()" --quiet >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo    ✓ Connexion MongoDB réussie
) else (
    echo    ✗ Impossible de se connecter à MongoDB!
    pause
    exit /b 1
)
echo.

echo [TEST 4/10] Vérification des bases de données...
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "show dbs" --quiet 2>nul | findstr "streaming_analytics" >nul
if %ERRORLEVEL% EQU 0 (
    echo    ✓ Base 'streaming_analytics' existe
) else (
    echo    ✗ Base 'streaming_analytics' N'EXISTE PAS!
)
echo.

echo [TEST 5/10] Vérification des collections...
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; show collections" --quiet 2>nul
echo.

echo [TEST 6/10] Comptage des données...
echo    → Comptage des events...
for /f %%i in ('docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet 2^>nul ^| findstr /r "^[0-9]"') do set EVENTS_COUNT=%%i
echo    Events : %EVENTS_COUNT%

echo    → Comptage des videos...
for /f %%i in ('docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.videos.countDocuments()" --quiet 2^>nul ^| findstr /r "^[0-9]"') do set VIDEOS_COUNT=%%i
echo    Videos : %VIDEOS_COUNT%
echo.

if "%EVENTS_COUNT%"=="0" (
    echo    ✗ PROBLÈME : Aucune donnée dans MongoDB!
    echo    → Les données doivent être importées!
    echo.
    goto :IMPORT_DATA
) else (
    echo    ✓ Les données sont dans MongoDB
)
echo.

echo [TEST 7/10] Afficher un événement exemple...
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.findOne()" --quiet 2>nul
echo.

echo [TEST 8/10] Vérification des WAR déployés...
docker exec streaming-tomcat ls -la /usr/local/tomcat/webapps/ 2>nul | findstr "analytics"
echo.

echo [TEST 9/10] Test des URLs...
echo    → Test de l'API Health...
curl -s http://localhost:8080/analytics-api/api/v1/analytics/health 2>nul | findstr "healthy" >nul
if %ERRORLEVEL% EQU 0 (
    echo    ✓ API fonctionne
) else (
    echo    ✗ API ne répond pas correctement
)

echo    → Test de la page stats...
curl -s http://localhost:8080/analytics-dashboard/stats 2>nul | findstr "REAL-TIME STATISTICS" >nul
if %ERRORLEVEL% EQU 0 (
    echo    ✓ Page stats accessible
) else (
    echo    ✗ Page stats inaccessible
)
echo.

echo [TEST 10/10] Vérification des logs Tomcat...
echo    → Logs récents de Tomcat:
docker logs streaming-tomcat 2>&1 | findstr /i "error exception failed" | findstr /v "INFO" | tail -5
echo.

echo ═══════════════════════════════════════════════════════════════════
echo   DIAGNOSTIC TERMINÉ
echo ═══════════════════════════════════════════════════════════════════
echo.

if "%EVENTS_COUNT%"=="0" (
    echo 🔴 PROBLÈME TROUVÉ : MongoDB ne contient AUCUNE donnée!
    echo.
    echo SOLUTION : Les données doivent être importées
    goto :IMPORT_DATA
) else (
    echo ✅ Les données sont dans MongoDB (%EVENTS_COUNT% events)
    echo.
    echo Si les stats affichent toujours 0, c'est un problème de CACHE:
    echo    1. Appuyez sur Ctrl + Shift + Delete
    echo    2. Effacez le cache
    echo    3. Relancez : http://localhost:8080/analytics-dashboard/stats
    echo    4. OU utilisez le mode navigation privée
    echo.
    echo Si ça ne marche toujours pas, recompilez :
    echo    mvn clean package
    echo    docker-compose restart tomcat
    echo.
)

pause
exit /b 0

:IMPORT_DATA
echo.
echo ═══════════════════════════════════════════════════════════════════
echo   IMPORTATION DES DONNÉES
echo ═══════════════════════════════════════════════════════════════════
echo.

if not exist "events_100k.json" (
    echo ✗ events_100k.json n'existe pas!
    echo    → Génération en cours...
    java -jar data-generator\target\data-generator-1.0-SNAPSHOT.jar
    if %ERRORLEVEL% NEQ 0 (
        echo    ✗ Erreur de génération!
        pause
        exit /b 1
    )
)

echo [1/3] Copie des fichiers dans MongoDB...
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json 2>nul
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json 2>nul
echo    ✓ Fichiers copiés
echo.

echo [2/3] Importation dans MongoDB...
echo    → Importation events (100 000)...
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin --drop 2>nul

echo    → Importation videos (10 000)...
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin --drop 2>nul
echo    ✓ Importation terminée
echo.

echo [3/3] Vérification...
for /f %%i in ('docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet 2^>nul ^| findstr /r "^[0-9]"') do set NEW_COUNT=%%i
echo    ✓ Nombre d'événements : %NEW_COUNT%
echo.

if "%NEW_COUNT%"=="100000" (
    echo ✅ DONNÉES IMPORTÉES AVEC SUCCÈS!
    echo.
    echo Maintenant, recompilez le projet :
    echo    mvn clean package
    echo    docker-compose restart tomcat
    echo.
    echo Puis ouvrez : http://localhost:8080/analytics-dashboard/stats
    echo Et appuyez sur Ctrl + F5
    echo.
) else (
    echo ✗ Problème d'importation!
)

pause

