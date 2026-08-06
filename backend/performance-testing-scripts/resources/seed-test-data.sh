#!/bin/bash
# ============================================================
# Fineract Test Data Seeder
# Creates clients, savings accounts, and loan applications
# via the REST API for performance testing
# ============================================================
#
# USAGE:
#   ./seed-test-data.sh [host] [port] [num_clients]
#
# EXAMPLE:
#   ./seed-test-data.sh localhost 8443 100

HOST="${1:-localhost}"
PORT="${2:-8443}"
NUM_CLIENTS="${3:-100}"
PROTOCOL="${4:-https}"
TENANT_ID="${5:-default}"
USERNAME="${6:-mifos}"
PASSWORD="${7:-password}"

BASE_URL="${PROTOCOL}://${HOST}:${PORT}/fineract-provider/api/v1"
CURL_OPTS="-s -k"

# JSON field extractor using Node.js
json_val() {
  local json="$1"
  local field="$2"
  echo "${json}" | node -e "
    let d='';
    process.stdin.on('data',c=>d+=c);
    process.stdin.on('end',()=>{
      try{
        const o=JSON.parse(d);
        const v=o['${field}'];
        if(v!==undefined&&v!==null) process.stdout.write(String(v));
      }catch(e){}
    });
  "
}

# JSON array first element field extractor
json_arr_first() {
  local json="$1"
  local field="$2"
  echo "${json}" | node -e "
    let d='';
    process.stdin.on('data',c=>d+=c);
    process.stdin.on('end',()=>{
      try{
        const o=JSON.parse(d);
        if(Array.isArray(o)&&o.length>0){
          const v=o[0]['${field}'];
          if(v!==undefined&&v!==null) process.stdout.write(String(v));
        }
      }catch(e){}
    });
  "
}

echo "============================================================"
echo " Fineract Test Data Seeder"
echo "============================================================"
echo " Target: ${BASE_URL}"
echo " Tenant: ${TENANT_ID}"
echo " Clients to create: ${NUM_CLIENTS}"
echo "============================================================"
echo ""

# ============================================================
# STEP 1: AUTHENTICATE
# ============================================================
echo "[1/7] Authenticating..."
AUTH_RESPONSE=$(curl ${CURL_OPTS} -X POST \
  "${BASE_URL}/authentication?tenantIdentifier=${TENANT_ID}" \
  -H "Content-Type: application/json" \
  -H "Fineract-Platform-TenantId: ${TENANT_ID}" \
  -d "{\"username\":\"${USERNAME}\",\"password\":\"${PASSWORD}\"}")

AUTH_TOKEN=$(json_val "${AUTH_RESPONSE}" "base64EncodedAuthenticationKey")

if [ -z "${AUTH_TOKEN}" ]; then
  echo "ERROR: Authentication failed!"
  echo "Response: ${AUTH_RESPONSE}"
  exit 1
fi

echo "  Authentication successful. Token: ${AUTH_TOKEN:0:20}..."
echo ""

# Common headers for all subsequent requests
AUTH_HEADER="Authorization: Basic ${AUTH_TOKEN}"
TENANT_HEADER="Fineract-Platform-TenantId: ${TENANT_ID}"
CONTENT_TYPE="Content-Type: application/json"

# Helper function for API calls
api_post() {
  local endpoint="$1"
  local payload="$2"
  curl ${CURL_OPTS} -X POST "${BASE_URL}${endpoint}" \
    -H "${AUTH_HEADER}" \
    -H "${TENANT_HEADER}" \
    -H "${CONTENT_TYPE}" \
    -d "${payload}"
}

api_get() {
  local endpoint="$1"
  curl ${CURL_OPTS} -X GET "${BASE_URL}${endpoint}" \
    -H "${AUTH_HEADER}" \
    -H "${TENANT_HEADER}" \
    -H "${CONTENT_TYPE}"
}

# ============================================================
# STEP 2: VERIFY/CREATE OFFICE
# ============================================================
echo "[2/7] Checking offices..."
OFFICES=$(api_get "/offices")
OFFICE_ID=$(json_arr_first "${OFFICES}" "id")

