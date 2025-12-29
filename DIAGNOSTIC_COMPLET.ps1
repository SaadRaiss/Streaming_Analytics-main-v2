# ===================================================================
#  DIAGNOSTIC COMPLET - STREAMING ANALYTICS
# ===================================================================

Write-Host "`n╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║         DIAGNOSTIC COMPLET DU PROJET                      ║" -ForegroundColor Cyan
Write-Host "╚═══════════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

# 1. VÉRIFICATION DOCKER
Write-Host "[1/7] Vérification de Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>&1
    Write-Host "  ✓ Docker installé : $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Docker n'est pas installé ou pas démarré!" -ForegroundColor Red
    Write-Host "  → Démarrez Docker Desktop" -ForegroundColor Yellow
    exit 1
}

# 2. VÉRIFICATION DES CONTENEURS
Write-Host "`n[2/7] Vérification des conteneurs Docker..." -ForegroundColor Yellow
$containers = docker ps --format "{{.Names}}" 2>&1
if ($containers) {
    Write-Host "  Conteneurs en cours d'exécution :" -ForegroundColor Green
    docker ps --format "  - {{.Names}} ({{.Status}})"
} else {
    Write-Host "  ✗ Aucun conteneur en cours d'exécution!" -ForegroundColor Red
    Write-Host "  → Exécutez : docker-compose up -d" -ForegroundColor Yellow
}

# 3. VÉRIFICATION MONGODB
Write-Host "`n[3/7] Vérification de MongoDB..." -ForegroundColor Yellow
$mongoRunning = docker ps --filter "name=streaming-mongodb" --format "{{.Names}}" 2>$null
if ($mongoRunning -eq "streaming-mongodb") {
    Write-Host "  ✓ MongoDB est démarré" -ForegroundColor Green

    # Test de connexion
    Write-Host "  Test de connexion à MongoDB..." -ForegroundColor Gray
    $mongoTest = docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "db.version()" --quiet 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Connexion MongoDB réussie" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Erreur de connexion MongoDB" -ForegroundColor Red
    }
} else {
    Write-Host "  ✗ MongoDB n'est pas démarré" -ForegroundColor Red
    Write-Host "  → Exécutez : docker-compose up -d mongodb" -ForegroundColor Yellow
}

