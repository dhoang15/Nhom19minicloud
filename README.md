# MyMiniCloud

**A local, containerized cloud-infrastructure lab demonstrating service networking, API routing, identity, persistence, object storage, DNS, and monitoring.**

![Docker Compose](https://img.shields.io/badge/Docker_Compose-2496ED?style=flat-square&logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=flat-square&logo=nginx&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-17202a?style=flat-square&logo=flask&logoColor=white)
![MariaDB](https://img.shields.io/badge/MariaDB-003545?style=flat-square&logo=mariadb&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=flat-square&logo=prometheus&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-F46800?style=flat-square&logo=grafana&logoColor=white)

[Architecture](docs/architecture.md) · [Runbook & demo checks](docs/runbook.md) · [Tiếng Việt](docs/README.vi.md)

> **Project status:** Academic team project (Group 19), Ton Duc Thang University. The repository models a local learning environment, not a production cloud provider or a claim of production-grade reliability. The checks below describe expected outcomes of the checked-in configuration; they are not a record of a completed runtime verification.

## Overview

MyMiniCloud connects a small web workload to supporting services through one Docker Compose environment. It makes common infrastructure concepts visible and repeatable: routing, load distribution, relational data, OIDC-based identity, object storage, internal name resolution, and basic metrics.

| Capability | Implementation |
| --- | --- |
| Gateway and routing | Nginx reverse proxy; two web nodes; route prefixes for API and authentication |
| Backend and database | Flask JSON endpoints and MariaDB with synthetic demonstration records |
| Identity | Keycloak OIDC realm; a protected resource validates JWTs |
| Object storage | S3-compatible MinIO and an initialization task |
| Internal DNS | BIND9 service-name records |
| Monitoring | Prometheus, Node/Nginx exporters, and a provisioned Grafana dashboard |
| Orchestration | Docker Compose, isolated local service network, named volumes and health checks |

## Architecture

```mermaid
flowchart LR
  User[Local browser] --> Gateway[Nginx gateway]
  Gateway -->|/| Web1[Web node 1]
  Gateway -->|/| Web2[Web node 2]
  Gateway -->|/api and /student| API[Flask API]
  Gateway -->|/auth| IDP[Keycloak]
  API --> SQL[(MariaDB)]
  API -. JWKS .-> IDP
  Web1 --> Exporters[Nginx exporters]
  Web2 --> Exporters
  Exporters --> Prom[Prometheus]
  Node[Node Exporter] --> Prom
  Prom --> Grafana[Grafana]
  subgraph Supporting local services
    DNS[BIND DNS]
    Store[(MinIO)]
  end
```

See the [detailed architecture](docs/architecture.md) for links to the actual service configuration.

## Getting started

### Prerequisites

- Git and Docker Desktop (Windows/macOS) or Docker Engine with the Compose plugin.
- A local machine with sufficient memory and disk space for the multi-service lab.
- A Docker image namespace and local-only credentials for the variables in `.env.example`.

### Quick start (PowerShell)

```powershell
git clone https://github.com/dhoang15/Nhom19minicloud.git
cd Nhom19minicloud
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

Open `.env` locally and fill its required blank variables. Choose distinct lab credentials. Do **not** commit `.env`, use real student data, or expose management services outside your machine.

```powershell
docker compose config --quiet
docker compose up --build -d
docker compose ps
```

The initial build may take time; the MinIO image is built from its pinned source tags. Use the [runbook](docs/runbook.md) for troubleshooting and expected route behavior.

### Local endpoints

Default host addresses; see `.env.example` if you need to change a port.

| Service | Local address |
| --- | --- |
| Gateway | [http://localhost/](http://localhost/) |
| Web nodes | http://localhost:18080 and http://localhost:18082 |
| Flask API | http://localhost:18085/hello |
| Keycloak | http://localhost:18081 |
| MinIO API and console | http://localhost:9000 and http://localhost:9001 |
| Prometheus and Grafana | http://localhost:9090 and http://localhost:3000 |
| MariaDB | localhost:13306 |
| Internal DNS | localhost:1053 (TCP/UDP) |

## Demo & validation

After services have started, try these non-destructive local checks:

```powershell
curl.exe -i http://localhost/healthz
curl.exe -i http://localhost/api/hello
curl.exe -i http://localhost/api/secure
docker compose exec internal-dns-server named-checkzone cloud.local /etc/bind/db.cloud.local
```

| Check | Expected result |
| --- | --- |
| Gateway liveness | HTTP 200 |
| Routed API health example | HTTP 200 JSON |
| Protected resource without a bearer token | HTTP 401 |
| DNS configuration | Zone validation succeeds |
| Load balancing | Observe `X-Served-By` across repeated gateway requests |
| Metrics | Prometheus targets are UP when services/exporters are running |
| Dashboard | Existing CPU, memory and network panels are visible when targets are healthy |

The [runbook](docs/runbook.md) covers load-balancing, service logs, database-backed routes, storage and monitoring. Gateway liveness alone does not prove dependency readiness. Record your own actual runtime results rather than assuming the expected results occurred.

## Repository structure

```text
Nhom19minicloud/
├── api-gateway-proxy-server/          Nginx routes and upstreams
├── web-frontend-server/              Web node 1
├── web-frontend-server2/             Web node 2
├── application-backend-server/       Flask API
├── relational-database-server/init/  MariaDB schema and synthetic seed
├── authentication-identity-server/   Keycloak initialization and realm
├── object-storage-server/            MinIO image and sample files
├── internal-dns-server/              BIND configuration
├── monitoring-prometheus-server/     Scrape configuration
├── monitoring-grafana-dashboard-server/  Dashboards and provisioning
├── docs/                             Architecture and runbook
├── .env.example
└── docker-compose.yml
```

## Operational notes

- Default port bindings in the root Compose are local-only. This setup is for an educational lab; do not expose database, identity or storage administration and monitoring ports to the public internet.
- A fresh database initialization uses five synthetic sample records. Existing named volumes may retain previous data and are not automatically reseeded when the SQL file changes.
- Stopping the lab with `docker compose down` preserves named volumes. Do not add `-v` unless you explicitly intend to remove local lab data.
- The checked-in dashboard covers basic resource metrics. Runtime performance, availability and security assurance are not claimed by this README.
- This is an academic team implementation. Respect teammates’ contributions and use synthetic data in shared screenshots or demonstrations.

## Contributing

Use a separate branch for improvements and document actual changes, testing commands, observed results, and limitations. Do not commit credentials or runtime data.

**Maintainers:** Group 19 — Ton Duc Thang University. 
