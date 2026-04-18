CREATE DATABASE IF NOT EXISTS tenant1_db;
CREATE USER IF NOT EXISTS 'tenant1_user'@'%' IDENTIFIED BY 'tenant1_pass';
GRANT ALL PRIVILEGES ON tenant1_db.* TO 'tenant1_user'@'%';

CREATE DATABASE IF NOT EXISTS tenant2_db;
CREATE USER IF NOT EXISTS 'tenant2_user'@'%' IDENTIFIED BY 'tenant2_pass';
GRANT ALL PRIVILEGES ON tenant2_db.* TO 'tenant2_user'@'%';

-- Create Exporter Account for Prometheus Monitoring
CREATE USER IF NOT EXISTS 'exporter'@'%' IDENTIFIED BY 'exporterpassword';
GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'%';

FLUSH PRIVILEGES;