if [ -z "${OFFICE_ID}" ]; then
  echo "  Creating head office..."
  OFFICE_RESP=$(api_post "/offices" '{
    "name": "Head Office",
    "dateFormat": "dd MMMM yyyy",
    "locale": "en",
    "openingDate": "01 January 2020"
  }')
  OFFICE_ID=$(json_val "${OFFICE_RESP}" "officeId")
fi
echo "  Office ID: ${OFFICE_ID}"
echo ""

# ============================================================
# STEP 3: CREATE SAVINGS PRODUCT
# ============================================================
echo "[3/7] Creating savings product..."
EXISTING_SAVINGS_PRODUCTS=$(api_get "/savingsproducts")
SAVINGS_PRODUCT_ID=$(json_arr_first "${EXISTING_SAVINGS_PRODUCTS}" "id")

if [ -z "${SAVINGS_PRODUCT_ID}" ]; then
  SAVINGS_PROD_RESP=$(api_post "/savingsproducts" '{
    "name": "PerfTest Savings Product",
    "shortName": "PTSP",
    "description": "Savings product for performance testing",
    "currencyCode": "USD",
    "digitsAfterDecimal": 2,
    "inMultiplesOf": 0,
    "locale": "en",
    "nominalAnnualInterestRate": 5,
    "interestCompoundingPeriodType": 1,
    "interestPostingPeriodType": 4,
    "interestCalculationType": 1,
    "interestCalculationDaysInYearType": 365,
    "accountingRule": 1,
    "minRequiredOpeningBalance": 0,
    "allowOverdraft": false,
    "enforceMinRequiredBalance": false
  }')
  SAVINGS_PRODUCT_ID=$(json_val "${SAVINGS_PROD_RESP}" "resourceId")
  echo "  Created savings product ID: ${SAVINGS_PRODUCT_ID}"
else
  echo "  Using existing savings product ID: ${SAVINGS_PRODUCT_ID}"
fi
echo ""

# ============================================================
# STEP 4: CREATE LOAN PRODUCT
# ============================================================
echo "[4/7] Creating loan product..."
EXISTING_LOAN_PRODUCTS=$(api_get "/loanproducts")
LOAN_PRODUCT_ID=$(json_arr_first "${EXISTING_LOAN_PRODUCTS}" "id")

if [ -z "${LOAN_PRODUCT_ID}" ]; then
  LOAN_PROD_RESP=$(api_post "/loanproducts" '{
    "name": "PerfTest Loan Product",
    "shortName": "PTLP",
    "description": "Loan product for performance testing",
    "currencyCode": "USD",
    "digitsAfterDecimal": 2,
    "inMultiplesOf": 0,
    "principal": 10000,
    "minPrincipal": 1000,
    "maxPrincipal": 100000,
    "numberOfRepayments": 12,
    "minNumberOfRepayments": 1,
    "maxNumberOfRepayments": 36,
    "repaymentEvery": 1,
    "repaymentFrequencyType": 2,
    "interestRatePerPeriod": 12,
    "minInterestRatePerPeriod": 1,
    "maxInterestRatePerPeriod": 24,
    "interestRateFrequencyType": 2,
    "amortizationType": 1,
    "interestType": 0,
    "interestCalculationPeriodType": 1,
    "transactionProcessingStrategyCode": "mifos-standard-strategy",
    "accountingRule": 1,
    "daysInYearType": 365,
    "daysInMonthType": 30,
    "isInterestRecalculationEnabled": false,
    "locale": "en",
    "dateFormat": "dd MMMM yyyy"
  }')
  LOAN_PRODUCT_ID=$(json_val "${LOAN_PROD_RESP}" "resourceId")
  echo "  Created loan product ID: ${LOAN_PRODUCT_ID}"
else
  echo "  Using existing loan product ID: ${LOAN_PRODUCT_ID}"
fi
echo ""

# ============================================================
# STEP 5: CREATE CLIENTS
# ============================================================
echo "[5/7] Creating ${NUM_CLIENTS} clients..."
CLIENT_IDS=()
TODAY=$(date +"%d %B %Y")
ERRORS=0
SUCCESS=0

