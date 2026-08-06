#!/bin/bash
# ============================================================
# Apache Fineract - Distributed Workflow Load Test Runner
# 5000 Concurrent Users × Full Banking Lifecycle
# ============================================================
#
# ARCHITECTURE:
#   5 Worker Nodes × 1000 threads each = 5000 virtual users
#   Each user executes: Auth → Create Client → GET Client →
#   Create Loan → Approve → Disburse → Savings Deposit
#
# PREREQUISITES:
#   1. JMeter 5.6+ on Master and all Worker nodes
#   2. jmeter-server running on each worker (port 1099)
#   3. testdata/product_ids.csv and testdata/savings_ids.csv
#      distributed to all workers at same relative path
#   4. Fineract server running with tuned HikariCP/PostgreSQL
#   5. Network latency < 5ms between workers and target server
#
# USAGE:
#   ./run-workflow-test.sh [host] [port] [target_tps] [duration_secs]
#
# EXAMPLES:
#   # 200 TPS for 5 minutes
#   ./run-workflow-test.sh localhost 8443 200 300
#
#   # Smoke test (10 TPS, 2 minutes)
#   ./run-workflow-test.sh localhost 8443 10 120
#
#   # Full test (3500 TPS, 1 hour, distributed)
#   ./run-workflow-test.sh fineract-server.example.com 8443 3500 3600
#
#   # Single-node (no distributed, local only)
#   DISTRIBUTED=false ./run-workflow-test.sh localhost 8443 200 300
#
# NON-GUI CLI (direct invocation without this script):
#   "D:/rohan.pawar/mifos/New folder/apache-jmeter-5.6.3/apache-jmeter-5.6.3/bin/jmeter" -n \
#     -t fineract-workflow-5000-users.jmx \
#     -R worker1:1099,worker2:1099,worker3:1099,worker4:1099,worker5:1099 \
#     -JthreadCount=1000 -JrampUpPeriod=300 -JtestDuration=3600 \
#     -Jhost=fineract-server -Jport=8443 -Jprotocol=https \
#     -JtargetThroughput=42000 \
#     -l results/workflow_results.jtl \
#     -j results/workflow_jmeter.log \
#     -e -o results/workflow_html_report
# ============================================================

set -euo pipefail

# ============================================================
# CONFIGURATION
# ============================================================
JMETER_HOME="${JMETER_HOME:-D:/rohan.pawar/mifos/New folder/apache-jmeter-5.6.3/apache-jmeter-5.6.3}"
TEST_PLAN="fineract-workflow-5000-users.jmx"
RESULTS_DIR="results"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Target server
HOST="${1:-${FINERACT_HOST:-localhost}}"
PORT="${2:-${FINERACT_PORT:-8443}}"
PROTOCOL="${FINERACT_PROTOCOL:-https}"
TENANT="${TENANT_ID:-default}"

# Target TPS (3rd argument) - auto-calculates threads, ramp-up, and throughput
TARGET_TPS="${3:-${TARGET_TPS:-200}}"
DURATION="${4:-${TEST_DURATION:-300}}"

# Auto-calculate load parameters from target TPS
# Assumes ~1s avg response time (conservative). Formula: threads = TPS × avg_response_time
# We use 1.5x multiplier to account for think times and pacing overhead
AVG_RESPONSE_SECS="${AVG_RESPONSE_SECS:-1}"
THREADS=$(( TARGET_TPS * AVG_RESPONSE_SECS * 3 / 2 ))
# Minimum 5 threads, maximum 2000 per node
if [ "${THREADS}" -lt 5 ]; then THREADS=5; fi
if [ "${THREADS}" -gt 2000 ]; then THREADS=2000; fi

# Ramp-up: 1 second per thread, capped at 120s
RAMP_UP=$(( THREADS ))
if [ "${RAMP_UP}" -gt 120 ]; then RAMP_UP=120; fi
if [ "${RAMP_UP}" -lt 10 ]; then RAMP_UP=10; fi

# Throughput in samples/min for JMeter's Constant Throughput Timer (mode 1 = all active threads)
TARGET_THROUGHPUT=$(( TARGET_TPS * 60 ))

# Allow overrides via env vars
THREADS="${THREADS_OVERRIDE:-${THREADS}}"
RAMP_UP="${RAMP_UP_OVERRIDE:-${RAMP_UP}}"
TARGET_THROUGHPUT="${THROUGHPUT_OVERRIDE:-${TARGET_THROUGHPUT}}"

# Distributed setup
DISTRIBUTED="${DISTRIBUTED:-true}"
WORKERS="${JMETER_WORKERS:-worker1:1099,worker2:1099,worker3:1099,worker4:1099,worker5:1099}"

# ============================================================
# JVM TUNING FOR JMETER
# ============================================================
# Scale JVM heap based on thread count
if [ "${THREADS}" -gt 500 ]; then
    export JVM_ARGS="${JVM_ARGS:--Xms4g -Xmx8g -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -XX:+ParallelRefProcEnabled -XX:+DisableExplicitGC -Djava.net.preferIPv4Stack=true}"
elif [ "${THREADS}" -gt 100 ]; then
    export JVM_ARGS="${JVM_ARGS:--Xms1g -Xmx4g -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -Djava.net.preferIPv4Stack=true}"
else
    export JVM_ARGS="${JVM_ARGS:--Xms512m -Xmx2g -XX:+UseG1GC -Djava.net.preferIPv4Stack=true}"
fi

