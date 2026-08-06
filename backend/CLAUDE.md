# CLAUDE.md

## Project Overview
Apache Fineract 1.14.0 binary distribution with performance testing suite. This is a banking/microfinance platform (Mifos X) running on Spring Boot with PostgreSQL.

## Environment
- **OS**: Windows 11 (use bash via Git Bash)
- **Java**: Available on PATH
- **Node.js**: Available at `C:/Program Files/nodejs/node`
- **Python**: NOT available — use Node.js for JSON parsing
- **JMeter**: `D:/rohan.pawar/mifos/New folder/apache-jmeter-5.6.3/apache-jmeter-5.6.3/bin/jmeter`
- **PostgreSQL**: localhost:5432, user=fineract, password=admin123

## Fineract Configuration
- **Application**: `application.properties` in project root
- **Protocol**: HTTPS on port 8443 (self-signed cert, use `-k` with curl)
- **Tenant DB**: `fineract_tenants` (metadata only)
- **Data DB**: `fineract_default` (actual clients, loans, savings)
- **Auth**: HTTP Basic with base64(username:password) — default `mifos:password` → `bWlmb3M6cGFzc3dvcmQ=`
- **Tenant Header**: `Fineract-Platform-TenantId: default`

## Key Fineract 1.14 API Differences
- Uses `transactionProcessingStrategyCode` (string like "mifos-standard-strategy"), NOT `transactionProcessingStrategyId` (integer) — the old ID is unsupported
- Client creation requires `legalFormId` (1=Person, 2=Entity)
- Loan product requires `daysInYearType`, `daysInMonthType`, `isInterestRecalculationEnabled`
- Loan product does NOT accept `loanTermFrequency`/`loanTermFrequencyType`
- Loan application REQUIRES `loanTermFrequency` and `loanTermFrequencyType` (e.g., 12 months)
- Loan application does NOT accept `daysInYearType`, `daysInMonthType`, `isInterestRecalculationEnabled` (product-level only)
- Auth endpoint: POST `/fineract-provider/api/v1/authentication?tenantIdentifier=default` with JSON body `{"username":"...","password":"..."}`

## Performance Testing Scripts
Located in `performance-testing-scripts/`:

| File | Purpose |
|------|---------|
| `fineract-5000-users-load-test.jmx` | Main JMeter test plan |
| `seed-test-data.sh` | Seeds clients/savings/loans via REST API |
| `generate-test-data.sh` | Extracts entity IDs from PostgreSQL into CSVs |
| `run-distributed-test.sh` | Launches distributed JMeter test |
| `infrastructure-tuning-checklist.md` | PostgreSQL/Tomcat/JVM tuning guide |
| `testdata/*.csv` | CSV data files for JMeter |

## Common Commands

```bash
# Start Fineract
java -jar fineract-provider-1.14.0.jar

# Seed test data (100 clients + savings + loans)
cd performance-testing-scripts
bash seed-test-data.sh localhost 8443 100

# Extract IDs to CSV
bash generate-test-data.sh

# Run JMeter smoke test (5 threads, 60s)
"D:/rohan.pawar/mifos/New folder/apache-jmeter-5.6.3/apache-jmeter-5.6.3/bin/jmeter" -n \
  -t fineract-5000-users-load-test.jmx \
  -JthreadCount=5 -JrampUpPeriod=10 -JtestDuration=60 \
  -l results/smoke_test.jtl

# Quick API test
curl -s -k -X GET "https://localhost:8443/fineract-provider/api/v1/clients?limit=5" \
  -H "Authorization: Basic bWlmb3M6cGFzc3dvcmQ=" \
  -H "Fineract-Platform-TenantId: default" \
  -H "Content-Type: application/json"

# PostgreSQL queries
PGPASSWORD=admin123 psql -h localhost -p 5432 -U fineract -d fineract_default
```

## Frontend UI Changes (ui-changes-clean branch)
The frontend on this branch includes: dark mode toggle, collection sheet staff name column, OnPush change detection, Title Case labels fix (~100+ fields), and login template NG5002 build fix.

## Known Issues
- Run Report endpoints (`/runreports/Active%20Loans%20-%20Summary`, `/runreports/Loans%20Pending%20Approval`) return 403 for default user
- JMeter auth: use JSR223 PreProcessor with Groovy to compute Base64 token (the auth API endpoint returns 401 when called from JMeter due to Spring Security filter order)
