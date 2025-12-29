# Test script for Analytics API
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Testing Analytics API" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Test 1: Check if Tomcat is running
Write-Host "[1] Checking if Tomcat container is running..." -ForegroundColor Yellow
$tomcatStatus = docker inspect streaming-tomcat --format='{{.State.Status}}' 2>&1
if ($tomcatStatus -eq "running") {
    Write-Host "    [OK] Tomcat is running" -ForegroundColor Green
} else {
    Write-Host "    [ERROR] Tomcat is not running: $tomcatStatus" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Test 2: Check Tomcat logs
Write-Host "[2] Checking Tomcat logs for deployment..." -ForegroundColor Yellow
$logs = docker logs streaming-tomcat --tail 50 2>&1 | Out-String
if ($logs -match "Deployment of web application directory") {
    Write-Host "    [OK] Applications deployed" -ForegroundColor Green
} else {
    Write-Host "    [WARNING] Deployment not confirmed in logs" -ForegroundColor Yellow
}
Write-Host ""

# Test 3: Test endpoint /test
Write-Host "[3] Testing endpoint: /api/v1/analytics/test" -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "http://localhost:8080/analytics-api/api/v1/analytics/test" -Method Get -TimeoutSec 10
    Write-Host "    [OK] Response: $response" -ForegroundColor Green
} catch {
    Write-Host "    [ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "    Details: $($_.ErrorDetails.Message)" -ForegroundColor Red
}
Write-Host ""

# Test 4: Test global stats
Write-Host "[4] Testing endpoint: /api/v1/analytics/stats/global" -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "http://localhost:8080/analytics-api/api/v1/analytics/stats/global" -Method Get -TimeoutSec 10
    Write-Host "    [OK] Stats received:" -ForegroundColor Green
    $response | ConvertTo-Json -Depth 3 | Write-Host
} catch {
    Write-Host "    [ERROR] $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# Test 5: Test top videos
Write-Host "[5] Testing endpoint: /api/v1/analytics/top-videos" -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "http://localhost:8080/analytics-api/api/v1/analytics/top-videos?limit=5" -Method Get -TimeoutSec 10
    Write-Host "    [OK] Top videos received:" -ForegroundColor Green
    $response | ConvertTo-Json -Depth 3 | Write-Host
} catch {
    Write-Host "    [ERROR] $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Tests completed" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

