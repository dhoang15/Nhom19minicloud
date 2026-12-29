# MyMiniCloud — local demo and verification runbook

For Windows PowerShell (Docker Desktop running), start from repository root. This is a source-verified procedure; the checks are expected results, not a record of a successful run.

## 1. Start
```powershell
git clone https://github.com/dhoang15/Nhom19minicloud.git
cd Nhom19minicloud
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

Edit `.env` locally using your own Docker Hub namespace and strong unique lab-only values for blanks in `.env.example`. Never commit it; no real customer/student records, production credentials, or card information. Building local images does not require pushing them publicly.

```powershell
docker compose config --quiet
docker compose up --build -d
docker compose ps
```

If a port is busy, adjust that host port in `.env` and use the adjusted URLs below. Do not expose management ports externally.

## 2. Demo checkpoints
| Check | Command / page | Expected |
|---|---|---|
| Gateway liveness | `curl.exe -i http://localhost/healthz` | HTTP 200 OK |
| API direct | `curl.exe -i http://localhost:18085/hello` | HTTP 200 JSON |
| Routed API | `curl.exe -i http://localhost/api/hello` | HTTP 200 JSON |
| DB-backed endpoint | `curl.exe -i http://localhost/student` | HTTP status and lab-source response, no real PII in shared screenshot |
| Auth rejection | `curl.exe -i http://localhost/api/secure` | HTTP 401 without bearer token |
| Two web nodes | use loop below | observe X-Served-By if configured |
| DNS | `docker compose exec internal-dns-server named-checkzone cloud.local /etc/bind/db.cloud.local` | zone loads OK |
| Metrics | http://localhost:9090/targets | node/web-nginx/prometheus UP when services are healthy |
| Dashboard | http://localhost:3000 | login using configured local password; inspect dashboard |
| Object storage | http://localhost:9001 | local MinIO console; inspect sample bucket only |

```powershell
1..6 | ForEach-Object {
  (Invoke-WebRequest http://localhost/ -UseBasicParsing).Headers['X-Served-By']
}
```

For authenticated API tests: configure a local Keycloak user through the intended lab setup; obtain a token only through an allowed local OIDC client. Check issuer/audience match the Compose configuration and keep the token out of source, logs, and screenshots. Do not treat a failed login as a claim that the system is secure.

## 3. Troubleshooting
- `docker compose ps`: identify non-running/unhealthy services; initialization jobs may exit successfully by design.
- `docker compose logs --tail=100 application-backend-server`: diagnose DB or JWKS errors; redact sensitive log data before sharing.
- `docker compose logs --tail=100 api-gateway-proxy-server`: route/connection errors.
- Database health and gateway `/healthz` are different checks; gateway liveness alone cannot prove DB readiness.
- If metrics are DOWN inspect exporters and service names from Compose before changing anything.

## 4. Stop safely
```powershell
docker compose down
```
This retains named volumes. Do not append `-v` unless you deliberately intend to destroy local lab data. Record actual results (date, command, HTTP status, relevant logs), rather than ticking unrun checks. This lab is not a production security or performance certification.
