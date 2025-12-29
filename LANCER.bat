@echo off
echo ========================================
echo   STREAMING ANALYTICS - DEMARRAGE
echo ========================================
echo.
echo Demarrage des services Docker...
docker-compose up -d
echo.
echo Attente de 10 secondes...
timeout /t 10 /nobreak >nul
echo.
echo Compilation du projet...
call mvn clean package
echo.
echo Redemarrage de Tomcat...
docker-compose restart tomcat
echo.
echo Attente de 15 secondes...
timeout /t 15 /nobreak >nul
echo.
echo ========================================
echo   PROJET LANCE!
echo ========================================
echo.
echo Ouvrez votre navigateur sur:
echo   http://localhost:8080/analytics-dashboard/
echo.
echo Pour voir les logs:
echo   docker logs -f streaming-tomcat
echo.
pause

