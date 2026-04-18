$ErrorActionPreference = "Stop"

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Starting Local CI/CD Pipeline" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan

# STEP 1: PHP Lint
Write-Host "`n[1/3] Running PHP Lint via Docker..." -ForegroundColor Yellow
$lintResult = docker run --rm -v "${PWD}/src-plugin:/app" php:8.2-cli php -l /app/my-tenant-plugin/my-tenant-plugin.php
if ($LASTEXITCODE -ne 0) {
    Write-Host "PHP Lint Failed!" -ForegroundColor Red
    exit 1
}
Write-Host $lintResult -ForegroundColor Green

# STEP 2: Build plugin.zip
Write-Host "`n[2/3] Building plugin artifact (plugin.zip)..." -ForegroundColor Yellow
if (Test-Path "build") { Remove-Item -Recurse -Force "build" }
New-Item -ItemType Directory -Path "build" | Out-Null
Compress-Archive -Path "src-plugin/my-tenant-plugin" -DestinationPath "build/my-tenant-plugin.zip" -Force
Write-Host "Artifact generated at: build/my-tenant-plugin.zip" -ForegroundColor Green

# STEP 3: Deploy to WordPress Containers
Write-Host "`n[3/3] Deploying to active tenants..." -ForegroundColor Yellow
Write-Host " -> Copying to tenant1_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant1_wordpress:/var/www/html/wp-content/plugins/
Write-Host " -> Copying to tenant2_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant2_wordpress:/var/www/html/wp-content/plugins/

Write-Host "`n=====================================" -ForegroundColor Green
Write-Host " Pipeline Execution Completed!" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green
