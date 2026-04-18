#!/bin/bash
set -e

echo -e "\033[1;36m=====================================\033[0m"
echo -e "\033[1;36m  Starting Local CI/CD Pipeline\033[0m"
echo -e "\033[1;36m=====================================\033[0m"

# STEP 1: PHP Lint
echo -e "\n\033[1;33m[1/3] Running PHP Lint via Docker...\033[0m"
if [ -n "$HOST_PWD" ]; then
  # Executing from inside ci_watcher - use the host's path to map volume!
  docker run --rm -v "$HOST_PWD/src-plugin:/app" php:8.2-cli php -l /app/my-tenant-plugin/my-tenant-plugin.php
else
  # Executing natively on host
  docker run --rm -v "${PWD}/src-plugin:/app" php:8.2-cli php -l /app/my-tenant-plugin/my-tenant-plugin.php
fi
echo -e "\033[1;32mPHP Lint Passed!\033[0m"

# STEP 2: Build plugin.zip
echo -e "\n\033[1;33m[2/3] Building plugin artifact (plugin.zip)...\033[0m"
mkdir -p build
# requires zip to be installed
cd src-plugin && zip -r ../build/my-tenant-plugin.zip my-tenant-plugin > /dev/null && cd ..
echo -e "\033[1;32mArtifact generated at: build/my-tenant-plugin.zip\033[0m"

# STEP 3: Deploy to WordPress Containers
echo -e "\n\033[1;33m[3/3] Deploying to active tenants...\033[0m"
echo " -> Copying to tenant1_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant1_wordpress:/var/www/html/wp-content/plugins/
echo " -> Copying to tenant2_wordpress..."
docker cp src-plugin/my-tenant-plugin tenant2_wordpress:/var/www/html/wp-content/plugins/

echo -e "\n\033[1;32m=====================================\033[0m"
echo -e "\033[1;32m Pipeline Execution Completed!\033[0m"
echo -e "\033[1;32m=====================================\033[0m"
