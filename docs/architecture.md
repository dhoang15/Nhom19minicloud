# MyMiniCloud — architecture
Academic team lab; diagram documents services and routing from the checked-in Compose, Nginx and Prometheus configuration. It is not a production deployment, and no benchmark numbers are claimed.

```mermaid
flowchart LR
    B[Local browser] --> G[Nginx API Gateway]
    G -->|/ round-robin| W1[Web node 1]
    G -->|/ round-robin| W2[Web node 2]
    G -->|/api or /student| A[Flask API]
    G -->|/auth| K[Keycloak]
    A -->|SQL| D[(MariaDB)]
    A -.->|JWKS and token verification| K
    W1 -.-> E1[Nginx exporter 1]
    W2 -.-> E2[Nginx exporter 2]
    E1 -.-> P[Prometheus]
    E2 -.-> P
    N[Node Exporter] -.-> P
    P --> F[Grafana]
    DNS[BIND internal DNS]
    M[(MinIO object storage)]
    subgraph Lab support services
      DNS
      M
    end
```

## Components
| Layer | Configuration / implementation | Purpose |
|---|---|---|
| Entry point | [Nginx gateway](../api-gateway-proxy-server/nginx.conf) | routes requests and balances two frontend nodes |
| Application | [Flask API](../application-backend-server/app.py) | JSON endpoints, SQL queries and protected resource |
| Data | [MariaDB init scripts](../relational-database-server/init) | relational sample data |
| Identity | [Keycloak realm](../authentication-identity-server/realm) | OIDC issuer, signing keys and local login lab |
| Storage | [MinIO](../object-storage-server/) | S3-compatible object storage |
| DNS | [BIND zone](../internal-dns-server/db.cloud.local) | internal DNS records for service addresses |
| Operations | [Prometheus scrape config](../monitoring-prometheus-server/prometheus.yml) and [Grafana](../monitoring-grafana-dashboard-server/) | exporter metrics and dashboard |
| Orchestration | [Compose](../docker-compose.yml), [environment template](../.env.example) | reproducible local services/health/volumes |

**Scope:** local educational lab, all default management ports bind to loopback. Containerized does not mean production-ready. Do not publish database, identity management, storage consoles or monitoring ports publicly. Use synthetic data only.

See the [runbook](runbook.md) for reproducible steps.
