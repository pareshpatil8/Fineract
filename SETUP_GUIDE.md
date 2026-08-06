# Fineract Application Setup Guide

## Prerequisites

| Software | Version | Purpose |
|----------|---------|---------|
| Java (JDK) | 17+ | Backend runtime |
| PostgreSQL | 18.x | Database |
| Node.js | 24.x | Frontend build/dev |
| npm | (bundled with Node) | Package manager |
| Git | latest | Version control |

---

## 1. PostgreSQL Setup

### 1.1 Install PostgreSQL

Download and install PostgreSQL 18.x from https://www.postgresql.org/download/

During installation, set the `postgres` superuser password (e.g., `admin`).

### 1.2 Create Fineract Role

```bash
psql -h localhost -p 5432 -U postgres -d postgres
```

```sql
CREATE ROLE fineract WITH LOGIN SUPERUSER CREATEDB PASSWORD 'admin123';
```

### 1.3 Create Databases

```sql
CREATE DATABASE fineract_tenants OWNER fineract ENCODING 'UTF8';
CREATE DATABASE fineract_default OWNER fineract ENCODING 'UTF8';
\q
```

### 1.4 Restore Database Backups

```bash
# Restore tenant registry
pg_restore -h localhost -p 5432 -U fineract -d fineract_tenants --no-owner --no-privileges fineract_tenent_bkp

# Restore financial data
pg_restore -h localhost -p 5432 -U fineract -d fineract_default --no-owner --no-privileges fineract_default_bkp
```

> **Note:** If `fineract_tenent_bkp` restores as empty, the tenant tables may be in the `postgreg` dump. In that case:
> ```bash
> # Restore from postgreg dump into fineract_tenants
> pg_restore -h localhost -p 5432 -U fineract -d fineract_tenants --no-owner --no-privileges postgreg
> ```
> Or manually copy tables:
> ```bash
> pg_dump -h localhost -p 5432 -U fineract -d postgres \
>   -t databasechangelog -t databasechangeloglock \
>   -t tenant_server_connections -t tenants -t timezones \
>   --no-owner --no-privileges | \
>   psql -h localhost -p 5432 -U fineract -d fineract_tenants
> ```

### 1.5 Verify Setup

```bash
# Check tenant exists
psql -h localhost -p 5432 -U fineract -d fineract_tenants -c "SELECT id, identifier, name FROM tenants;"

# Expected output:
#  id | identifier |        name
# ----+------------+---------------------
#   1 | default    | Default Demo Tenant

# Check tenant connection points to fineract_default
psql -h localhost -p 5432 -U fineract -d fineract_tenants -c "SELECT schema_server, schema_name, schema_server_port FROM tenant_server_connections;"

# Expected output:
#  schema_server | schema_name      | schema_server_port
# ---------------+------------------+--------------------
#  localhost     | fineract_default | 5432

# Check default DB has tables
psql -h localhost -p 5432 -U fineract -d fineract_default -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public';"

# Expected: ~262 tables
```

### 1.6 Update Tenant Connection (if needed)

If your PostgreSQL host/port/credentials differ from defaults:

```sql
-- Connect to fineract_tenants
psql -h localhost -p 5432 -U fineract -d fineract_tenants

-- Update connection details
UPDATE tenant_server_connections
SET schema_server = 'YOUR_HOST',
    schema_server_port = 'YOUR_PORT',
    schema_username = 'YOUR_USER',
    schema_password = 'YOUR_PASSWORD'
WHERE id = 1;
```

---

## 2. Backend Setup

### 2.1 Configure Application Properties

Edit `backend/application.properties`:

```properties
# Database connection (update if your credentials differ)
spring.datasource.hikari.driverClassName=org.postgresql.Driver
spring.datasource.hikari.jdbcUrl=jdbc:postgresql://localhost:5432/fineract_tenants
spring.datasource.hikari.username=fineract
spring.datasource.hikari.password=admin123

spring.jpa.database-platform=org.eclipse.persistence.platform.database.PostgreSQLPlatform

# Tenant DB connection
fineract.tenant.host=localhost
fineract.tenant.port=5432
fineract.tenant.username=fineract
fineract.tenant.password=admin123

# Read-only replica (same as primary for single-server setup)
fineract.tenant.read-only-host=localhost
fineract.tenant.read-only-port=5432
fineract.tenant.read-only-username=fineract
fineract.tenant.read-only-password=admin123

fineract.database.schemausername=fineract
fineract.database.schemapassword=admin123
```

### 2.2 Start Backend

```bash
cd backend
java -jar fineract-provider-1.14.0.jar
```

