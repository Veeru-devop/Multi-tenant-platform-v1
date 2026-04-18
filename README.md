# Enterprise WordPress Multi-Tenant Architecture
![Bootstrapper](https://img.shields.io/badge/Orchestrator-Docker_Compose-blue)
![Pipeline](https://img.shields.io/badge/Automated_CI%2FCD-Github_Actions_Emulator-green)
![Security](https://img.shields.io/badge/Security-Trivy_%2B_OWASP-red)

A submission-ready, highly isolated multi-tenant deployment architecture utilizing Native Docker. 
This configuration runs autonomous web deployments, executes industry-grade DevSecOps gating, natively routes traffic securely through Nginx reverse proxies, and monitors metric outputs via Prometheus.

<br>

## 🚀 Quick Start (One-Command Setup)

To execute this architecture natively bypassing all manual container linkages:

**Windows (PowerShell)**:
```powershell
.\start.ps1
```
**Linux / MacOS**:
```bash
./start.sh
```

These scripts sequentially invoke the entire cluster. It heavily leverages **Docker Healthchecks** to deliberately halt your WordPress deployments until the MySQL datastores are officially structured. No manual intervention is required.

<br>

## 🏗️ Architecture Design 

The platform deploys 8 strictly segmented containers via the `wp_network` internal bridge:
1. **Nginx Reverse Proxy**: Single ingress point dynamically routing incoming traffic out via host headers to the correct respective WordPress containers securely.
2. **Global MySQL Cluster**: Central datastore that partitions raw database shards per tenant explicitly eliminating cross-tenant data spillage.
3. **Tenant Nodes (x2)**: Isolated `wordpress:latest` deployment silos attached explicitly to distinct persistent volumes and explicit databases.
4. **GitOps Watcher Container**: A background daemon emulator continuously polling isolated repositories for webhook signals to launch CI components effortlessly.
5. **Observability Exporters (x2)**: Background listeners (Blackbox & MySQL Exporter) validating HTTP up-link states and internal DB queries infinitely.
6. **Prometheus & Grafana**: Time-series collection stack parsing exporting endpoints into visual diagnostic matrices reliably.

<br>

## 🔄 Automated CI/CD Pipeline

The environment securely simulates a **GitHub Actions webhook** interface completely locally!
You do **not** need to map live files. When code is formally pushed securely, it triggers sequentially:

### How to trigger a deployment:
```bash
git add .
git commit -m "Update Plugin"
git push origin master
```

### The CI Pipeline Routine:
1. `[PHP Lint]`: Immediately scans pushed code for syntax errors. 
2. `[DevSecOps File Scan]`: Pipes syntax exclusively through an `aquasec/trivy` container scanning for known secret exploits and CVEs. 
3. `[Dependency Vulnerability Scan]`: Cross-references libraries utilizing `owasp/dependency-check`.
4. `[Packaging]`: Compiles payloads robustly.
5. `[Deploy]`: Securely copies payloads into the active WordPress nodes.

*(If at any point during stages 1-3 a critical failure or vulnerability is discovered, the pipeline mathematically halts, rejecting the faulty code)*.

<br>

## 📚 Advanced Documentation
Detailed operations exist in adjacent platform guides:

- **[RUNBOOK.md](./RUNBOOK.md)**: Includes procedures on natively onboarding brand new Tenant containers manually, monitoring guides, and troubleshooting routines!
- **[SECURITY.md](./SECURITY.md)**: Highlights internal pipeline dependencies and DevSecOps isolation techniques.
