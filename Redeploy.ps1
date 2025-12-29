# PowerShell Redeployment Script for Stats Visualization
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   REDEPLOYING STATS VISUALIZATION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$projectDir = "C:\Users\saad0\Downloads\Streaming_Analytics-main\Streaming_Analytics-main"
Set-Location $projectDir

# Step 1: Stop containers
Write-Host "[1/5] Stopping containers..." -ForegroundColor Yellow
docker compose down 2>&1 | Out-Null
Start-Sleep -Seconds 3

# Step 2: Rebuild project
Write-Host "[2/5] Rebuilding project..." -ForegroundColor Yellow
$buildOutput = mvn clean package -DskipTests 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Build failed!" -ForegroundColor Red
    Write-Host $buildOutput
    exit 1
}
Write-Host "Build successful!" -ForegroundColor Green

# Step 3: Start containers
Write-Host "[3/5] Starting containers..." -ForegroundColor Yellow
docker compose up -d 2>&1 | Out-Null
Start-Sleep -Seconds 3

# Step 4: Wait for deployment
Write-Host "[4/5] Waiting for Tomcat deployment (30 seconds)..." -ForegroundColor Yellow
for ($i = 30; $i -gt 0; $i--) {
    Write-Host "  $i seconds remaining..." -NoNewline
    Start-Sleep -Seconds 1
    Write-Host "`r" -NoNewline
}
Write-Host "  Done!                    "

# Step 5: Check status
Write-Host "[5/5] Checking deployment status..." -ForegroundColor Yellow
Write-Host ""

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/analytics-dashboard/" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Analytics Dashboard: ONLINE (Status: $($response.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "✗ Analytics Dashboard: OFFLINE" -ForegroundColor Red
}

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/analytics-dashboard/stats-viz" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Stats Visualization: ONLINE (Status: $($response.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "✗ Stats Visualization: OFFLINE (Status: 404)" -ForegroundColor Red
    Write-Host "  This may need more time to deploy. Wait 30 more seconds and try again." -ForegroundColor Yellow
}

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/analytics-api/api/v1/analytics/health" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Analytics API: ONLINE (Status: $($response.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "✗ Analytics API: OFFLINE" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   DEPLOYMENT COMPLETE!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "URLs to test:" -ForegroundColor White
Write-Host "  - Home:         http://localhost:8080/analytics-dashboard/" -ForegroundColor White
Write-Host "  - Stats Viz:    http://localhost:8080/analytics-dashboard/stats-viz" -ForegroundColor White
Write-Host "  - API Health:   http://localhost:8080/analytics-api/api/v1/analytics/health" -ForegroundColor White
Write-Host ""
Write-Host "Showing Tomcat logs..."
Write-Host ""
docker logs streaming-tomcat --tail 30