Backend starts on **https://localhost:8443** (self-signed SSL).

### 2.3 Verify Backend

```bash
# Health check
curl -sk https://localhost:8443/fineract-provider/actuator/health

# API test (default credentials: mifos/password)
curl -sk https://localhost:8443/fineract-provider/api/v1/offices \
  -H "Authorization: Basic bWlmb3M6cGFzc3dvcmQ=" \
  -H "Fineract-Platform-TenantId: default" \
  -H "Content-Type: application/json"
```

---

## 3. Frontend Setup

### 3.1 Install Dependencies

```bash
cd frontend
npm install
```

### 3.2 Dev Proxy Configuration

The file `frontend/proxy.conf.js` routes API calls to the backend. Default config proxies `/fineract-provider` to `https://localhost:8443`. Update if your backend runs elsewhere.

### 3.3 Start Development Server

```bash
npm start
```

Frontend available at **http://localhost:4200**

### 3.4 Login

| Field | Value |
|-------|-------|
| Username | `mifos` |
| Password | `password` |
| Tenant | `default` |

---

## 4. Docker Deployment (Alternative)

### 4.1 Full Stack with Docker Compose

```bash
cd frontend
docker compose -f docker-compose.e2e.yml up
```

This starts:
- PostgreSQL (with init scripts)
- Fineract backend
- Angular frontend (via nginx)

### 4.2 Frontend Only (with external backend)

```bash
cd frontend
docker compose up
```

---

## 5. Connection Summary

| Service | URL | Protocol |
|---------|-----|----------|
| Frontend (dev) | http://localhost:4200 | HTTP |
| Backend API | https://localhost:8443/fineract-provider/api/v1/ | HTTPS |
| PostgreSQL | localhost:5432 | TCP |
| Actuator | https://localhost:8443/fineract-provider/actuator/ | HTTPS |

---

## 6. Troubleshooting & Known Issues

---

### 6.1 SSL Keystore Missing (Backend won't bind to port 8443)

**Symptom:** Backend starts, logs show Spring Boot banner and DB connection succeeds, but port 8443 never opens. Process hangs or exits silently.

**Cause:** Fineract 1.14.0 is configured for HTTPS but `keystore.jks` is not included in the project.

**Fix:** Generate a self-signed keystore in the `backend/` directory:

```bash
cd backend
keytool -genkeypair \
  -alias fineract \
  -keyalg RSA \
  -keysize 2048 \
  -storetype PKCS12 \
  -keystore keystore.jks \
  -validity 3650 \
  -storepass fineract \
  -keypass fineract \
  -dname "CN=localhost, OU=Fineract, O=Apache, L=Local, S=Local, C=US"
```

Then add to `application.properties` if not already present:

```properties
server.ssl.enabled=true
server.ssl.key-store=keystore.jks
server.ssl.key-store-password=fineract
server.ssl.key-store-type=PKCS12
server.ssl.key-alias=fineract
server.port=8443
```

---

### 6.2 Tenant Connection Password Mismatch

**Symptom:** Backend starts, connects to `fineract_tenants`, finds the "default" tenant, but then fails with `password authentication failed` when connecting to `fineract_default`.

**Cause:** The `tenant_server_connections` table stores the DB password used to connect to each tenant's database. The backup may have a stale password (e.g., `fineract123`) that doesn't match the actual PostgreSQL role password (`admin123`).

**Fix:**

```sql
psql -h localhost -p 5432 -U fineract -d fineract_tenants

-- Check current values
SELECT id, schema_server, schema_name, schema_username, schema_password
FROM tenant_server_connections;

-- Fix password to match actual DB credentials
UPDATE tenant_server_connections
SET schema_password = 'admin123',
    schema_username = 'fineract'
WHERE id = 1;
```

---

### 6.3 Empty fineract_tenants After Restore

**Symptom:** `pg_restore` of `fineract_tenent_bkp` succeeds with no errors but `\dt` shows no tables.

**Cause:** The `fineract_tenent_bkp` file was dumped when the `fineract_tenants` database was empty — the actual tenant tables were created in the `postgres` database by Fineract's initial setup (stored in the `postgreg` dump).

**Fix:** Copy tables from the `postgreg` dump into `fineract_tenants`:

```bash
# Option A: Restore postgreg dump directly into fineract_tenants
pg_restore -h localhost -p 5432 -U fineract -d fineract_tenants \
  --no-owner --no-privileges postgreg

# Option B: If tables exist in postgres DB, pipe them over
pg_dump -h localhost -p 5432 -U fineract -d postgres \
  -t databasechangelog -t databasechangeloglock \
  -t tenant_server_connections -t tenants -t timezones \
  --no-owner --no-privileges | \
  psql -h localhost -p 5432 -U fineract -d fineract_tenants
```

