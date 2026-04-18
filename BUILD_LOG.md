# BUILD LOG

## Introduction
This log file tracks the implementation of a production-like, multi-tenant WordPress platform using Docker without Kubernetes.

---

## Phase 1: Minimal Working Multi-Tenant Platform

### Prompt
> Goal: Run 2 WordPress tenants using Docker Compose, Nginx reverse proxy, one MySQL with separate DBs, ensure isolation via separate DBs and volumes. Provide exact commands + files, and validate before moving to Phase 2.

### What was implemented
- Created the core project structure (`docker-compose.yml`, `mysql/init.sql`, `nginx/nginx.conf`).
- Configured a single MySQL 8.0 instance. Used an initialization script `init.sql` to explicitly provision separate databases (`tenant1_db`, `tenant2_db`) and respective users for multi-tenant isolation.
- Created two decoupled standard WordPress services (`wp1` and `wp2`) mapped to the database and utilizing custom volume mounts for separate storage.
- Added an Nginx Reverse Proxy routing incoming traffic based on domain name (`tenant1.localhost` -> `wp1`, `tenant2.localhost` -> `wp2`). 

### Commands Used
- `docker-compose up -d`: Starting the platform in detached mode.
- `curl.exe -I -H "Host: tenant1.local" http://localhost` and `curl.exe -I -H "Host: tenant2.local" http://localhost`: Used to validate Nginx routing headers, both returned `302 Found` to the respective `/wp-admin/install.php` endpoints.

### Files Created/Modified
- `docker-compose.yml`: Defines the multi-container setup.
- `mysql/init.sql`: Creates databases/users on container boot.
- `nginx/nginx.conf`: Directs virtual hosts (`tenant1.localhost`, `tenant2.localhost`) to corresponding WordPress backend containers.

### Validation
Verified that both tenants are successfully mapped and connecting to their respective databases! The installation page was successfully reached via the proxy natively using `curl.exe`.

### Phase 1.5: Local DNS Bypass
Because Windows `hosts` files can sometimes be ignored by browsers or antivirus, I explicitly updated `nginx/nginx.conf` and `BUILD_LOG.md` to use the `.localhost` extension (`tenant1.localhost` and `tenant2.localhost`). All modern browsers (Chrome, Edge, Firefox) inherently route any domain ending in `.localhost` to `127.0.0.1` natively without needing a manual hosts entry.

---

## Phase 4: Basic CI/CD (Local First)

### Prompt
> Goal: Simulate CI/CD locally with Git + local execution (no overcomplication). Create pipeline script (PHP lint, build plugin.zip, deploy via docker cp). Validate: Code change -> run script -> deployed.

### What was implemented
1. Created a custom local WordPress plugin at `src-plugin/my-tenant-plugin/my-tenant-plugin.php` to simulate our "code base".
2. Created a native PowerShell CI/CD pipeline script (`pipeline.ps1`). The script handles three distinct jobs:
   - **Lint**: Spawns a lightweight, ephemeral `php:8.2-cli` Docker container mapped to our plugin directory to perform syntax checks via `php -l`.
   - **Build**: Packages the `src-plugin` directory into an artifact named `build/my-tenant-plugin.zip`.
   - **Deploy**: Mounts/copies the unpacked codebase into both active WP containers via the `docker cp` command.
3. Created a bash equivalent (`pipeline.sh`) for cross-compatibility if using Git Bash. 

### Commands Used
- `powershell.exe -ExecutionPolicy Bypass -File .\pipeline.ps1`: Successfully executed the continuous delivery pipeline.

### Files Created/Modified
- `src-plugin/my-tenant-plugin/my-tenant-plugin.php` (New)
- `pipeline.ps1` (New)
- `pipeline.sh` (New)

### Validation
The pipeline executed flawlessly natively. Zero syntax errors were detected, the artifact was generated, and successfully copied into both `tenant1_wordpress` and `tenant2_wordpress` containers!

---

## Phase 5: Git-Based Automation (Simple)

### Prompt
> Goal: Auto-trigger pipeline on code change. Use Git workflows locally or file watcher. Pipeline continuously watches our code and deploys changes. 

### What was implemented
1. **Added `ci_watcher` service**: Added a new Alpine Docker CLI service into `docker-compose.yml`. This container inherently maps `/var/run/docker.sock`, letting it natively execute deployments onto other containers via the host.
2. **Polling File Watcher (`watch.sh`)**: Because Windows Docker Desktop masks native Linux `inotify` filesysem events across SMB/VHDX volumes, I deployed a lightweight `md5sum` polling mechanism. It aggressively hashes `src-plugin/` every 3 seconds. 
3. **Pipeline Adaptation (`pipeline.sh`)**: I modified the deployment script to dynamically detect if it's being executed globally or inside the container cluster, resolving Windows vs Linux directory mounting quirks seamlessly.

### Commands Used
- `docker-compose up -d ci_watcher`: Initialized the live watch container daemon.
- `docker-compose restart ci_watcher`: Restarted to adjust event strategies.

### Files Created/Modified
- `docker-compose.yml`: (Modified) Appended the watcher container config.
- `watch.sh`: (New) Background infinite loop simulating a GitHub Action runner loop.
- `pipeline.sh`: (Modified) Added environment path routing logic.

### Validation
I successfully deployed `v1.0.1` and `v1.0.2` payload changes to `my-tenant-plugin.php`. The independent `ci_watcher` container instantaneously caught the new hash signature locally, fired off `pipeline.sh` autonomously, and completed the automated zero-touch deployment! Phase 5 is fully autonomous and complete.
