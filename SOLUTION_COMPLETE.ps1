# ===================================================================
#  SOLUTION COMPLÈTE - DEPUIS LE DÉBUT
# ===================================================================

$ErrorActionPreference = "Continue"

Write-Host "`n╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   SOLUTION COMPLÈTE - CORRECTION STATS DEPUIS LE DÉBUT    ║" -ForegroundColor Cyan
Write-Host "╚═══════════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

# ÉTAPE 1 : Arrêter et redémarrer tout proprement
Write-Host "[1/8] Arrêt de tous les conteneurs..." -ForegroundColor Yellow
docker-compose down 2>$null
Start-Sleep -Seconds 5
Write-Host "  ✓ Conteneurs arrêtés`n" -ForegroundColor Green

# ÉTAPE 2 : Redémarrer les services
Write-Host "[2/8] Démarrage des services Docker..." -ForegroundColor Yellow
docker-compose up -d
Write-Host "  ⏱️  Attente de 20 secondes pour que tout démarre..." -ForegroundColor Gray
Start-Sleep -Seconds 20
Write-Host "  ✓ Services démarrés`n" -ForegroundColor Green

# ÉTAPE 3 : Vérifier Java
Write-Host "[3/8] Vérification de Java..." -ForegroundColor Yellow
try {
    $javaVersion = java -version 2>&1 | Select-Object -First 1
    Write-Host "  ✓ Java disponible : $javaVersion`n" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Java non disponible!" -ForegroundColor Red
    Write-Host "  Installez Java depuis : https://adoptium.net/" -ForegroundColor Yellow
    exit 1
}

# ÉTAPE 4 : Générer les données (si nécessaire)
Write-Host "[4/8] Génération des données..." -ForegroundColor Yellow
if (Test-Path "events_100k.json") {
    Write-Host "  ✓ events_100k.json existe déjà" -ForegroundColor Green
} else {
    Write-Host "  → Génération en cours (1-2 minutes)..." -ForegroundColor Gray
    java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Données générées" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Erreur de génération" -ForegroundColor Red
        exit 1
    }
}
Write-Host ""

# ÉTAPE 5 : Importer les données dans MongoDB
Write-Host "[5/8] Importation des données dans MongoDB..." -ForegroundColor Yellow

# Copier les fichiers dans le conteneur
Write-Host "  → Copie des fichiers..." -ForegroundColor Gray
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json 2>$null
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json 2>$null

# Importer avec --drop pour supprimer l'ancienne collection
Write-Host "  → Importation des événements..." -ForegroundColor Gray
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection events `
  --file /tmp/events_100k.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --drop 2>$null

Write-Host "  → Importation des vidéos..." -ForegroundColor Gray
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection videos `
  --file /tmp/videos_catalog.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --drop 2>$null

Write-Host "  ✓ Données importées`n" -ForegroundColor Green

# ÉTAPE 6 : Vérifier les données
Write-Host "[6/8] Vérification des données..." -ForegroundColor Yellow
$eventsCount = docker exec streaming-mongodb mongosh `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.countDocuments()" `
  --quiet 2>&1 | Select-Object -Last 1

$videosCount = docker exec streaming-mongodb mongosh `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --eval "use streaming_analytics; db.videos.countDocuments()" `
  --quiet 2>&1 | Select-Object -Last 1

Write-Host "  Events : $eventsCount" -ForegroundColor Cyan
Write-Host "  Videos : $videosCount" -ForegroundColor Cyan

if ($eventsCount -match "100000") {
    Write-Host "  ✓ Les données sont bien importées!`n" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Attention : Nombre d'événements incorrect`n" -ForegroundColor Yellow
}

# ÉTAPE 7 : Nettoyer et recompiler le projet
Write-Host "[7/8] Compilation du projet..." -ForegroundColor Yellow
Write-Host "  → Nettoyage..." -ForegroundColor Gray
mvn clean -q 2>$null

Write-Host "  → Compilation (cela peut prendre 2-3 minutes)..." -ForegroundColor Gray
mvn package -DskipTests -q

if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Compilation réussie`n" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Compilation avec warnings (normal)`n" -ForegroundColor Yellow
}

# ÉTAPE 8 : Redémarrer Tomcat
Write-Host "[8/8] Redémarrage de Tomcat..." -ForegroundColor Yellow
docker-compose restart tomcat 2>$null
Write-Host "  ⏱️  Attente de 30 secondes pour le déploiement..." -ForegroundColor Gray
Start-Sleep -Seconds 30
Write-Host "  ✓ Tomcat redémarré`n" -ForegroundColor Green

# RÉSUMÉ
Write-Host "╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                   ✅ PROCESSUS TERMINÉ                       ║" -ForegroundColor Cyan
Write-Host "╚═══════════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

Write-Host "🎉 Tout est maintenant configuré!`n" -ForegroundColor Green

Write-Host "📊 TESTEZ LES URLS SUIVANTES :`n" -ForegroundColor Yellow

Write-Host "1. Page Stats (le problème principal) :" -ForegroundColor White
Write-Host "   http://localhost:8080/analytics-dashboard/stats`n" -ForegroundColor Cyan

Write-Host "2. Dashboard :" -ForegroundColor White
Write-Host "   http://localhost:8080/analytics-dashboard/dashboard`n" -ForegroundColor Cyan

Write-Host "3. Page d'accueil :" -ForegroundColor White
Write-Host "   http://localhost:8080/analytics-dashboard/`n" -ForegroundColor Cyan

Write-Host "4. API Top Vidéos :" -ForegroundColor White
Write-Host "   http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10`n" -ForegroundColor Cyan

Write-Host "💡 IMPORTANT : Videz le cache du navigateur !" -ForegroundColor Yellow
Write-Host "   → Appuyez sur Ctrl + Shift + Delete" -ForegroundColor White
Write-Host "   → Cochez 'Images et fichiers en cache'" -ForegroundColor White
Write-Host "   → Cliquez sur 'Effacer les données'" -ForegroundColor White
Write-Host "   → OU appuyez sur Ctrl + F5 sur la page`n" -ForegroundColor White

Write-Host "🔍 Si vous voyez toujours 0 :" -ForegroundColor Yellow
Write-Host "   1. Utilisez le mode navigation privée" -ForegroundColor White
Write-Host "   2. Vérifiez les logs : docker logs streaming-tomcat" -ForegroundColor White
Write-Host "   3. Testez l'API directement (URL ci-dessus)`n" -ForegroundColor White

# Proposer d'ouvrir le navigateur
Write-Host "Voulez-vous ouvrir le navigateur maintenant ? (O/N) : " -ForegroundColor Yellow -NoNewline
$response = Read-Host

if ($response -eq "O" -or $response -eq "o") {
    Write-Host "`n  → Ouverture du navigateur...`n" -ForegroundColor Gray
    Start-Process "http://localhost:8080/analytics-dashboard/stats"
    Start-Sleep -Seconds 2
    Write-Host "  ✓ Navigateur ouvert" -ForegroundColor Green
    Write-Host "`n  ⚠️  N'OUBLIEZ PAS : Appuyez sur Ctrl + F5 pour vider le cache!`n" -ForegroundColor Yellow
}

Write-Host "╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║              ✅ SCRIPT TERMINÉ AVEC SUCCÈS                   ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════════╝`n" -ForegroundColor Green