**Verify:**
```bash
psql -h localhost -p 5432 -U fineract -d fineract_tenants \
  -c "SELECT id, identifier, name FROM tenants;"
# Should show: 1 | default | Default Demo Tenant
```

---

### 6.4 PostgreSQL Authentication Failures

**Symptom:** `psql` or backend returns `FATAL: password authentication failed for user "fineract"`.

**Cause:** The `fineract` role either doesn't exist or has a different password than expected.

**Fix:**

```bash
# Connect as superuser (password set during PostgreSQL install)
psql -h localhost -p 5432 -U postgres -d postgres

# Create role if missing
CREATE ROLE fineract WITH LOGIN SUPERUSER CREATEDB PASSWORD 'admin123';

# Or reset password if role exists
ALTER ROLE fineract WITH PASSWORD 'admin123';
```

> **Note:** On a fresh PostgreSQL install, the `postgres` superuser password is whatever you set during installation. Common values: `admin`, `postgres`, `password`. Check `pg_hba.conf` if unsure about auth method.

---

### 6.5 pg_restore Errors: "relation already exists"

**Symptom:** `pg_restore` throws many errors like `relation "tenants" already exists`, `duplicate key value violates unique constraint`.

**Cause:** You're restoring into a database that already has the schema (e.g., restoring `postgreg` into the `postgres` DB which was already set up).

**Fix:** This is safe to ignore if the data was already there. To do a clean restore:

```bash
# Drop and recreate the target database
psql -h localhost -p 5432 -U postgres -c "DROP DATABASE fineract_tenants;"
psql -h localhost -p 5432 -U postgres -c "CREATE DATABASE fineract_tenants OWNER fineract ENCODING 'UTF8';"

# Then restore
pg_restore -h localhost -p 5432 -U fineract -d fineract_tenants \
  --no-owner --no-privileges <dump_file>
```

Or use `--clean` flag to drop objects before creating:
```bash
pg_restore --clean --if-exists -h localhost -p 5432 -U fineract -d fineract_tenants \
  --no-owner --no-privileges <dump_file>
```

---

### 6.6 Liquibase Lock Prevents Startup

**Symptom:** Backend hangs at startup with `Waiting for changelog lock...` or `Could not acquire change log lock`.

**Cause:** A previous startup was killed mid-migration, leaving the Liquibase lock active.

**Fix:**

```sql
-- Run on BOTH databases (fineract_tenants and fineract_default)
UPDATE databasechangeloglock SET locked = false, lockgranted = NULL, lockedby = NULL WHERE id = 1;
```

```bash
psql -h localhost -p 5432 -U fineract -d fineract_tenants \
  -c "UPDATE databasechangeloglock SET locked=false, lockgranted=NULL, lockedby=NULL WHERE id=1;"

psql -h localhost -p 5432 -U fineract -d fineract_default \
  -c "UPDATE databasechangeloglock SET locked=false, lockgranted=NULL, lockedby=NULL WHERE id=1;"
```

---

### 6.7 Port 8443 Already in Use

**Symptom:** Backend fails with `java.net.BindException: Address already in use`.

**Fix:**

```bash
# Windows: find what's using port 8443
netstat -ano | findstr 8443

# Kill by PID
taskkill /F /PID <PID>

# Linux/Mac
lsof -i :8443
kill -9 <PID>
```

---

### 6.8 Frontend Proxy Errors / ECONNREFUSED

**Symptom:** Angular dev server runs but API calls fail with `ECONNREFUSED` or `502 Bad Gateway`.

**Cause:** Backend is not running on https://localhost:8443.

**Fix:**
1. Start backend first: `java -jar fineract-provider-1.14.0.jar`
2. Wait for `Started ServerApplication` in logs (~30-60 seconds)
3. Then start frontend: `npm start`

If backend is on a different host/port, update `frontend/proxy.conf.js`:
```javascript
const PROXY_CONFIG = {
  "/fineract-provider": {
    target: "https://YOUR_HOST:YOUR_PORT",
    secure: false,  // accept self-signed certs
    changeOrigin: true
  }
};
```

---

### 6.9 CORS Errors in Browser

**Symptom:** Browser console shows `Access-Control-Allow-Origin` errors.