# ============================================================
# PRE-FLIGHT CHECKS
# ============================================================
echo "============================================================"
echo " Apache Fineract - Workflow Performance Test"
echo "============================================================"
echo " Target:           ${PROTOCOL}://${HOST}:${PORT}"
echo " Tenant:           ${TENANT}"
echo " Target TPS:       ${TARGET_TPS}"
echo " Threads:          ${THREADS} (auto-calculated)"
echo " Ramp-up:          ${RAMP_UP}s"
echo " Duration:         ${DURATION}s"
echo " Throughput:       ${TARGET_THROUGHPUT} samples/min"
echo " Distributed:      ${DISTRIBUTED}"
if [ "${DISTRIBUTED}" = "true" ]; then
    echo " Workers:          ${WORKERS}"
    TOTAL_USERS=$((THREADS * 5))
else
    TOTAL_USERS=${THREADS}
fi
echo " Total VUsers:     ${TOTAL_USERS}"
echo " JVM Args:         ${JVM_ARGS}"
echo "============================================================"
echo ""

# Verify test plan exists
if [ ! -f "${TEST_PLAN}" ]; then
    echo "ERROR: Test plan not found: ${TEST_PLAN}"
    echo "  Expected at: $(pwd)/${TEST_PLAN}"
    exit 1
fi

# Verify test data files
for csv_file in testdata/product_ids.csv testdata/savings_ids.csv; do
    if [ ! -f "${csv_file}" ]; then
        echo "ERROR: Required CSV data file not found: ${csv_file}"
        echo "  Run './seed-test-data.sh' and './generate-test-data.sh' first"
        exit 1
    fi
done

# Create results directory
mkdir -p "${RESULTS_DIR}"

# Pre-flight connectivity check
echo "[$(date '+%H:%M:%S')] Pre-flight: Testing connectivity to ${HOST}:${PORT}..."
if command -v curl &>/dev/null; then
    HTTP_CODE=$(curl -s -k -o /dev/null -w "%{http_code}" \
        "${PROTOCOL}://${HOST}:${PORT}/fineract-provider/api/v1/offices/1" \
        -H "Authorization: Basic bWlmb3M6cGFzc3dvcmQ=" \
        -H "Fineract-Platform-TenantId: ${TENANT}" \
        --connect-timeout 10 2>/dev/null || echo "000")
    if [ "${HTTP_CODE}" = "000" ]; then
        echo "WARNING: Cannot reach Fineract at ${PROTOCOL}://${HOST}:${PORT}"
        echo "  Continuing anyway (server may be behind a load balancer)..."
    else
        echo "  Fineract responded with HTTP ${HTTP_CODE} - OK"
    fi
fi
echo ""

# ============================================================
# EXECUTE TEST
# ============================================================
echo "[$(date '+%H:%M:%S')] Starting load test..."
echo "  Results:  ${RESULTS_DIR}/workflow_${TIMESTAMP}.jtl"
echo "  Log:      ${RESULTS_DIR}/workflow_jmeter_${TIMESTAMP}.log"
echo "  Report:   ${RESULTS_DIR}/workflow_report_${TIMESTAMP}/index.html"
echo ""

# Build JMeter command
JMETER_CMD=("${JMETER_HOME}/bin/jmeter" -n -t "${TEST_PLAN}")

# Add distributed flag if enabled
if [ "${DISTRIBUTED}" = "true" ]; then
    JMETER_CMD+=(-R "${WORKERS}")
fi

# Add properties
JMETER_CMD+=(
    -Jhost="${HOST}"
    -Jport="${PORT}"
    -Jprotocol="${PROTOCOL}"
    -JtenantId="${TENANT}"
    -JthreadCount="${THREADS}"
    -JrampUpPeriod="${RAMP_UP}"
    -JtestDuration="${DURATION}"
    -JtargetThroughput="${TARGET_THROUGHPUT}"
    -l "${RESULTS_DIR}/workflow_${TIMESTAMP}.jtl"
    -j "${RESULTS_DIR}/workflow_jmeter_${TIMESTAMP}.log"
    -e -o "${RESULTS_DIR}/workflow_report_${TIMESTAMP}"
    -Jjmeter.save.saveservice.output_format=csv
    -Jjmeter.save.saveservice.response_data.on_error=true
    -Jjmeter.reportgenerator.overall_granularity=1000
)

# Execute
"${JMETER_CMD[@]}"
EXIT_CODE=$?

# ============================================================
# POST-TEST SUMMARY
# ============================================================
echo ""
echo "============================================================"
if [ ${EXIT_CODE} -eq 0 ]; then
    echo " TEST COMPLETED SUCCESSFULLY"
    echo ""
    echo " Deliverables:"
    echo "   HTML Report:  ${RESULTS_DIR}/workflow_report_${TIMESTAMP}/index.html"
    echo "   Raw JTL:      ${RESULTS_DIR}/workflow_${TIMESTAMP}.jtl"
    echo "   JMeter Log:   ${RESULTS_DIR}/workflow_jmeter_${TIMESTAMP}.log"
    echo ""
    echo " Quick Analysis:"
    echo "   - Open HTML report in browser for response time graphs"
    echo "   - Check 'Errors' tab for assertion failures"
    echo "   - Verify p95 response times against SLA thresholds:"
    echo "       Auth < 200ms | Client Write < 800ms"
    echo "       Loan Create < 1200ms | Disburse < 1500ms"
    echo "       Savings Deposit < 500ms"
else
    echo " TEST FAILED (exit code: ${EXIT_CODE})"
    echo ""
    echo " Troubleshooting:"
    echo "   1. Check log: ${RESULTS_DIR}/workflow_jmeter_${TIMESTAMP}.log"
    echo "   2. Verify workers are reachable: ${WORKERS}"
    echo "   3. Verify Fineract is running: curl -k ${PROTOCOL}://${HOST}:${PORT}/fineract-provider/api/v1/offices/1"
fi
echo "============================================================"

exit ${EXIT_CODE}
