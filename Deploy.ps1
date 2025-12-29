Write-Host "Redeploying Analytics Dashboard..." -ForegroundColor Cyan
cd "C:\Users\saad0\Downloads\Streaming_Analytics-main\Streaming_Analytics-main"

Write-Host "[1/4] Stopping containers..." -ForegroundColor Yellow
docker compose down

Write-Host "[2/4] Rebuilding..." -ForegroundColor Yellow
mvn clean package -DskipTests

Write-Host "[3/4] Starting containers..." -ForegroundColor Yellow
docker compose up -d

Write-Host "[4/4] Waiting for deployment (40 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 40

Write-Host ""
Write-Host "Testing endpoints:" -ForegroundColor Cyan
Write-Host "  http://localhost:8080/analytics-dashboard/stats-viz"
Write-Host ""
Write-Host "Deployment complete!" -ForegroundColor Green