**Cause:** Accessing the backend directly (https://localhost:8443) from frontend (http://localhost:4200) without the proxy.

**Fix:** Always use the Angular dev proxy (`npm start` uses `proxy.conf.js` to route API calls through the same origin). Never call the backend URL directly from the browser in development.

---

### 6.10 SSL Certificate Errors in Browser

**Symptom:** Browser shows "Your connection is not private" when visiting https://localhost:8443.

**Fix:**
1. Open https://localhost:8443 directly in the browser
2. Click "Advanced" → "Proceed to localhost (unsafe)"
3. This makes the browser trust the self-signed cert for the session
4. Alternatively, add `--ignore-certificate-errors` flag when launching Chrome (dev only)

For `curl`, always use `-k` flag:
```bash
curl -sk https://localhost:8443/fineract-provider/actuator/health
```

---

### 6.11 Run Report Endpoints Return 403

**Symptom:** API calls to `/runreports/Active%20Loans%20-%20Summary` or `/runreports/Loans%20Pending%20Approval` return HTTP 403.

**Cause:** The default `mifos` user doesn't have report execution permissions for those specific reports.

**Fix:** Grant report permissions via the API or database:
```bash
# Check user permissions
curl -sk "https://localhost:8443/fineract-provider/api/v1/users/1?fields=selectedRoles" \
  -H "Authorization: Basic bWlmb3M6cGFzc3dvcmQ=" \
  -H "Fineract-Platform-TenantId: default"
```

Or assign the Super User role which has all permissions.

---

### 6.12 JMeter Authentication Returns 401

**Symptom:** JMeter test plan's authentication request to `/fineract-provider/api/v1/authentication` returns 401.

**Cause:** Spring Security filter order issue — the auth endpoint behaves differently when called from JMeter vs curl due to header handling.

**Fix:** Skip the auth endpoint. Use a JSR223 PreProcessor (Groovy) to compute the Base64 token directly:

```groovy
import java.util.Base64
def credentials = vars.get("username") + ":" + vars.get("password")
def token = Base64.getEncoder().encodeToString(credentials.getBytes("UTF-8"))
vars.put("authToken", token)
```

Then use `Authorization: Basic ${authToken}` header in all requests.

---

### 6.13 Node.js Version Mismatch (Frontend)

**Symptom:** `npm install` fails or Angular CLI throws compatibility errors.

**Cause:** Wrong Node.js version. The project requires Node 24.x.

**Fix:**
```bash
# Check version
node --version

# Use nvm to switch (if installed)
nvm install 24
nvm use 24

# Or check .nvmrc
cat frontend/.nvmrc
# → 24.14.0
```

---

### 6.14 npm install Fails with Dependency Conflicts

**Symptom:** `npm install` throws `ERESOLVE` peer dependency conflicts.

**Fix:**
```bash
cd frontend
npm install --legacy-peer-deps
```

---

### 6.15 Backend Startup Slow (30-90 seconds)

**Symptom:** Backend takes a long time between `Starting ServerApplication` and actually being ready.

**Cause:** Normal. Fineract runs Liquibase migrations on first startup, initializes EclipseLink JPA, sets up caches. First boot after a fresh DB restore is especially slow.

**Not an error.** Wait for this log line:
```
Started ServerApplication in XX seconds
```

Then verify:
```bash
curl -sk https://localhost:8443/fineract-provider/actuator/health
```

---

### 6.16 Database Encoding / Locale Mismatch

**Symptom:** `pg_restore` warns about locale mismatch or data contains garbled characters.

**Cause:** The dump was taken on a system with locale `English_India.1252` but your system may differ.

**Fix:** Create databases with explicit encoding:
```sql
CREATE DATABASE fineract_tenants
  OWNER fineract
  ENCODING 'UTF8'
  LC_COLLATE 'English_India.1252'
  LC_CTYPE 'English_India.1252'
  TEMPLATE template0;
```

If your system doesn't have that locale, use your system's default — Fineract handles UTF8 fine regardless.

---

### 6.17 Java Version Incompatible

**Symptom:** `UnsupportedClassVersionError` or `class file version 65.0` errors on startup.

**Cause:** Fineract 1.14.0 requires Java 21+.

**Fix:**
```bash
java -version
# Must show: openjdk version "21.x.x" or higher

# If not, install JDK 21+
# Set JAVA_HOME and PATH accordingly
```

---

### 6.18 "schema_connection_parameters" Column Missing

**Symptom:** `pg_restore` of `postgreg` into `postgres` DB fails with `column "schema_connection_parameters" of relation "tenant_server_connections" does not exist`.

**Cause:** The existing `tenant_server_connections` table in the target DB is an older schema version that doesn't have the newer columns.

**Fix:** Drop the old tables first if doing a fresh setup:
```sql
DROP TABLE IF EXISTS tenants CASCADE;
DROP TABLE IF EXISTS tenant_server_connections CASCADE;
DROP TABLE IF EXISTS timezones CASCADE;
DROP TABLE IF EXISTS databasechangelog CASCADE;
DROP TABLE IF EXISTS databasechangeloglock CASCADE;
```

Then restore:
```bash
pg_restore -h localhost -p 5432 -U fineract -d fineract_tenants \
  --no-owner --no-privileges postgreg
```

---

### 6.19 Multiple Java Processes / Zombie Process

**Symptom:** Backend won't start because a previous instance is still running (port conflict or DB lock).

**Fix:**
```bash
# Windows: find all java processes
tasklist | findstr java

# Kill all
taskkill /F /IM java.exe

# Linux/Mac
pkill -f fineract-provider
```

---

### 6.20 Frontend Login Fails with "Invalid Tenant"

**Symptom:** Login screen shows error about invalid or missing tenant.

**Cause:** The tenant identifier in the frontend settings doesn't match what's in the database.

**Fix:** Verify tenant exists:
```bash
psql -h localhost -p 5432 -U fineract -d fineract_tenants \
  -c "SELECT identifier FROM tenants;"
# Should show: default
```

In the frontend login screen, ensure the tenant field is set to `default`.

---

## 7. Quick Diagnostic Commands

```bash
# Is PostgreSQL running?
pg_isready -h localhost -p 5432

# Can fineract user connect?
PGPASSWORD=admin123 psql -h localhost -p 5432 -U fineract -d fineract_tenants -c "SELECT 1;"

# Does tenant exist?
PGPASSWORD=admin123 psql -h localhost -p 5432 -U fineract -d fineract_tenants \
  -c "SELECT id, identifier, name FROM tenants;"

# Is tenant connection correct?
PGPASSWORD=admin123 psql -h localhost -p 5432 -U fineract -d fineract_tenants \
  -c "SELECT schema_server, schema_name, schema_server_port, schema_username, schema_password FROM tenant_server_connections;"

# Is backend port open?
netstat -an | findstr 8443       # Windows
ss -tlnp | grep 8443            # Linux

# Backend health check
curl -sk https://localhost:8443/fineract-provider/actuator/health

# API smoke test
curl -sk https://localhost:8443/fineract-provider/api/v1/offices \
  -H "Authorization: Basic bWlmb3M6cGFzc3dvcmQ=" \
  -H "Fineract-Platform-TenantId: default"

# Check Java version
java -version

# Check Node version
node --version

# Check for zombie Java processes (Windows)
tasklist | findstr java
```

---

## 8. Default Credentials

| System | Username | Password |
|--------|----------|----------|
| Fineract API | `mifos` | `password` |
| PostgreSQL (superuser) | `postgres` | *(set during install, e.g., `admin`)* |
| PostgreSQL (app user) | `fineract` | `admin123` |

> **Important:** The `tenant_server_connections.schema_password` in the DB must match the actual PostgreSQL password for the `fineract` role. If you change one, change both.

---

## 9. Recent UI Changes (ui-changes-clean branch)

| Change | Details |
|--------|---------|
| Dark mode | Full dark/light theme toggle via Angular Material theming |
| Collection sheet | Staff name column added, group filtering improved |
| Staff name display | Loan officer / staff name shown in relevant tables |
| OnPush change detection | Performance improvements across multiple components |
| Label Title Case | ~100+ field labels in `en-US.json` converted to Title Case |
| Login template fix | Removed nested HTML comment causing NG5002 build error |

---

## 10. File Reference

```
Fineract/
├── backend/
│   ├── application.properties          ← Backend config (edit this)
│   ├── keystore.jks                    ← SSL cert (generate if missing!)
│   ├── fineract-provider-1.14.0.jar    ← Main application
│   ├── fineract-provider.war           ← WAR deployment
│   ├── fineract-client-1.14.0.jar      ← Java SDK
│   └── fineract-avro-schemas-1.14.0.jar
├── frontend/
│   ├── package.json                    ← npm scripts & deps
│   ├── proxy.conf.js                   ← Dev API proxy
│   ├── angular.json                    ← Build config
│   ├── docker-compose.yml              ← Frontend container
│   └── docker-compose.e2e.yml          ← Full stack
├── fineract_default_bkp                ← DB dump: financial data
├── fineract_tenent_bkp                 ← DB dump: tenant registry (may be empty)
└── postgreg                            ← DB dump: tenant tables (use this if above is empty)
```
