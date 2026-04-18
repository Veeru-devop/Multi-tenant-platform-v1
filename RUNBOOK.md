# Operations Runbook

This operations manual details the explicit routines required for troubleshooting system faults, analyzing telemetry networks, and explicitly securely deploying manual integrations to the Multi-Tenant Ecosystem.

---

## 1. Onboarding a New Tenant (e.g. Tenant 3)
Because this cluster utilizes extreme rigid isolation boundaries, dynamically spawning a WordPress system natively requires 3 distinct modifications globally.

**Step A: Database Provisioning**
Add the isolated partition logic into your database configuration script (`mysql/init.sql`).
```sql
CREATE DATABASE IF NOT EXISTS tenant3_db;
CREATE USER IF NOT EXISTS 'tenant3_user'@'%' IDENTIFIED BY 'tenant3_pass';
GRANT ALL PRIVILEGES ON tenant3_db.* TO 'tenant3_user'@'%';
```
*(If the DB is already built, access it interactively with `docker exec -it global_mysql mysql -uroot -p` and perform these commands manually).*

**Step B: Proxy Routing Details**
Inject a fresh reverse proxy listener binding globally into `nginx/nginx.conf`:
```nginx
    server {
        listen 80;
        server_name tenant3.localhost;

        location / {
            proxy_pass http://tenant3_wordpress;
            proxy_set_header Host $host;
        }
    }
```

**Step C: Container Bootstrapper Mapping**
Register the new independent web-app into `docker-compose.yml`:
```yaml
  tenant3_wordpress:
    image: wordpress:latest
    container_name: tenant3_wordpress
    restart: always
    depends_on:
      db:
        condition: service_healthy
    environment:
      WORDPRESS_DB_HOST: db_server:3306
      WORDPRESS_DB_USER: tenant3_user
      WORDPRESS_DB_PASSWORD: tenant3_pass
      WORDPRESS_DB_NAME: tenant3_db
    volumes:
      - tenant3_wp_data:/var/www/html
    networks:
      - wp_network
```
Once merged, run `.\start.ps1` or `docker-compose up -d` globally.

---

## 2. Infrastructure Observability
If you suspect an active fault (e.g., WordPress loading incredibly slowly or throwing a 502 Bad Gateway), check the cluster metrics immediately:
1. Navigate to **http://grafana.localhost**
2. Access Dashboards. 

**Incident Actions:**
- If the `Database Health` metric reads `0`, immediately execute `docker logs global_mysql`. It implies corruption in the central volume.
- If the `Latency` metrics globally cross > `0.5s` but health states are nominal, CPU resources on your container daemon are intrinsically overallocated.

---

## 3. Deployment Troubleshooting
If you execute `git push origin master` locally, and natively the code fails to reach the browser applications:
1. Pull internal pipeline watch logs `docker logs pipeline_watcher --tail 30`
2. If the logs report `Unable to connect to upstream server`, perform a native cache bypass natively mapping dependencies natively dynamically.
