#!/bin/bash

# ANSI Color Codes
RED='\033[0;31m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${CYAN}"
echo "========================================================="
echo "   MULTI-TENANT DEV-SECOPS PLATFORM TERMINATOR           "
echo "========================================================="
echo -e "${NC}"

echo -e " ${YELLOW}[1/4] Destroying all core containers and removing private networks...${NC}"
docker-compose down

echo -e " ${YELLOW}[2/4] Wiping all persistent storage volumes (Databases and WordPress UI data)...${NC}"
docker-compose down -v

echo -e " ${YELLOW}[3/4] Securely deleting infrastructure Docker images...${NC}"
# Destroys all images strictly defined inside docker-compose.yml
docker-compose down --rmi all

# Destroys the external DevSecOps Security containers we downloaded via CI scripts
echo -e " ${YELLOW}      Deleting ephemeral security scanner images (Trivy, OWASP, PHP)...${NC}"
docker rmi aquasec/trivy:latest php:8.2-cli owasp/dependency-check:latest 2>/dev/null || true

echo -e " ${YELLOW}[4/4] Purging local archive cache (build folders)...${NC}"
rm -rf build/
rm -rf src-plugin/security-report/

echo -e "\n${RED}=========================================================${NC}"
echo -e "${RED}             ALL DATA SUCESSFULLY DESTROYED              ${NC}"
echo -e "${RED}=========================================================${NC}"
echo -e "\nYour local desktop environment is completely clean.\n"
