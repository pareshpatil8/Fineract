# HikariCP & Database Pool Optimization for 3,500 TPS / 5,000 Users

Calibrated for the `fineract-workflow-5000-users.jmx` benchmark targeting sustained 3,500 TPS across 5 distributed load generators.

---

## 1. HikariCP Connection Pool (application.properties)

```properties
# ============================================================
# POOL SIZING
# ============================================================
# Formula: (core_count × 2) + effective_spindle_count
# For 8-core SSD server under 3500 TPS: ceil(3500 / avg_queries_per_txn / avg_query_time_ms × 1000)
# With avg 3 queries/txn and 5ms/query: 3500×3×0.005 = 52.5 active connections minimum
# Add headroom for spikes and lock contention:
spring.datasource.hikari.maximum-pool-size=200
spring.datasource.hikari.minimum-idle=50

# ============================================================
# TIMEOUTS
# ============================================================
# connection-timeout: max wait for a connection from pool (fail-fast under pressure)
spring.datasource.hikari.connection-timeout=30000

# idle-timeout: retire idle connections after 5 minutes (keep pool lean during off-peak)
spring.datasource.hikari.idle-timeout=300000

# max-lifetime: recycle connections every 15 minutes (avoid stale connections, stay under PostgreSQL's timeout)
spring.datasource.hikari.max-lifetime=900000

# validation-timeout: health-check query must complete in 5s or connection is evicted
spring.datasource.hikari.validation-timeout=5000

# ============================================================
# LEAK DETECTION
# ============================================================
# Flag connections held > 60s as potential leaks (critical for finding rogue transactions)
spring.datasource.hikari.leak-detection-threshold=60000

# ============================================================
# CONNECTION VALIDATION
# ============================================================
spring.datasource.hikari.connection-test-query=SELECT 1

# ============================================================
# POOL MONITORING
# ============================================================
spring.datasource.hikari.pool-name=FineractHikariPool
spring.datasource.hikari.register-mbeans=true

# ============================================================
# PostgreSQL DRIVER OPTIMIZATIONS
# ============================================================
# Prepared statement threshold: cache after 5 executions
spring.datasource.hikari.data-source-properties.prepareThreshold=5

# Server-side prepared statement cache
spring.datasource.hikari.data-source-properties.preparedStatementCacheQueries=256
spring.datasource.hikari.data-source-properties.preparedStatementCacheSizeMiB=5

# Fetch size: reduce round-trips for list queries
spring.datasource.hikari.data-source-properties.defaultRowFetchSize=100

# Batch optimization: rewrite INSERT batches into multi-row VALUES
spring.datasource.hikari.data-source-properties.reWriteBatchedInserts=true

# Socket timeout: kill hung queries after 2 minutes
spring.datasource.hikari.data-source-properties.socketTimeout=120

# Application name for pg_stat_activity monitoring
spring.datasource.hikari.data-source-properties.ApplicationName=fineract-perf
```

---

## 2. PostgreSQL Server Tuning (postgresql.conf)

Assumes a dedicated 32GB RAM / 8-core server with NVMe SSD:

```ini
# ============================================================
# CONNECTIONS (must exceed HikariCP pool × app instances)
# ============================================================
max_connections = 300
superuser_reserved_connections = 5

# ============================================================
# MEMORY
# ============================================================
shared_buffers = 8GB                    # 25% of RAM
effective_cache_size = 24GB             # 75% of RAM (includes OS cache)
work_mem = 8MB                          # Per-sort operation (conservative: 300 connections × 8MB = 2.4GB worst case)
maintenance_work_mem = 1GB              # VACUUM, CREATE INDEX
huge_pages = try                        # Use huge pages if available

# ============================================================
# WAL & CHECKPOINTS
# ============================================================
wal_buffers = 64MB                      # 1/4 of shared_buffers cap, or 64MB
min_wal_size = 2GB
max_wal_size = 8GB
checkpoint_completion_target = 0.9      # Spread checkpoint I/O
wal_compression = on                    # Reduce WAL volume under heavy writes

# ============================================================
# WRITE-AHEAD LOG (for write-heavy loan/savings operations)
# ============================================================
synchronous_commit = on                 # Keep ON for financial data integrity
full_page_writes = on                   # Required for crash recovery
wal_level = replica                     # Allows streaming replication

# ============================================================
# QUERY PLANNER
# ============================================================
random_page_cost = 1.1                  # SSD: sequential and random are nearly equal
effective_io_concurrency = 200          # NVMe SSD supports high parallelism
default_statistics_target = 200         # Better query plans for complex queries

# ============================================================
# PARALLEL QUERY (for report/search endpoints)
# ============================================================
max_worker_processes = 8
max_parallel_workers_per_gather = 4
max_parallel_workers = 8
max_parallel_maintenance_workers = 4

# ============================================================
# LOCKING (reduce contention under 5000 concurrent users)
# ============================================================
deadlock_timeout = 5s                   # Detect deadlocks faster
max_locks_per_transaction = 128         # Loan workflows touch many rows
lock_timeout = 30000                    # Fail after 30s rather than wait indefinitely

# ============================================================
# LOGGING (for performance diagnostics)
# ============================================================
log_min_duration_statement = 500        # Log queries taking > 500ms
log_checkpoints = on
log_lock_waits = on
log_temp_files = 0                      # Log all temp file usage (indicates work_mem exhaustion)
```

