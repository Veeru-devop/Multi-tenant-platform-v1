Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host "   MULTI-TENANT DEV-SECOPS PLATFORM INITIALIZER          " -ForegroundColor Cyan
Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host " [1/3] Validating system requirements..." -ForegroundColor White
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host " Error: Docker could not be found. Please install Docker Desktop." -ForegroundColor Red
    exit 1
}

Write-Host " [2/3] Spinning up full orchestrational cluster..." -ForegroundColor White
docker-compose up -d --build

Write-Host " [3/3] Platform is booting! Generating Environment Endpoints..." -ForegroundColor White
Write-Host -NoNewline "       Waiting for Database layer to reach healthy state... "

# Infinite await loop tracking the Docker Container Engine Healthcheck status
$status = ""
while ($status -ne "healthy") {
    Start-Sleep -Seconds 2
    Write-Host -NoNewline "."
    $status = docker inspect -f '{{.State.Health.Status}}' global_mysql 2>$null
    if ($status -eq "") { 
        # Failsafe if inspecting takes a second to establish
        $status = "pending" 
    }
}
Write-Host "`n"

Write-Host "=========================================================" -ForegroundColor Green
Write-Host "             ALL SERVICES SUCCESSFULLY ONLINE            " -ForegroundColor Green
Write-Host "=========================================================" -ForegroundColor Green
Write-Host "`nAccess your isolated environments:" -ForegroundColor White
Write-Host "➜ Tenant 1 UI:       " -NoNewline; Write-Host "http://tenant1.localhost/" -ForegroundColor Cyan
Write-Host "➜ Tenant 2 UI:       " -NoNewline; Write-Host "http://tenant2.localhost/" -ForegroundColor Cyan
Write-Host "➜ Grafana Metrics:   " -NoNewline; Write-Host "http://grafana.localhost/  (admin/admin)" -ForegroundColor Cyan
Write-Host "`nDeveloper Note: Native pushes simulate GitHub Action webhooks.`n" -ForegroundColor Yellow
