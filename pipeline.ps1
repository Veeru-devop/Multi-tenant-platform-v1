$ErrorActionPreference = "Stop"

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Starting Local CI/CD Pipeline" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan

# STEP 1: PHP Lint
Write-Host "`n[1/5] Running PHP Lint via Docker..." -ForegroundColor Yellow
$lintResult = docker run --rm -v "${PWD}/src-plugin:/app" php:8.2-cli php -l /app/my-tenant-plugin/my-tenant-plugin.php
if ($LASTEXITCODE -ne 0) {
    Write-Host "PHP Lint Failed!" -ForegroundColor Red
    exit 1
}
Write-Host $lintResult -ForegroundColor Green

# STEP 2: Trivy Filesystem Scan
Write-Host "`n[2/5] Running Trivy Filesystem Scan..." -ForegroundColor Yellow
docker run --rm -v "${PWD}/src-plugin:/src" aquasec/trivy:latest fs /src --no-progress
if ($LASTEXITCODE -ne 0) {
    Write-Host "Trivy Scan Failed or Vulnerabilities Found!" -ForegroundColor Red
    exit 1
}
Write-Host "Trivy Scan Passed!" -ForegroundColor Green

# STEP 3: OWASP Dependency Check
# Write-Host "`n[3/5] Running OWASP Dependency Check..." -ForegroundColor Yellow
# docker run --rm -v "${PWD}/src-plugin:/src" owasp/dependency-check:latest --scan /src --project "MyTenantPlugin" --format HTML --out /src/security-report
# if ($LASTEXITCODE -ne 0) {
#     Write-Host "OWASP Dependency Check Failed!" -ForegroundColor Red
#     exit 1
# }
# Write-Host "OWASP Scan Complete. Report at src-plugin/security-report/" -ForegroundColor Green

# STEP 4: Build plugin.zip
Write-Host "`n[4/5] Building plugin artifact..." -ForegroundColor Yellow
if (-not (Test-Path "build")) { New-Item -ItemType Directory -Path "build" | Out-Null }

# Dynamically parse the PHP file to extract version strings
$versionMatch = Select-String -Path "src-plugin/my-tenant-plugin/my-tenant-plugin.php" -Pattern "Version:\s*([0-9\.]+)"
$version = if ($versionMatch) { $versionMatch.Matches.Groups[1].Value } else { "latest" }

Write-Host "Extracted Version: $version"
Compress-Archive -Path "src-plugin/my-tenant-plugin" -DestinationPath "build/my-tenant-plugin-v$version.zip" -Force
Write-Host "Artifact generated at: build/my-tenant-plugin-v$version.zip" -ForegroundColor Green

# STEP 5: Deploy to WordPress Containers
Write-Host "`n[5/5] Deploying to active tenants..." -ForegroundColor Yellow
Write-Host " -> Copying to tenant1_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant1_wordpress:/var/www/html/wp-content/plugins/
Write-Host " -> Copying to tenant2_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant2_wordpress:/var/www/html/wp-content/plugins/

Write-Host "`n=====================================" -ForegroundColor Green
Write-Host " Pipeline Execution Completed!" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green
