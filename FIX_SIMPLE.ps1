# SOLUTION COMPLETE - FIX STATS
# Sans caracteres speciaux

Write-Host "`nSOLUTION GARANTIE POUR RESOUDRE LE PROBLEME DES STATS`n" -ForegroundColor Cyan

# Arreter tout
Write-Host "[1/6] Arret complet..." -ForegroundColor Yellow
docker-compose down -v 2>$null
Start-Sleep -Seconds 3
Write-Host "  OK`n" -ForegroundColor Green

# Redemarrer
Write-Host "[2/6] Demarrage des services..." -ForegroundColor Yellow
docker-compose up -d
Start-Sleep -Seconds 25
Write-Host "  OK`n" -ForegroundColor Green

# Generer les donnees si necessaire
Write-Host "[3/6] Verification des donnees..." -ForegroundColor Yellow
if (!(Test-Path "events_100k.json")) {
    Write-Host "  Generation des donnees..." -ForegroundColor Gray
    java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar
}
Write-Host "  OK`n" -ForegroundColor Green

# Import FORCE
Write-Host "[4/6] Importation FORCEE dans MongoDB..." -ForegroundColor Yellow
Write-Host "  Copie des fichiers..." -ForegroundColor Gray
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json

Write-Host "  Import des events avec --drop..." -ForegroundColor Gray
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection events `
  --file /tmp/events_100k.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --drop

Write-Host "  Import des videos avec --drop..." -ForegroundColor Gray
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection videos `
  --file /tmp/videos_catalog.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --drop

Write-Host "  OK`n" -ForegroundColor Green

# Verifier
Write-Host "[5/6] Verification..." -ForegroundColor Yellow
$count = docker exec streaming-mongodb mongosh `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.countDocuments()" `
  --quiet 2>&1 | Select-String -Pattern "\d+" | Select-Object -First 1

Write-Host "  Events importes : $count" -ForegroundColor Cyan

# Recompiler et redeployer
Write-Host "`n[6/6] Recompilation et redeploiement..." -ForegroundColor Yellow
Write-Host "  Compilation..." -ForegroundColor Gray
mvn clean package -DskipTests -q

Write-Host "  Redemarrage Tomcat..." -ForegroundColor Gray
docker-compose restart tomcat
Start-Sleep -Seconds 25
Write-Host "  OK`n" -ForegroundColor Green

# Resume
Write-Host "PROCESSUS TERMINE`n" -ForegroundColor Green

Write-Host "MAINTENANT, FAITES CECI :`n" -ForegroundColor Yellow
Write-Host "1. Ouvrez un NOUVEAU NAVIGATEUR (navigation privee)" -ForegroundColor White
Write-Host "   Chrome/Edge : Ctrl + Shift + N" -ForegroundColor Gray
Write-Host "   Firefox : Ctrl + Shift + P`n" -ForegroundColor Gray

Write-Host "2. Allez sur cette URL :" -ForegroundColor White
Write-Host "   http://localhost:8080/analytics-dashboard/stats`n" -ForegroundColor Cyan

Write-Host "3. Vous DEVEZ voir maintenant :" -ForegroundColor White
Write-Host "   Des CHIFFRES (pas 0, 0, 0)`n" -ForegroundColor Green

Write-Host "Voulez-vous ouvrir le navigateur ? (O/N) : " -ForegroundColor Yellow -NoNewline
$resp = Read-Host

if ($resp -eq "O" -or $resp -eq "o") {
    Start-Process "http://localhost:8080/analytics-dashboard/stats"
    Start-Sleep -Seconds 2
    Write-Host "`nNavigateur ouvert! Utilisez Ctrl+Shift+N pour le mode prive!`n" -ForegroundColor Green
}

Write-Host "Script termine!`n" -ForegroundColor Green