# 4. VÉRIFICATION DES DONNÉES DANS MONGODB
Write-Host "`n[4/7] Vérification des données dans MongoDB..." -ForegroundColor Yellow
if ($mongoRunning -eq "streaming-mongodb") {
    # Compter les événements
    $eventsCount = docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet 2>&1 | Select-Object -Last 1

    # Compter les vidéos
    $videosCount = docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.videos.countDocuments()" --quiet 2>&1 | Select-Object -Last 1

    if ($eventsCount -match '\d+') {
        $eventsNum = [int]($eventsCount -replace '\D', '')
        if ($eventsNum -gt 0) {
            Write-Host "  ✓ Events : $eventsNum" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Events : 0 (aucune donnée!)" -ForegroundColor Red
            Write-Host "  → Les données ne sont pas importées" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  ✗ Impossible de compter les événements" -ForegroundColor Red
    }

    if ($videosCount -match '\d+') {
        $videosNum = [int]($videosCount -replace '\D', '')
        if ($videosNum -gt 0) {
            Write-Host "  ✓ Videos : $videosNum" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Videos : 0 (aucune donnée!)" -ForegroundColor Red
        }
    }
}

# 5. VÉRIFICATION DES FICHIERS JSON
Write-Host "`n[5/7] Vérification des fichiers de données..." -ForegroundColor Yellow
if (Test-Path "events_100k.json") {
    $size = (Get-Item "events_100k.json").Length / 1MB
    Write-Host "  ✓ events_100k.json existe (${size:N2} MB)" -ForegroundColor Green
} else {
    Write-Host "  ✗ events_100k.json n'existe pas" -ForegroundColor Red
    Write-Host "  → Exécutez : .\GENERER_DONNEES.ps1" -ForegroundColor Yellow
}

if (Test-Path "videos_catalog.json") {
    $size = (Get-Item "videos_catalog.json").Length / 1MB
    Write-Host "  ✓ videos_catalog.json existe (${size:N2} MB)" -ForegroundColor Green
} else {
    Write-Host "  ✗ videos_catalog.json n'existe pas" -ForegroundColor Red
}

# 6. VÉRIFICATION TOMCAT
Write-Host "`n[6/7] Vérification de Tomcat..." -ForegroundColor Yellow
$tomcatRunning = docker ps --filter "name=streaming-tomcat" --format "{{.Names}}" 2>$null
if ($tomcatRunning -eq "streaming-tomcat") {
    Write-Host "  ✓ Tomcat est démarré" -ForegroundColor Green
} else {
    Write-Host "  ✗ Tomcat n'est pas démarré" -ForegroundColor Red
    Write-Host "  → Exécutez : docker-compose up -d tomcat" -ForegroundColor Yellow
}

# 7. TEST DES URLS
Write-Host "`n[7/7] Test des URLs..." -ForegroundColor Yellow
$urls = @(
    @{Name="Dashboard"; Url="http://localhost:8080/analytics-dashboard/"},
    @{Name="API Health"; Url="http://localhost:8080/analytics-api/api/v1/analytics/health"}
)

foreach ($urlTest in $urls) {
    try {
        $response = Invoke-WebRequest -Uri $urlTest.Url -TimeoutSec 5 -UseBasicParsing 2>$null
        if ($response.StatusCode -eq 200) {
            Write-Host "  ✓ $($urlTest.Name) : OK" -ForegroundColor Green
        } else {
            Write-Host "  ✗ $($urlTest.Name) : Status $($response.StatusCode)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  ✗ $($urlTest.Name) : Inaccessible" -ForegroundColor Red
    }
}

# RÉSUMÉ ET RECOMMANDATIONS
Write-Host "`n╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║         RÉSUMÉ ET RECOMMANDATIONS                         ║" -ForegroundColor Cyan
Write-Host "╚═══════════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

# Vérifier si les données sont le problème
if ($mongoRunning -eq "streaming-mongodb") {
    $eventsCount = docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()" --quiet 2>&1 | Select-Object -Last 1

    if ($eventsCount -match '^\s*0\s*$' -or $eventsCount -notmatch '\d+') {
        Write-Host "🔴 PROBLÈME IDENTIFIÉ : Les données ne sont pas dans MongoDB!" -ForegroundColor Red
        Write-Host "`nSOLUTION :" -ForegroundColor Yellow
        Write-Host "1. Générez les données (si pas encore fait) :" -ForegroundColor White
        Write-Host "   .\GENERER_DONNEES.ps1`n" -ForegroundColor Gray

        Write-Host "2. OU importez manuellement :" -ForegroundColor White
        Write-Host "   docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json" -ForegroundColor Gray
        Write-Host "   docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json" -ForegroundColor Gray
        Write-Host "   docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin" -ForegroundColor Gray
        Write-Host "   docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin`n" -ForegroundColor Gray
    } else {
        Write-Host "✅ Les données sont dans MongoDB!" -ForegroundColor Green
        Write-Host "`nSi les stats affichent toujours 0, vérifiez :" -ForegroundColor Yellow
        Write-Host "1. L'API est accessible : http://localhost:8080/analytics-api/api/v1/analytics/health" -ForegroundColor White
        Write-Host "2. Recompilez le projet : mvn clean package" -ForegroundColor White
        Write-Host "3. Redémarrez Tomcat : docker-compose restart tomcat" -ForegroundColor White
    }
}

if (-not $mongoRunning) {
    Write-Host "🔴 PROBLÈME : MongoDB n'est pas démarré" -ForegroundColor Red
    Write-Host "`nSOLUTION : docker-compose up -d`n" -ForegroundColor Yellow
}

Write-Host "`n✅ Diagnostic terminé!`n" -ForegroundColor Green

