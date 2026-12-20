# CampusLMS — Deployment Guide

This guide describes the verified containerization, configuration, and runtime architecture for deploying the **CampusLMS** Spring Boot backend and building the Flutter mobile client.

---

## 1. Architecture Overview

```text
Flutter Client (Android / Web / Desktop)
   ├── HTTPS REST/JSON + Multipart ──► Spring Boot 3.3.5 Container (Java 21)
   └── WSS STOMP (/ws) ──────────────► Spring Boot In-Memory STOMP Broker
                                              │
                                              ├── JDBC (TLS recommended) ──► PostgreSQL (Flyway V1–V7)
                                              └── Private REST API ────────► Supabase Storage (optional prod provider)
```

---

## 2. Backend Container Deployment (Render / Docker)

The repository includes a multi-stage production Dockerfile at [`backend/Dockerfile`](../backend/Dockerfile):
- **Builder stage:** `eclipse-temurin:21-jdk-jammy` — warms Maven dependencies, verifies `test-compile`, and builds the executable JAR (`-DskipTests` because repository integration tests require PostgreSQL).
- **Runtime stage:** `eclipse-temurin:21-jre-jammy` — runs as non-root system user `campuslms` with container-aware JVM memory settings (`-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0`).
- **Port binding:** Reads `${PORT:8080}` automatically (compatible with Render Web Services and similar PaaS platforms).

### Local Docker Build & Run

```bash
cd backend
docker build -t campuslms-backend .

docker run --rm -p 8080:8080 \
  -e SPRING_DATASOURCE_URL="jdbc:postgresql://host.docker.internal:5432/campuslms_dev" \
  -e SPRING_DATASOURCE_USERNAME="postgres" \
  -e SPRING_DATASOURCE_PASSWORD="<your-password>" \
  -e JWT_SECRET="<random-secret-at-least-32-bytes>" \
  -e FILE_STORAGE_PROVIDER="local" \
  campuslms-backend
```

Verify startup via the public health check:

```bash
curl http://localhost:8080/api/health
# Expected: {"status":"UP"}
```

---

## 3. Environment Variables Reference

Configure these securely in your hosting provider (never commit secrets). See [`.env.example`](../.env.example) for the complete template.

| Variable | Required | Default | Purpose |
|---|---|---|---|
| `PORT` | No | `8080` | HTTP server port (injected by Render) |
| `SPRING_DATASOURCE_URL` | **Yes** (prod) | `jdbc:postgresql://localhost:5432/campuslms_dev` | PostgreSQL JDBC URL |
| `SPRING_DATASOURCE_USERNAME` | **Yes** (prod) | `postgres` | PostgreSQL username |
| `SPRING_DATASOURCE_PASSWORD` | **Yes** (prod) | *(empty)* | PostgreSQL password |
| `SPRING_FLYWAY_ENABLED` | No | `true` | Run Flyway migrations `V1`–`V7` on startup |
| `JWT_SECRET` | **Yes** | *(empty — fails closed)* | HMAC signing secret (minimum 32 bytes / 256 bits) |
| `JWT_EXPIRATION_SECONDS` | No | `86400` | JWT access token lifetime in seconds |
| `FILE_STORAGE_PROVIDER` | No | `local` | `local` (filesystem) or `supabase` (private cloud bucket) |
| `STORAGE_BASE_PATH` | No | `./storage/campuslms` | Local storage root path (also legacy read fallback) |
| `SUPABASE_URL` | When `provider=supabase` | *(empty)* | Supabase project URL |
| `SUPABASE_SERVICE_ROLE_KEY` | When `provider=supabase` | *(empty)* | Backend-only service-role key for private bucket access |
| `SUPABASE_STORAGE_BUCKET` | No | `campuslms-private` | Private Supabase Storage bucket name |

### Fail-Closed Safeguards
- If `JWT_SECRET` is missing or shorter than 32 bytes, `JwtService` aborts startup.
- If `FILE_STORAGE_PROVIDER=supabase` and either `SUPABASE_URL` or `SUPABASE_SERVICE_ROLE_KEY` is missing, `StorageConfig` aborts startup.
- Hibernate runs with `ddl-auto: validate`; any mismatch between JPA entities and Flyway schema halts startup.

---

## 4. Database Setup & Migrations

1. Provision a PostgreSQL database (local PostgreSQL 16+ or managed PostgreSQL such as Supabase).
2. Flyway automatically applies versioned migrations from `backend/src/main/resources/db/migration/` (`V1` through `V7`) on application startup when `SPRING_FLYWAY_ENABLED=true`.
3. Verify schema integrity with the health endpoint and startup logs (`FlywayExecutor` + `ddl-auto: validate`).

> **Development-only Demo Seeding:** `DevDemoDataSeeder` (`app.seed-demo.enabled=true`) and `backend/src/main/resources/db/dev/demo_seed.sql` are strictly for **local development and manual testing**. `db/dev/` is intentionally outside Flyway's `db/migration/` directory and must never be enabled or executed in production.

---

## 5. Persistent File Storage (Production)

Because container filesystems on platforms like Render are ephemeral:
1. Create a **private** bucket in Supabase Storage (default name: `campuslms-private`).
2. Set `FILE_STORAGE_PROVIDER=supabase`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, and `SUPABASE_STORAGE_BUCKET` on the backend service.
3. Never expose `SUPABASE_SERVICE_ROLE_KEY` to Flutter clients. All file uploads and downloads are authenticated, authorized, and proxied through Spring Boot endpoints.

---

## 6. Flutter Client Configuration

`ApiConfig` (`frontend/lib/src/core/config/api_config.dart`) accepts compile-time overrides via `--dart-define`:

```bash
cd frontend
flutter build apk \
  --dart-define=API_BASE_URL=https://<your-backend-host>/api \
  --dart-define=API_WS_URL=wss://<your-backend-host>/ws
```

- When `API_WS_URL` is omitted and `API_BASE_URL` is provided, `ApiConfig.wsUrl` automatically derives `wss://` (from `https://`) or `ws://` (from `http://`) and rewrites `/api` to `/ws`.
- Debug cleartext HTTP traffic (`android:usesCleartextTraffic="true"`) is enabled **only** in `frontend/android/app/src/debug/AndroidManifest.xml`, not in release builds.

---

## 7. Pre-Production Checklist

- [ ] Strong random `JWT_SECRET` (≥ 32 bytes) configured via platform secrets.
- [ ] PostgreSQL connection uses TLS/SSL in production and non-default credentials.
- [ ] `APP_SEED_DEMO_ENABLED` is unset or `false`.
- [ ] `FILE_STORAGE_PROVIDER=supabase` with a **private** bucket (avoid ephemeral local storage in production).
- [ ] Tighten CORS `allowedOriginPatterns` in `SecurityConfig.java` if serving browser-based production clients.
- [ ] Configure Android release signing keystore in `frontend/android/key.properties` (gitignored; currently `build.gradle.kts` uses debug signing for local testing).
- [ ] Plan persistent client token storage (`flutter_secure_storage`) to replace `InMemoryTokenStorage` before end-user distribution.
- [ ] Plan external STOMP message broker if scaling the backend horizontally beyond one instance.
