#!/bin/bash
# ============================================================
# Apache Fineract - Distributed JMeter Load Test Runner
# 5000 Concurrent Users (1000 per worker node)
# ============================================================
#
# PREREQUISITES:
# 1. JMeter 5.6+ installed on Master and all Worker nodes
# 2. Workers configured in jmeter.properties: remote_hosts=worker1:1099,worker2:1099,...
# 3. Test data CSV files distributed to all worker nodes at same relative path
# 4. results/ directory exists on master node
#
# USAGE:
#   ./run-distributed-test.sh [host] [port] [threads_per_worker]
#
# EXAMPLE:
#   ./run-distributed-test.sh fineract-server.example.com 8443 1000

# Configuration
JMETER_HOME="${JMETER_HOME:-/opt/apache-jmeter-5.6.3}"
TEST_PLAN="fineract-5000-users-load-test.jmx"
RESULTS_DIR="results"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Parameters (override via command line or environment)
HOST="${1:-${FINERACT_HOST:-localhost}}"
PORT="${2:-${FINERACT_PORT:-8443}}"
THREADS="${3:-${THREADS_PER_WORKER:-1000}}"
RAMP_UP="${RAMP_UP_PERIOD:-300}"
DURATION="${TEST_DURATION:-3600}"
TENANT="${TENANT_ID:-default}"
PROTOCOL="${FINERACT_PROTOCOL:-https}"

# Worker nodes (comma-separated)
WORKERS="${JMETER_WORKERS:-worker1:1099,worker2:1099,worker3:1099,worker4:1099,worker5:1099}"

echo "============================================================"
echo " Apache Fineract - Distributed Performance Test"
echo "============================================================"
echo " Target: ${PROTOCOL}://${HOST}:${PORT}"
echo " Tenant: ${TENANT}"
echo " Threads/Worker: ${THREADS} (x5 workers = $((THREADS * 5)) total)"
echo " Ramp-up: ${RAMP_UP}s | Duration: ${DURATION}s"
echo " Workers: ${WORKERS}"
echo " Results: ${RESULTS_DIR}/results_${TIMESTAMP}.jtl"
echo "============================================================"
echo ""

# Pre-flight checks
if [ ! -f "${TEST_PLAN}" ]; then
    echo "ERROR: Test plan not found: ${TEST_PLAN}"
    exit 1
fi

if [ ! -d "${RESULTS_DIR}" ]; then
    mkdir -p "${RESULTS_DIR}"
fi

# JMeter JVM args for master node (minimal since it only aggregates)
export JVM_ARGS="-Xms512m -Xmx2g -XX:+UseG1GC -XX:MaxGCPauseMillis=100"

echo "[$(date)] Starting distributed test..."
echo ""

# Execute distributed test
"${JMETER_HOME}/bin/jmeter" -n -t "${TEST_PLAN}" \
    -R "${WORKERS}" \
    -Jhost="${HOST}" \
    -Jport="${PORT}" \
    -JtenantId="${TENANT}" \
    -Jprotocol="${PROTOCOL}" \
    -JthreadCount="${THREADS}" \
    -JrampUpPeriod="${RAMP_UP}" \
    -JtestDuration="${DURATION}" \
    -l "${RESULTS_DIR}/results_${TIMESTAMP}.jtl" \
    -j "${RESULTS_DIR}/jmeter_master_${TIMESTAMP}.log" \
    -e -o "${RESULTS_DIR}/html_report_${TIMESTAMP}" \
    -Jjmeter.save.saveservice.output_format=csv \
    -Jjmeter.save.saveservice.response_data.on_error=true

EXIT_CODE=$?

echo ""
echo "============================================================"
if [ ${EXIT_CODE} -eq 0 ]; then
    echo " Test completed successfully!"
    echo " HTML Report: ${RESULTS_DIR}/html_report_${TIMESTAMP}/index.html"
    echo " Raw Results: ${RESULTS_DIR}/results_${TIMESTAMP}.jtl"
else
    echo " Test failed with exit code: ${EXIT_CODE}"
    echo " Check log: ${RESULTS_DIR}/jmeter_master_${TIMESTAMP}.log"
fi
echo "============================================================"

exit ${EXIT_CODE}
