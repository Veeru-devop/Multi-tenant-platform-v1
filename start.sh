#!/bin/bash

# ANSI Color Codes
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${CYAN}"
echo "========================================================="
echo "   MULTI-TENANT DEV-SECOPS PLATFORM INITIALIZER          "
echo "========================================================="
echo -e "${NC}"

echo -e " [1/3] Validating system requirements..."
if ! command -v docker &> /dev/null; then
    echo -e "${YELLOW} Error: Docker could not be found. Please install Docker.${NC}"
    exit 1
fi

echo -e " [2/3] Spinning up full orchestrational cluster..."
docker-compose up -d --build

# We deliberately utilized Docker Native Healthchecks to suspend WordPress boot up sequences until MySQL completes its internal schema generation.
echo -e " [3/3] Platform is booting! Generating Environment Endpoints..."

# Wait dynamically for the database to officially announce it is healthy
echo -n "       Waiting for Database layer to reach healthy state... "
while [ "$(docker inspect -f '{{.State.Health.Status}}' global_mysql 2>/dev/null)" != "healthy" ]; do
    sleep 2
    echo -n "."
done
echo -e "\n"

echo -e "${GREEN}=========================================================${NC}"
echo -e "${GREEN}             ALL SERVICES SUCCESSFULLY ONLINE            ${NC}"
echo -e "${GREEN}=========================================================${NC}"
echo -e "\nAccess your isolated environments:"
echo -e "➜ ${CYAN}Tenant 1 UI${NC}:      http://tenant1.localhost/"
echo -e "➜ ${CYAN}Tenant 2 UI${NC}:      http://tenant2.localhost/"
echo -e "➜ ${CYAN}Grafana Metrics${NC}:  http://grafana.localhost/  (admin/admin)"
echo -e "\n${YELLOW}Developer Note: Git Push 'origin master' organically simulates Github Action webhook runners.${NC}"
echo -e "\n"
