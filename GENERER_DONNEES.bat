@echo off
chcp 65001 >nul
echo.
echo ============================================
echo   STREAMING ANALYTICS - GÉNÉRATEUR DE DONNÉES
echo ============================================
echo.

REM Étape 1 : Vérifier Java
echo [1/4] Vérification de Java...
java -version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   ✓ Java est installé
) else (
    echo   ✗ Java n'est pas installé!
    echo   Téléchargez Java depuis : https://adoptium.net/
    pause
    exit /b 1
)

REM Étape 2 : Vérifier le JAR
echo.
echo [2/4] Vérification du générateur...
if exist "data-generator\target\data-generator-1.0-SNAPSHOT.jar" (
    echo   ✓ Générateur trouvé
) else (
    echo   ✗ Générateur non trouvé! Compilation en cours...
    call mvn clean package -pl data-generator -q
    if %ERRORLEVEL% EQU 0 (
        echo   ✓ Compilation réussie
    ) else (
        echo   ✗ Erreur de compilation
        pause
        exit /b 1
    )
)

REM Étape 3 : Générer les données
echo.
echo [3/4] Génération des données...
echo   Cela peut prendre 1-2 minutes...
echo.
java -jar data-generator\target\data-generator-1.0-SNAPSHOT.jar
if %ERRORLEVEL% EQU 0 (
    echo.
    echo   ✓ Données générées avec succès!
) else (
    echo.
    echo   ✗ Erreur lors de la génération
    pause
    exit /b 1
)

REM Vérifier les fichiers créés
echo.
echo [4/4] Vérification des fichiers...
if exist "events_100k.json" (
    echo   ✓ events_100k.json créé
) else (
    echo   ✗ events_100k.json non trouvé
)

if exist "videos_catalog.json" (
    echo   ✓ videos_catalog.json créé
) else (
    echo   ✗ videos_catalog.json non trouvé
)

REM Étape 5 : Copier dans MongoDB
echo.
echo [5/5] Copie des fichiers dans le conteneur MongoDB...
docker ps --filter "name=streaming-mongodb" --format "{{.Names}}" 2>nul | findstr "streaming-mongodb" >nul
if %ERRORLEVEL% EQU 0 (
    echo   ✓ Conteneur MongoDB trouvé

    echo   Copie de events_100k.json...
    docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json

    echo   Copie de videos_catalog.json...
    docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json

    echo   ✓ Fichiers copiés dans le conteneur
) else (
    echo   ✗ Conteneur MongoDB non trouvé ou arrêté
    echo   Lancez d'abord : docker-compose up -d
)

REM Afficher les commandes d'importation
echo.
echo ============================================
echo   PROCHAINES ÉTAPES
echo ============================================
echo.
echo Pour importer les données dans MongoDB, exécutez :
echo.
echo # Importer les événements :
echo docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin
echo.
echo # Importer le catalogue vidéo :
echo docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin
echo.
echo # Vérifier l'importation :
echo docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()"
echo.
echo ============================================
echo.

REM Proposer d'importer automatiquement
set /p IMPORT="Voulez-vous importer les données maintenant ? (O/N) : "
if /i "%IMPORT%"=="O" (
    echo.
    echo Importation des événements...
    docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

    echo.
    echo Importation du catalogue vidéo...
    docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

    echo.
    echo ✅ Importation terminée!

    echo.
    echo Nombre d'événements importés :
    docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet
)

echo.
echo ✅ Processus terminé!
echo.
pause

