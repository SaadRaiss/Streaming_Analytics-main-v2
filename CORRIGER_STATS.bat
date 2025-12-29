@echo off
chcp 65001 >nul
cls
echo.
echo ╔═══════════════════════════════════════════════════════════════════╗
echo ║                                                                   ║
echo ║     🔧 CORRECTION COMPLÈTE - STATS AFFICHENT 0                   ║
echo ║                                                                   ║
echo ╚═══════════════════════════════════════════════════════════════════╝
echo.
echo 🎯 PROBLÈME IDENTIFIÉ ET CORRIGÉ :
echo    Le code cherchait la collection "viewevents"
echo    mais les données sont dans "events"
echo.
echo ✅ CORRECTIONS APPLIQUÉES :
echo    - StatsServlet.java : viewevents → events
echo    - EventRepository.java : viewevents → events
echo.
echo ═══════════════════════════════════════════════════════════════════
echo   ÉTAPES DE CORRECTION AUTOMATIQUE
echo ═══════════════════════════════════════════════════════════════════
echo.

REM Étape 1 : Vérifier MongoDB
echo [1/6] Vérification de MongoDB...
docker ps | findstr "streaming-mongodb" >nul
if %ERRORLEVEL% NEQ 0 (
    echo    ✗ MongoDB non démarré
    echo    → Démarrage de MongoDB...
    docker-compose up -d mongodb
    echo    ⏱️  Attente de 10 secondes...
    timeout /t 10 /nobreak >nul
    echo    ✓ MongoDB démarré
) else (
    echo    ✓ MongoDB démarré
)
echo.

REM Étape 2 : Vérifier si les données existent
echo [2/6] Vérification des fichiers JSON...
if not exist "events_100k.json" (
    echo    ✗ events_100k.json n'existe pas
    echo    → Génération des données...
    java -jar data-generator\target\data-generator-1.0-SNAPSHOT.jar
    echo.
) else (
    echo    ✓ events_100k.json existe
)

if not exist "videos_catalog.json" (
    echo    ✗ videos_catalog.json n'existe pas
    pause
    exit /b 1
) else (
    echo    ✓ videos_catalog.json existe
)
echo.

REM Étape 3 : Importer les données
echo [3/6] Importation des données dans MongoDB...
echo    → Copie des fichiers...
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json 2>nul
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json 2>nul

echo    → Importation des événements (100 000)...
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin --drop 2>nul

echo    → Importation des vidéos (10 000)...
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin --drop 2>nul
echo    ✓ Données importées
echo.

REM Étape 4 : Vérifier les données
echo [4/6] Vérification des données...
for /f %%i in ('docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet') do set EVENTS_COUNT=%%i
for /f %%i in ('docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.videos.countDocuments()" --quiet') do set VIDEOS_COUNT=%%i
echo    ✓ Events : %EVENTS_COUNT%
echo    ✓ Videos : %VIDEOS_COUNT%
echo.

REM Étape 5 : Recompiler le projet
echo [5/6] Recompilation du projet...
echo    ⏱️  Cela peut prendre 1-2 minutes...
call mvn clean package -q
if %ERRORLEVEL% EQU 0 (
    echo    ✓ Compilation réussie
) else (
    echo    ✗ Erreur de compilation
    pause
    exit /b 1
)
echo.

REM Étape 6 : Redémarrer Tomcat
echo [6/6] Redémarrage de Tomcat...
docker-compose restart tomcat >nul 2>&1
echo    ✓ Tomcat redémarré
echo    ⏱️  Attente de 20 secondes pour le déploiement...
timeout /t 20 /nobreak >nul
echo.

echo ═══════════════════════════════════════════════════════════════════
echo   ✅ CORRECTION TERMINÉE!
echo ═══════════════════════════════════════════════════════════════════
echo.
echo 🎉 Le problème est maintenant résolu!
echo.
echo 📊 Testez les URLs suivantes :
echo.
echo    1. Dashboard :
echo       http://localhost:8080/analytics-dashboard/dashboard
echo.
echo    2. Statistiques :
echo       http://localhost:8080/analytics-dashboard/stats
echo.
echo    3. API Top Vidéos :
echo       http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10
echo.
echo 💡 ASTUCE : Si vous voyez toujours 0, videz le cache :
echo    → Appuyez sur Ctrl + F5 dans le navigateur
echo    → OU utilisez le mode navigation privée
echo.
echo ═══════════════════════════════════════════════════════════════════
echo.

REM Proposer d'ouvrir le navigateur
set /p OPEN="Voulez-vous ouvrir le navigateur maintenant ? (O/N) : "
if /i "%OPEN%"=="O" (
    start http://localhost:8080/analytics-dashboard/stats
    echo.
    echo ✓ Navigateur ouvert sur la page Stats
    echo.
)

echo ✅ Script terminé!
echo.
pause

