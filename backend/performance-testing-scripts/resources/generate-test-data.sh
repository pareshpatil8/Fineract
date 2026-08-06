#!/bin/bash
# ============================================================
# Generate Test Data for Fineract Performance Test
# Creates CSV files with pre-existing entity IDs from your database
# ============================================================
#
# PREREQUISITES:
# - PostgreSQL client (psql) installed
# - Access to Fineract database
#
# USAGE:
#   ./generate-test-data.sh [db_host] [db_name] [db_user] [db_password] [db_port]

DB_HOST="${1:-localhost}"
DB_NAME="${2:-fineract_default}"
DB_USER="${3:-fineract}"
DB_PASS="${4:-admin123}"
DB_PORT="${5:-5432}"
OUTPUT_DIR="testdata"

export PGPASSWORD="${DB_PASS}"

echo "Generating test data from PostgreSQL: ${DB_HOST}:${DB_PORT}/${DB_NAME}"
echo "Output directory: ${OUTPUT_DIR}"

mkdir -p "${OUTPUT_DIR}"

# Extract Client IDs (active clients)
echo "Extracting client IDs..."
psql -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d "${DB_NAME}" -t -A -F',' -c "
SELECT id, display_name, external_id
FROM m_client
WHERE status_enum = 300
ORDER BY RANDOM()
LIMIT 5000;
" > "${OUTPUT_DIR}/client_ids_raw.csv"

echo "clientId,clientName,externalId" > "${OUTPUT_DIR}/client_ids.csv"
cat "${OUTPUT_DIR}/client_ids_raw.csv" >> "${OUTPUT_DIR}/client_ids.csv"
rm -f "${OUTPUT_DIR}/client_ids_raw.csv"

# Extract Loan IDs (active/approved loans)
echo "Extracting loan IDs..."
psql -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d "${DB_NAME}" -t -A -F',' -c "
SELECT id, account_no
FROM m_loan
WHERE loan_status_id IN (300, 200)
ORDER BY RANDOM()
LIMIT 5000;
" > "${OUTPUT_DIR}/loan_ids_raw.csv"

echo "loanId,loanAccountNo" > "${OUTPUT_DIR}/loan_ids.csv"
cat "${OUTPUT_DIR}/loan_ids_raw.csv" >> "${OUTPUT_DIR}/loan_ids.csv"
rm -f "${OUTPUT_DIR}/loan_ids_raw.csv"

# Extract Savings IDs (active savings accounts)
echo "Extracting savings IDs..."
psql -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d "${DB_NAME}" -t -A -F',' -c "
SELECT sa.id, sa.account_no, sa.product_id
FROM m_savings_account sa
WHERE sa.status_enum = 300
ORDER BY RANDOM()
LIMIT 5000;
" > "${OUTPUT_DIR}/savings_ids_raw.csv"

echo "savingsId,savingsAccountNo,savingsProductId" > "${OUTPUT_DIR}/savings_ids.csv"
cat "${OUTPUT_DIR}/savings_ids_raw.csv" >> "${OUTPUT_DIR}/savings_ids.csv"
rm -f "${OUTPUT_DIR}/savings_ids_raw.csv"

# Extract Product IDs
echo "Extracting product IDs..."
psql -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d "${DB_NAME}" -t -A -F',' -c "
SELECT lp.id AS loanProductId, sp.id AS savingsProductId, 1 AS officeId
FROM m_product_loan lp
CROSS JOIN m_savings_product sp
LIMIT 20;
" > "${OUTPUT_DIR}/product_ids_raw.csv"

echo "loanProductId,savingsProductId,officeId" > "${OUTPUT_DIR}/product_ids.csv"
cat "${OUTPUT_DIR}/product_ids_raw.csv" >> "${OUTPUT_DIR}/product_ids.csv"
rm -f "${OUTPUT_DIR}/product_ids_raw.csv"

unset PGPASSWORD

echo ""
echo "============================================================"
echo "Test data generation complete!"
echo "Files created:"
ls -la "${OUTPUT_DIR}"/*.csv
echo ""
echo "Record counts:"
wc -l "${OUTPUT_DIR}"/*.csv
echo "============================================================"
echo ""
echo "IMPORTANT: Copy testdata/ directory to ALL JMeter worker nodes"
echo "at the same relative path as the .jmx file."