---

## 3. Tomcat / Embedded Server (application.properties)

```properties
# Thread pool: must handle concurrent HTTP connections from all JMeter threads
server.tomcat.threads.max=600
server.tomcat.threads.min-spare=100

# Connection limits: accept queue prevents rejection under burst
server.tomcat.max-connections=10000
server.tomcat.accept-count=2000
server.tomcat.connection-timeout=20000

# Keep-alive: reduce TCP handshake overhead (JMeter uses keep-alive)
server.tomcat.keep-alive-timeout=30000
server.tomcat.max-keep-alive-requests=200

# Async support for long-running operations
spring.mvc.async.request-timeout=120000

# Compression: reduce payload size for JSON responses
server.compression.enabled=true
server.compression.min-response-size=2048
server.compression.mime-types=application/json,text/html,text/xml,text/plain
```

---

## 4. JVM Tuning for Fineract Server

```bash
java \
  -Xms8g -Xmx16g \
  -XX:+UseG1GC \
  -XX:MaxGCPauseMillis=200 \
  -XX:+ParallelRefProcEnabled \
  -XX:+DisableExplicitGC \
  -XX:G1HeapRegionSize=16m \
  -XX:InitiatingHeapOccupancyPercent=45 \
  -XX:MaxMetaspaceSize=512m \
  -XX:+AlwaysPreTouch \
  -Djava.net.preferIPv4Stack=true \
  -Dserver.tomcat.threads.max=600 \
  -jar fineract-provider-1.14.0.jar
```

---

## 5. Sizing Guidelines & Bottleneck Matrix

| Metric | Threshold | Action if Exceeded |
|--------|-----------|-------------------|
| HikariCP active connections | > 180 (90% of pool) | Increase `maximum-pool-size` or add read replicas |
| HikariCP pending threads | > 50 | Increase pool or reduce query time |
| Connection wait time | > 5s | Pool exhaustion — tune queries or scale horizontally |
| PostgreSQL `idle in transaction` | > 20 | Check for uncommitted transactions / connection leaks |
| PostgreSQL lock waits | > 10 concurrent | Investigate row-level contention on loan/savings tables |
| Tomcat busy threads | > 550 (92% of max) | Scale horizontally or add async processing |
| GC pause > 500ms | Frequent (>5/min) | Increase heap or tune G1 regions |
| p95 response time | > SLA threshold | Profile with `log_min_duration_statement`, add indexes |

---

## 6. Pre-Test Checklist

1. **Warm up the connection pool**: Send 100 requests before starting the full test
2. **VACUUM ANALYZE**: Run on all tables before the test to update statistics
   ```sql
   VACUUM ANALYZE m_client;
   VACUUM ANALYZE m_loan;
   VACUUM ANALYZE m_savings_account;
   VACUUM ANALYZE m_savings_account_transaction;
   VACUUM ANALYZE m_loan_transaction;
   ```
3. **Reset pg_stat_statements**: Clear query stats for clean measurement
   ```sql
   SELECT pg_stat_statements_reset();
   ```
4. **Monitor during test**:
   ```sql
   -- Active connections
   SELECT count(*) FROM pg_stat_activity WHERE state = 'active';
   
   -- Long-running queries
   SELECT pid, now() - pg_stat_activity.query_start AS duration, query
   FROM pg_stat_activity
   WHERE state != 'idle' AND now() - pg_stat_activity.query_start > interval '5 seconds';
   
   -- Lock contention
   SELECT blocked_locks.pid AS blocked_pid, blocking_locks.pid AS blocking_pid
   FROM pg_catalog.pg_locks blocked_locks
   JOIN pg_catalog.pg_locks blocking_locks ON blocking_locks.locktype = blocked_locks.locktype;
   ```
