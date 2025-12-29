@echo off
chcp 65001 >nul
cls
echo.
echo ╔═══════════════════════════════════════════════════════════════════╗
echo ║                                                                   ║
echo ║     🎯 TEST FINAL ET OUVERTURE DU PROJET                        ║
echo ║                                                                   ║
echo ╚═══════════════════════════════════════════════════════════════════╝
echo.

echo [1/4] Vérification des conteneurs...
docker ps | findstr "streaming" >nul
if %ERRORLEVEL% NEQ 0 (
    echo    ✗ Conteneurs non démarrés
    echo    → Démarrage...
    docker-compose up -d
    timeout /t 30 /nobreak >nul
) else (
    echo    ✓ Conteneurs actifs
)
echo.

echo [2/4] Test de l'API...
curl -s "http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=1" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo    ✓ API fonctionne
) else (
    echo    ✗ API non accessible
)
echo.

echo [3/4] Test de la page Stats...
curl -s "http://localhost:8080/analytics-dashboard/stats" | findstr "REAL-TIME STATISTICS" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo    ✓ Page Stats accessible
) else (
    echo    ✗ Page Stats non accessible
)
echo.

echo [4/4] Ouverture du navigateur...
echo.
echo ═══════════════════════════════════════════════════════════════════
echo   IMPORTANT : CACHE DU NAVIGATEUR
echo ═══════════════════════════════════════════════════════════════════
echo.
echo Si vous voyez toujours 0, 0, 0 :
echo.
echo 1. Appuyez sur Ctrl + Shift + Delete
echo 2. Cochez "Images et fichiers en cache"
echo 3. Cliquez "Effacer les données"
echo 4. Actualisez la page (F5)
echo.
echo OU utilisez un autre navigateur !
echo.
echo ═══════════════════════════════════════════════════════════════════
echo.

REM Essayer d'ouvrir en mode privé
start msedge -inprivate "http://localhost:8080/analytics-dashboard/stats" 2>nul
if %ERRORLEVEL% NEQ 0 (
    start chrome --incognito "http://localhost:8080/analytics-dashboard/stats" 2>nul
    if %ERRORLEVEL% NEQ 0 (
        start "http://localhost:8080/analytics-dashboard/stats"
    )
)

echo ✓ Navigateur ouvert
echo.
echo ═══════════════════════════════════════════════════════════════════
echo   URLs DISPONIBLES :
echo ═══════════════════════════════════════════════════════════════════
echo.
echo   1. Stats:      http://localhost:8080/analytics-dashboard/stats
echo   2. Dashboard:  http://localhost:8080/analytics-dashboard/dashboard
echo   3. Accueil:    http://localhost:8080/analytics-dashboard/
echo   4. API:        http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10
echo.
echo ═══════════════════════════════════════════════════════════════════
echo.
pause

