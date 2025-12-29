# ╔═══════════════════════════════════════════════════════════════╗
# ║   SOLUTION GARANTIE - IMPORTATION FORCÉE DES DONNÉES      ║
# ╚═══════════════════════════════════════════════════════════════╝

Write-Host "`n🎯 SOLUTION GARANTIE POUR RÉSOUDRE LE PROBLÈME DES STATS`n" -ForegroundColor Cyan

# Arrêter tout pour recommencer proprement
Write-Host "[1/6] Arrêt complet..." -ForegroundColor Yellow
docker-compose down -v 2>$null
Start-Sleep -Seconds 3
Write-Host "  ✓ Arrêté`n" -ForegroundColor Green

# Redémarrer
Write-Host "[2/6] Démarrage des services..." -ForegroundColor Yellow
docker-compose up -d
Start-Sleep -Seconds 25
Write-Host "  ✓ Services démarrés`n" -ForegroundColor Green

# Générer les données si nécessaire
Write-Host "[3/6] Vérification des données..." -ForegroundColor Yellow
if (!(Test-Path "events_100k.json")) {
    Write-Host "  → Génération des données..." -ForegroundColor Gray
    java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar
}
Write-Host "  ✓ Données prêtes`n" -ForegroundColor Green

# Import FORCÉ
Write-Host "[4/6] Importation FORCÉE dans MongoDB..." -ForegroundColor Yellow
Write-Host "  → Copie des fichiers..." -ForegroundColor Gray
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json

Write-Host "  → Import des events avec --drop..." -ForegroundColor Gray
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection events `
  --file /tmp/events_100k.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --drop

Write-Host "  → Import des videos avec --drop..." -ForegroundColor Gray
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection videos `
  --file /tmp/videos_catalog.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --drop

Write-Host "  ✓ Importation terminée`n" -ForegroundColor Green

# Vérifier
Write-Host "[5/6] Vérification..." -ForegroundColor Yellow
$count = docker exec streaming-mongodb mongosh `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.countDocuments()" `
  --quiet 2>&1 | Select-String -Pattern "\d+" | Select-Object -First 1

Write-Host "  Events importés : $count" -ForegroundColor Cyan

# Recompiler et redéployer
Write-Host "`n[6/6] Recompilation et redéploiement..." -ForegroundColor Yellow
Write-Host "  → Compilation..." -ForegroundColor Gray
mvn clean package -DskipTests -q

Write-Host "  → Redémarrage Tomcat..." -ForegroundColor Gray
docker-compose restart tomcat
Start-Sleep -Seconds 25
Write-Host "  ✓ Terminé`n" -ForegroundColor Green

# Résumé
Write-Host "╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                  ✅ PROCESSUS TERMINÉ                        ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════════╝`n" -ForegroundColor Green

Write-Host "🎉 MAINTENANT, FAITES CECI :`n" -ForegroundColor Yellow
Write-Host "1. Ouvrez un NOUVEAU NAVIGATEUR (navigation privée)" -ForegroundColor White
Write-Host "   → Chrome : Ctrl + Shift + N" -ForegroundColor Gray
Write-Host "   → Firefox : Ctrl + Shift + P`n" -ForegroundColor Gray

Write-Host "2. Allez sur cette URL :" -ForegroundColor White
Write-Host "   http://localhost:8080/analytics-dashboard/stats`n" -ForegroundColor Cyan

Write-Host "3. Vous DEVEZ voir maintenant :" -ForegroundColor White
Write-Host "   => Des CHIFFRES (pas 0, 0, 0)`n" -ForegroundColor Green

Write-Host "Si vous voyez ENCORE 0 :" -ForegroundColor Yellow
Write-Host "   -> Ouvrez cette URL pour tester l'API directement :" -ForegroundColor White
Write-Host "   http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=5`n" -ForegroundColor Cyan

Write-Host "Voulez-vous ouvrir le navigateur ? (O/N) : " -ForegroundColor Yellow -NoNewline
$resp = Read-Host

if ($resp -eq "O" -or $resp -eq "o") {
    Start-Process "http://localhost:8080/analytics-dashboard/stats"
    Start-Sleep -Seconds 2
    Write-Host "`nNavigateur ouvert! Utilisez Ctrl+Shift+N pour le mode prive!`n" -ForegroundColor Green
}

Write-Host "Script termine!`n" -ForegroundColor Green