for i in $(seq 1 ${NUM_CLIENTS}); do
  UUID=$(node -e "const c=require('crypto');process.stdout.write(c.randomUUID())")
  MOBILE=$((RANDOM % 9000000000 + 1000000000))

  CLIENT_RESP=$(api_post "/clients" "{
    \"officeId\": ${OFFICE_ID},
    \"legalFormId\": 1,
    \"firstname\": \"Perf_${i}\",
    \"lastname\": \"User_${UUID:0:8}\",
    \"externalId\": \"EXT_${UUID}\",
    \"dateFormat\": \"dd MMMM yyyy\",
    \"locale\": \"en\",
    \"active\": true,
    \"activationDate\": \"${TODAY}\",
    \"submittedOnDate\": \"${TODAY}\",
    \"mobileNo\": \"${MOBILE}\"
  }")

  CLIENT_ID=$(json_val "${CLIENT_RESP}" "clientId")

  if [ -n "${CLIENT_ID}" ]; then
    CLIENT_IDS+=("${CLIENT_ID}")
    SUCCESS=$((SUCCESS + 1))
  else
    ERRORS=$((ERRORS + 1))
    if [ ${ERRORS} -le 3 ]; then
      echo "  WARNING (client ${i}): ${CLIENT_RESP}"
    fi
  fi

  if [ $((i % 20)) -eq 0 ]; then
    echo "  Progress: ${i}/${NUM_CLIENTS} (success: ${SUCCESS}, errors: ${ERRORS})"
  fi
done

echo "  Clients created: ${SUCCESS}, Errors: ${ERRORS}"
echo ""

# ============================================================
# STEP 6: CREATE SAVINGS ACCOUNTS & APPROVE/ACTIVATE
# ============================================================
echo "[6/7] Creating savings accounts for clients..."
SAVINGS_IDS=()
SAVINGS_SUCCESS=0
SAVINGS_ERRORS=0
COUNTER=0

for CLIENT_ID in "${CLIENT_IDS[@]}"; do
  COUNTER=$((COUNTER + 1))
  UNIQUE_SUFFIX=$(node -e "process.stdout.write(Date.now().toString(36)+Math.random().toString(36).slice(2,6))")

  # Create savings account
  SAVINGS_RESP=$(api_post "/savingsaccounts" "{
    \"clientId\": ${CLIENT_ID},
    \"productId\": ${SAVINGS_PRODUCT_ID},
    \"locale\": \"en\",
    \"dateFormat\": \"dd MMMM yyyy\",
    \"submittedOnDate\": \"${TODAY}\",
    \"externalId\": \"SAV_${CLIENT_ID}_${UNIQUE_SUFFIX}\"
  }")

  SAVINGS_ID=$(json_val "${SAVINGS_RESP}" "savingsId")

  if [ -n "${SAVINGS_ID}" ]; then
    # Approve savings account
    api_post "/savingsaccounts/${SAVINGS_ID}?command=approve" "{
      \"approvedOnDate\": \"${TODAY}\",
      \"locale\": \"en\",
      \"dateFormat\": \"dd MMMM yyyy\"
    }" > /dev/null 2>&1

    # Activate savings account
    api_post "/savingsaccounts/${SAVINGS_ID}?command=activate" "{
      \"activatedOnDate\": \"${TODAY}\",
      \"locale\": \"en\",
      \"dateFormat\": \"dd MMMM yyyy\"
    }" > /dev/null 2>&1

    # Make an initial deposit
    api_post "/savingsaccounts/${SAVINGS_ID}/transactions?command=deposit" "{
      \"locale\": \"en\",
      \"dateFormat\": \"dd MMMM yyyy\",
      \"transactionDate\": \"${TODAY}\",
      \"transactionAmount\": 5000,
      \"paymentTypeId\": 1
    }" > /dev/null 2>&1

    SAVINGS_IDS+=("${SAVINGS_ID}")
    SAVINGS_SUCCESS=$((SAVINGS_SUCCESS + 1))
  else
    SAVINGS_ERRORS=$((SAVINGS_ERRORS + 1))
    if [ ${SAVINGS_ERRORS} -le 3 ]; then
      echo "  WARNING (savings for client ${CLIENT_ID}): ${SAVINGS_RESP}"
    fi
  fi

  if [ $((COUNTER % 20)) -eq 0 ]; then
    echo "  Progress: ${COUNTER}/${#CLIENT_IDS[@]} (success: ${SAVINGS_SUCCESS}, errors: ${SAVINGS_ERRORS})"
  fi
