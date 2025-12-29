@echo off
echo ========================================
echo    REDEPLOYING STATS VISUALIZATION
echo ========================================
echo.

cd /d "%~dp0"

echo [1/5] Stopping containers...
docker compose down
timeout /t 3 /nobreak >nul

echo [2/5] Cleaning old builds...
rmdir /s /q analytics-dashboard\target 2>nul
rmdir /s /q analytics-api\target 2>nul

echo [3/5] Rebuilding project...
call mvn clean package -DskipTests
if errorlevel 1 (
    echo ERROR: Build failed!
    pause
    exit /b 1
)

echo [4/5] Starting containers...
docker compose up -d
if errorlevel 1 (
    echo ERROR: Failed to start containers!
    pause
    exit /b 1
)

echo [5/5] Waiting for deployment (30 seconds)...
timeout /t 30 /nobreak >nul

echo.
echo ========================================
echo    DEPLOYMENT COMPLETE!
echo ========================================
echo.
echo Test the following URLs:
echo   - Home: http://localhost:8080/analytics-dashboard/
echo   - Stats Viz: http://localhost:8080/analytics-dashboard/stats-viz
echo   - API Health: http://localhost:8080/analytics-api/api/v1/analytics/health
echo.
echo Checking Tomcat logs...
docker logs streaming-tomcat --tail 20

echo.
pause

