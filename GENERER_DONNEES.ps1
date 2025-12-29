# ===================================================================
#  SCRIPT DE GÉNÉRATION ET IMPORTATION DES DONNÉES
# ===================================================================

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  STREAMING ANALYTICS - GÉNÉRATEUR DE DONNÉES" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

# Étape 1 : Vérifier Java
Write-Host "[1/4] Vérification de Java..." -ForegroundColor Yellow
$javaVersion = java -version 2>&1 | Select-Object -First 1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Java est installé : $javaVersion" -ForegroundColor Green
} else {
    Write-Host "  ✗ Java n'est pas installé!" -ForegroundColor Red
    Write-Host "  Téléchargez Java depuis : https://adoptium.net/" -ForegroundColor Yellow
    exit 1
}

# Étape 2 : Vérifier le JAR
Write-Host "`n[2/4] Vérification du générateur..." -ForegroundColor Yellow
$jarPath = "data-generator\target\data-generator-1.0-SNAPSHOT.jar"

if (Test-Path $jarPath) {
    Write-Host "  ✓ Générateur trouvé : $jarPath" -ForegroundColor Green
} else {
    Write-Host "  ✗ Générateur non trouvé!" -ForegroundColor Red
    Write-Host "  Compilation en cours..." -ForegroundColor Yellow

    mvn clean package -pl data-generator -q

    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Compilation réussie" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Erreur de compilation" -ForegroundColor Red
        exit 1
    }
}

# Étape 3 : Générer les données
Write-Host "`n[3/4] Génération des données..." -ForegroundColor Yellow
Write-Host "  Cela peut prendre 1-2 minutes...`n" -ForegroundColor Gray

java -jar $jarPath

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n  ✓ Données générées avec succès!" -ForegroundColor Green
} else {
    Write-Host "`n  ✗ Erreur lors de la génération" -ForegroundColor Red
    exit 1
}

# Vérifier les fichiers créés
Write-Host "`n[4/4] Vérification des fichiers..." -ForegroundColor Yellow
$files = @("events_100k.json", "videos_catalog.json")

foreach ($file in $files) {
    if (Test-Path $file) {
        $size = (Get-Item $file).Length / 1MB
        Write-Host "  ✓ $file créé (${size:N2} MB)" -ForegroundColor Green
    } else {
        Write-Host "  ✗ $file non trouvé" -ForegroundColor Red
    }
}

# Étape 5 : Copier les fichiers dans le conteneur MongoDB
Write-Host "`n[5/5] Copie des fichiers dans le conteneur MongoDB..." -ForegroundColor Yellow

# Vérifier si le conteneur MongoDB existe
$mongoRunning = docker ps --filter "name=streaming-mongodb" --format "{{.Names}}" 2>$null

if ($mongoRunning -eq "streaming-mongodb") {
    Write-Host "  ✓ Conteneur MongoDB trouvé" -ForegroundColor Green

    # Copier les fichiers dans le conteneur
    Write-Host "  Copie de events_100k.json..." -ForegroundColor Gray
    docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json

    Write-Host "  Copie de videos_catalog.json..." -ForegroundColor Gray
    docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json

    Write-Host "  ✓ Fichiers copiés dans le conteneur" -ForegroundColor Green
} else {
    Write-Host "  ✗ Conteneur MongoDB non trouvé ou arrêté" -ForegroundColor Red
    Write-Host "  Lancez d'abord : docker-compose up -d" -ForegroundColor Yellow
}

# Afficher les commandes d'importation
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  PROCHAINES ÉTAPES" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

Write-Host "Pour importer les données dans MongoDB, exécutez :`n" -ForegroundColor Yellow

Write-Host "# Importer les événements :" -ForegroundColor Gray
Write-Host "docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin`n" -ForegroundColor White

Write-Host "# Importer le catalogue vidéo :" -ForegroundColor Gray
Write-Host "docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin`n" -ForegroundColor White

Write-Host "# Vérifier l'importation :" -ForegroundColor Gray
Write-Host "docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval 'use streaming_analytics; db.events.countDocuments()'" -ForegroundColor White

Write-Host "`n============================================`n" -ForegroundColor Cyan

# Proposer d'importer automatiquement
Write-Host "Voulez-vous importer les données maintenant ? (O/N)" -ForegroundColor Yellow
$response = Read-Host

if ($response -eq "O" -or $response -eq "o") {
    Write-Host "`nImportation des événements..." -ForegroundColor Yellow
    docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

    Write-Host "`nImportation du catalogue vidéo..." -ForegroundColor Yellow
    docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

    Write-Host "`n✅ Importation terminée!" -ForegroundColor Green

    # Vérifier
    Write-Host "`nNombre d'événements importés :" -ForegroundColor Yellow
    docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet
}

Write-Host "`n✅ Processus terminé!`n" -ForegroundColor Green