done

echo "  Savings accounts created: ${SAVINGS_SUCCESS}, Errors: ${SAVINGS_ERRORS}"
echo ""

# ============================================================
# STEP 7: CREATE LOAN APPLICATIONS
# ============================================================
echo "[7/7] Creating loan applications for clients..."
LOAN_IDS=()
LOAN_SUCCESS=0
LOAN_ERRORS=0
COUNTER=0

for CLIENT_ID in "${CLIENT_IDS[@]}"; do
  COUNTER=$((COUNTER + 1))
  PRINCIPAL=$((RANDOM % 45000 + 5000))
  UNIQUE_SUFFIX=$(node -e "process.stdout.write(Date.now().toString(36)+Math.random().toString(36).slice(2,6))")

  LOAN_RESP=$(api_post "/loans" "{
    \"clientId\": ${CLIENT_ID},
    \"productId\": ${LOAN_PRODUCT_ID},
    \"principal\": ${PRINCIPAL},
    \"loanTermFrequency\": 12,
    \"loanTermFrequencyType\": 2,
    \"loanType\": \"individual\",
    \"numberOfRepayments\": 12,
    \"repaymentEvery\": 1,
    \"repaymentFrequencyType\": 2,
    \"interestRatePerPeriod\": 12,
    \"amortizationType\": 1,
    \"interestType\": 0,
    \"interestCalculationPeriodType\": 1,
    \"transactionProcessingStrategyCode\": \"mifos-standard-strategy\",
    \"expectedDisbursementDate\": \"${TODAY}\",
    \"submittedOnDate\": \"${TODAY}\",
    \"dateFormat\": \"dd MMMM yyyy\",
    \"locale\": \"en\",
    \"externalId\": \"LOAN_${CLIENT_ID}_${UNIQUE_SUFFIX}\"
  }")

  LOAN_ID=$(json_val "${LOAN_RESP}" "loanId")

  if [ -n "${LOAN_ID}" ]; then
    # Approve the loan
    api_post "/loans/${LOAN_ID}?command=approve" "{
      \"approvedOnDate\": \"${TODAY}\",
      \"locale\": \"en\",
      \"dateFormat\": \"dd MMMM yyyy\"
    }" > /dev/null 2>&1

    LOAN_IDS+=("${LOAN_ID}")
    LOAN_SUCCESS=$((LOAN_SUCCESS + 1))
  else
    LOAN_ERRORS=$((LOAN_ERRORS + 1))
    if [ ${LOAN_ERRORS} -le 3 ]; then
      echo "  WARNING (loan for client ${CLIENT_ID}): ${LOAN_RESP}"
    fi
  fi

  if [ $((COUNTER % 20)) -eq 0 ]; then
    echo "  Progress: ${COUNTER}/${#CLIENT_IDS[@]} (success: ${LOAN_SUCCESS}, errors: ${LOAN_ERRORS})"
  fi
done

echo "  Loan applications created: ${LOAN_SUCCESS}, Errors: ${LOAN_ERRORS}"
echo ""

# ============================================================
# SUMMARY
# ============================================================
echo "============================================================"
echo " SEEDING COMPLETE"
echo "============================================================"
echo " Clients:           ${SUCCESS}"
echo " Savings Accounts:  ${SAVINGS_SUCCESS} (approved + activated + deposited)"
echo " Loan Applications: ${LOAN_SUCCESS} (submitted + approved)"
echo ""
echo " Product IDs:"
echo "   Savings Product: ${SAVINGS_PRODUCT_ID}"
echo "   Loan Product:    ${LOAN_PRODUCT_ID}"
echo "   Office:          ${OFFICE_ID}"
echo "============================================================"
echo ""
echo "Now run: ./generate-test-data.sh"
echo "to extract the seeded data into CSV files for JMeter."
