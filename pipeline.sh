#!/bin/bash
set -e

echo -e "\033[1;36m=====================================\033[0m"
echo -e "\033[1;36m  Starting Local CI/CD Pipeline\033[0m"
echo -e "\033[1;36m=====================================\033[0m"

if [ -n "$HOST_PWD" ]; then
  # Executing from inside ci_watcher - use the host's path to map volume!
  PLUGIN_VOL="$HOST_PWD/src-plugin:/app"
else
  # Executing natively on host
  PLUGIN_VOL="${PWD}/src-plugin:/app"
fi

# STEP 1: PHP Lint
echo -e "\n\033[1;33m[1/5] Running PHP Lint via Docker...\033[0m"
docker run --rm -v "$PLUGIN_VOL" php:8.2-cli php -l /app/my-tenant-plugin/my-tenant-plugin.php
echo -e "\033[1;32mPHP Lint Passed!\033[0m"

# STEP 2: Trivy Filesystem Scan
echo -e "\n\033[1;33m[2/5] Running Trivy Filesystem Scan...\033[0m"
docker run --rm -v "$PLUGIN_VOL" aquasec/trivy:latest fs /app --no-progress
echo -e "\033[1;32mTrivy Scan Complete!\033[0m"

# STEP 3: OWASP Dependency Check
# echo -e "\n\033[1;33m[3/5] Running OWASP Dependency Check...\033[0m"
# Creates the report inside the mounted folder so we can access it externally
# docker run --rm -v "$PLUGIN_VOL" owasp/dependency-check:latest --scan /app --project "MyTenantPlugin" --format HTML --out /app/security-report
# echo -e "\033[1;32mOWASP Scan Complete! Report generated at src-plugin/security-report/\033[0m"

# STEP 4: Build plugin.zip
echo -e "\n\033[1;33m[4/5] Building plugin artifact...\033[0m"
mkdir -p build

# Dynamically Extract the Version from the PHP file to construct unique builds
VERSION=$(grep -i "Version:" src-plugin/my-tenant-plugin/my-tenant-plugin.php | awk -F':' '{print $2}' | tr -d ' ' | tr -d '\r')
if [ -z "$VERSION" ]; then VERSION="latest"; fi

echo "Extracted Version: $VERSION"
cd src-plugin && zip -r ../build/my-tenant-plugin-v${VERSION}.zip my-tenant-plugin > /dev/null && cd ..
echo -e "\033[1;32mArtifact generated at: build/my-tenant-plugin-v${VERSION}.zip\033[0m"

# STEP 5: Deploy to WordPress Containers
echo -e "\n\033[1;33m[5/5] Deploying to active tenants...\033[0m"
echo " -> Copying to tenant1_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant1_wordpress:/var/www/html/wp-content/plugins/
echo " -> Copying to tenant2_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant2_wordpress:/var/www/html/wp-content/plugins/

echo -e "\n\033[1;32m=====================================\033[0m"
echo -e "\033[1;32m Pipeline Execution Completed!\033[0m"
echo -e "\033[1;32m=====================================\033[0m"
