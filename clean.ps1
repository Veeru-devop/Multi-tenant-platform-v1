Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host "   MULTI-TENANT DEV-SECOPS PLATFORM TERMINATOR           " -ForegroundColor Cyan
Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host " [1/4] Destroying all core containers and removing private networks..." -ForegroundColor Yellow
docker-compose down

Write-Host " [2/4] Wiping all persistent storage volumes (Databases and WordPress UI data)..." -ForegroundColor Yellow
docker-compose down -v

Write-Host " [3/4] Securely deleting infrastructure Docker images..." -ForegroundColor Yellow
# Destroys all images strictly defined inside docker-compose.yml
docker-compose down --rmi all

# Destroys the external DevSecOps Security containers we downloaded via CI scripts
Write-Host "       Deleting ephemeral security scanner images (Trivy, OWASP, PHP)..." -ForegroundColor Yellow
docker rmi aquasec/trivy:latest php:8.2-cli owasp/dependency-check:latest 2>$null

Write-Host " [4/4] Purging local archive cache (build folders)..." -ForegroundColor Yellow
if (Test-Path "build") { Remove-Item -Recurse -Force "build" }
if (Test-Path "src-plugin/security-report") { Remove-Item -Recurse -Force "src-plugin/security-report" }

Write-Host "`n=========================================================" -ForegroundColor Red
Write-Host "             ALL DATA SUCESSFULLY DESTROYED              " -ForegroundColor Red
Write-Host "=========================================================" -ForegroundColor Red
Write-Host "`nYour local desktop environment is completely clean.`n" -ForegroundColor White
