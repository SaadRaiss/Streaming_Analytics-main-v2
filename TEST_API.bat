@echo off
echo ===== VERIFICATION DU BUILD =====
if exist "analytics-api\target\analytics-api-1.0-SNAPSHOT.war" (
    echo [OK] Le fichier WAR existe
) else (
    echo [ERREUR] Le fichier WAR n'existe pas
)

echo.
echo ===== BUILD ET REDEMARRAGE =====
call mvnw.cmd clean package -DskipTests -pl analytics-api
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Le build a echoue
    pause
    exit /b 1
)

echo.
echo ===== REDEMARRAGE DOCKER =====
docker-compose restart tomcat

echo.
echo ===== ATTENTE DU DEMARRAGE (30 secondes) =====
timeout /t 30 /nobreak

echo.
echo ===== TEST DE L'API =====
curl -s http://localhost:8080/analytics-api/api/v1/analytics/test
echo.

echo.
echo ===== TEST DES STATS GLOBALES =====
curl -s http://localhost:8080/analytics-api/api/v1/analytics/stats/global
echo.

echo.
echo ===== TEST TOP VIDEOS =====
curl -s http://localhost:8080/analytics-api/api/v1/analytics/top-videos?limit=5
echo.

pause

