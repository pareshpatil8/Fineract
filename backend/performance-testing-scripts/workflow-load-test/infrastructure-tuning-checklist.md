# Apache Fineract - Infrastructure Tuning for 5000 Concurrent Users

## 1. TOMCAT / EMBEDDED SERVER CONFIGURATION

### application.properties (Fineract Server)
```properties
# Connector Thread Pool - Must exceed expected concurrent connections
server.tomcat.threads.max=600
server.tomcat.threads.min-spare=100
server.tomcat.max-connections=10000
server.tomcat.accept-count=2000
server.tomcat.connection-timeout=20000

# Keep-alive settings
server.tomcat.keep-alive-timeout=30000
server.tomcat.max-keep-alive-requests=200

# Async support for long-running report queries
spring.mvc.async.request-timeout=120000
```

### If using standalone Tomcat (server.xml):
```xml
<Connector port="8443" protocol="org.apache.coyote.http11.Http11NioProtocol"
           maxThreads="600"
           minSpareThreads="100"
           maxConnections="10000"
           acceptCount="2000"
           connectionTimeout="20000"
           keepAliveTimeout="30000"
           maxKeepAliveRequests="200"
           compression="on"
           compressionMinSize="2048"
           compressibleMimeType="application/json,text/html,text/xml,text/plain"
           SSLEnabled="true"
           scheme="https"
           secure="true">
    <SSLHostConfig>
        <Certificate certificateKeystoreFile="conf/keystore.jks"
                     type="RSA" />
    </SSLHostConfig>
</Connector>
```

---

## 2. HIKARICP DATABASE CONNECTION POOL

### application.properties
```properties
# Pool sizing: (core_count * 2) + effective_spindle_count
# For 8-core with SSD: recommended 20-30, but for 5000 users we need more
spring.datasource.hikari.maximum-pool-size=200
spring.datasource.hikari.minimum-idle=50
spring.datasource.hikari.idle-timeout=300000
spring.datasource.hikari.max-lifetime=900000
spring.datasource.hikari.connection-timeout=30000
spring.datasource.hikari.validation-timeout=5000
spring.datasource.hikari.leak-detection-threshold=60000

# Connection validation (PostgreSQL)
spring.datasource.hikari.connection-test-query=SELECT 1

# Pool name for monitoring
spring.datasource.hikari.pool-name=FineractHikariPool

# PostgreSQL-specific datasource properties
spring.datasource.hikari.data-source-properties.prepareThreshold=5
spring.datasource.hikari.data-source-properties.preparedStatementCacheQueries=256
spring.datasource.hikari.data-source-properties.preparedStatementCacheSizeMiB=5
spring.datasource.hikari.data-source-properties.defaultRowFetchSize=100
spring.datasource.hikari.data-source-properties.reWriteBatchedInserts=true
spring.datasource.hikari.data-source-properties.ApplicationName=fineract-perf-test
```

---

## 3. PostgreSQL DATABASE TUNING

### postgresql.conf
```ini
# ============================================================
# MEMORY
# ============================================================
# shared_buffers: 25% of total RAM (for 32GB server)
shared_buffers = 8GB

# effective_cache_size: 75% of total RAM (OS cache estimate)
effective_cache_size = 24GB

# work_mem: per-operation sort/hash memory (caution: multiplied by connections × operations)
# For 5000 users: keep conservative to avoid OOM
work_mem = 8MB

# maintenance_work_mem: VACUUM, CREATE INDEX, ALTER TABLE
maintenance_work_mem = 1GB

# ============================================================
# CONNECTIONS
# ============================================================
max_connections = 500
superuser_reserved_connections = 5

# ============================================================
# WAL (Write-Ahead Log)
# ============================================================
wal_level = replica
wal_buffers = 64MB
checkpoint_completion_target = 0.9
checkpoint_timeout = 15min
max_wal_size = 4GB
min_wal_size = 1GB

# Synchronous commit: 'off' for performance testing (risk: last few ms of txns on crash)
synchronous_commit = off

# ============================================================
# QUERY PLANNER
# ============================================================
random_page_cost = 1.1
effective_io_concurrency = 200
default_statistics_target = 200

# ============================================================
# PARALLEL QUERIES
# ============================================================
max_worker_processes = 16
max_parallel_workers_per_gather = 4
max_parallel_workers = 16
max_parallel_maintenance_workers = 4

# ============================================================
# CONCURRENCY & LOCKING
# ============================================================
deadlock_timeout = 1s
max_locks_per_transaction = 256

# ============================================================
# LOGGING (Performance Analysis)
# ============================================================
logging_collector = on
log_directory = 'log'
log_filename = 'postgresql-%Y-%m-%d.log'
log_min_duration_statement = 2000
log_checkpoints = on
log_connections = off
log_disconnections = off
log_lock_waits = on
log_temp_files = 0

# ============================================================
# AUTOVACUUM (Critical for high-write workloads)
# ============================================================
autovacuum = on
autovacuum_max_workers = 6
autovacuum_naptime = 30s
autovacuum_vacuum_threshold = 50
autovacuum_vacuum_scale_factor = 0.05
autovacuum_analyze_threshold = 50
autovacuum_analyze_scale_factor = 0.02
autovacuum_vacuum_cost_delay = 2ms
autovacuum_vacuum_cost_limit = 1000

# ============================================================
# CONNECTION POOLING (pg_bouncer recommended in front)
# ============================================================
# If using PgBouncer:
#   pool_mode = transaction
#   max_client_conn = 6000
#   default_pool_size = 100
#   reserve_pool_size = 20
#   reserve_pool_timeout = 3
```

### pg_hba.conf (Allow connections from app servers)
```
# TYPE  DATABASE        USER            ADDRESS                 METHOD
host    fineract_tenants fineract_user   10.0.0.0/8             scram-sha-256
host    fineract_tenants fineract_user   172.16.0.0/12          scram-sha-256
```

---

## 4. JVM TUNING (Fineract Application Server)

### JAVA_OPTS / JVM_ARGS
```bash
# Memory allocation
-Xms4g
-Xmx8g

# Garbage Collection (G1GC recommended for large heaps)
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
-XX:G1HeapRegionSize=16m
-XX:+ParallelRefProcEnabled
-XX:InitiatingHeapOccupancyPercent=45

# GC Logging (Java 11+)
-Xlog:gc*:file=/var/log/fineract/gc.log:time,level,tags:filecount=5,filesize=50m

# Metaspace
-XX:MetaspaceSize=256m
-XX:MaxMetaspaceSize=512m

# Thread stack
-Xss512k

# String deduplication (reduces memory for client names)
-XX:+UseStringDeduplication

# Disable biased locking (deprecated in Java 15+)
-XX:-UseBiasedLocking
```

---

## 5. JMeter WORKER NODE TUNING

### jmeter.properties (on each worker)
```properties
# Server mode
server.rmi.ssl.disable=true
server.rmi.localport=4000
server.rmi.port=1099

# Disable unnecessary components
jmeter.save.saveservice.output_format=csv
jmeter.save.saveservice.assertion_results=none
```

### Worker JVM settings (setenv.sh or jmeter.bat)
```bash
# Each worker handles 1000 threads
JVM_ARGS="-Xms2g -Xmx4g -XX:+UseG1GC -XX:MaxGCPauseMillis=100 -XX:G1HeapRegionSize=8m -Xss256k -XX:+DisableExplicitGC"
```

### Worker node system requirements:
| Parameter       | Minimum      | Recommended  |
|----------------|-------------|--------------|
| CPU Cores      | 4           | 8            |
| RAM            | 8 GB        | 16 GB        |
| Network        | 1 Gbps      | 10 Gbps      |
| Open Files     | 65535       | 65535        |

---

## 6. OPERATING SYSTEM TUNING (Linux - All Nodes)

### /etc/security/limits.conf
```
*    soft    nofile    65535
*    hard    nofile    65535
*    soft    nproc     65535
*    hard    nproc     65535
```

### /etc/sysctl.conf
```
# TCP tuning for high concurrency
net.core.somaxconn=65535
net.core.netdev_max_backlog=65535
net.ipv4.tcp_max_syn_backlog=65535
net.ipv4.tcp_tw_reuse=1
net.ipv4.tcp_fin_timeout=15
net.ipv4.ip_local_port_range=1024 65535
net.ipv4.tcp_keepalive_time=300
net.ipv4.tcp_keepalive_intvl=30
net.ipv4.tcp_keepalive_probes=5

# Memory
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.tcp_rmem=4096 87380 16777216
net.ipv4.tcp_wmem=4096 87380 16777216
vm.swappiness=10

# File descriptors
fs.file-max=2097152
```

Apply with: `sysctl -p`

---

## 7. NETWORK / LOAD BALANCER CONFIGURATION

If using a reverse proxy (Nginx/HAProxy) in front of Fineract:

### Nginx
```nginx
upstream fineract_backend {
    least_conn;
    server fineract1:8443 max_conns=2000;
    server fineract2:8443 max_conns=2000;
    server fineract3:8443 max_conns=2000;
    keepalive 256;
}

server {
    listen 443 ssl;
    
    # Timeouts
    proxy_connect_timeout 10s;
    proxy_send_timeout 120s;
    proxy_read_timeout 120s;
    
    # Buffers
    proxy_buffer_size 16k;
    proxy_buffers 8 32k;
    
    # Connection reuse
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    
    # Worker connections
    worker_connections 10240;
}
```

---

## 8. FINERACT-SPECIFIC CONFIGURATION

### application.properties (Performance-critical settings)
```properties
# Batch processing
fineract.mode.batch-worker-enabled=true
fineract.mode.batch-manager-enabled=true

# Caching (Enable if using Ehcache/Redis)
spring.cache.type=caffeine
spring.cache.caffeine.spec=maximumSize=10000,expireAfterWrite=300s

# Async execution
fineract.task-executor.default-thread-pool-size=50
fineract.task-executor.max-thread-pool-size=200
fineract.task-executor.queue-capacity=1000

# Disable audit trail for performance testing (NEVER in production)
# fineract.audit.enabled=false
```

---

## 9. PRE-TEST CHECKLIST

| # | Check | Command/Action |
|---|-------|----------------|
| 1 | Verify DB max_connections | `SHOW max_connections;` (psql) |
| 2 | Verify HikariCP pool size | Check Spring Boot Actuator `/actuator/health` |
| 3 | Verify Tomcat thread count | `curl https://host:8443/actuator/metrics/tomcat.threads.config.max` |
| 4 | Verify OS file limits | `ulimit -n` on all nodes |
| 5 | Verify network connectivity | `ping` and `telnet` between master/workers |
| 6 | Warm up JVM | Run 100-user test for 5 minutes first |
| 7 | VACUUM ANALYZE tables | `VACUUM ANALYZE m_client; VACUUM ANALYZE m_loan;` |
| 8 | Verify CSV data on workers | `ls testdata/` on each worker |
| 9 | Monitor disk I/O | `iostat -x 1` during test |
| 10 | Baseline metrics | Record pre-test CPU/Memory/Disk/Network |
| 11 | Check PG connection count | `SELECT count(*) FROM pg_stat_activity;` |
| 12 | Reset PG stats | `SELECT pg_stat_reset();` (before test) |

---

## 10. MONITORING DURING TEST

### Key metrics to watch:
- **Application**: Response time (p50/p90/p99), throughput (req/s), error rate
- **JVM**: Heap usage, GC frequency/duration, thread count
- **Database**: Active connections, slow queries, lock waits, buffer pool hit ratio
- **OS**: CPU usage, Memory usage, Disk I/O wait, Network throughput
- **JMeter**: Active threads, samples/sec, error %, bytes throughput

### Recommended tools:
- Grafana + InfluxDB (JMeter Backend Listener)
- Prometheus + JMX Exporter (JVM metrics)
- PostgreSQL: `pg_stat_activity`, `pg_stat_user_tables`, `pg_locks`
- `htop`, `iostat`, `vmstat`, `netstat`

---

## 11. EXPECTED CAPACITY PLANNING

| Component | Value | Rationale |
|-----------|-------|-----------|
| Fineract Instances | 3 (clustered) | ~1700 users per instance |
| DB Connections/Instance | 200 | HikariCP pool per instance |
| Total DB Connections | 600 | 3 instances × 200 |
| PG max_connections | 700 | 600 + admin/autovacuum headroom |
| Tomcat Threads/Instance | 600 | Handles burst beyond pool |
| JVM Heap/Instance | 8 GB | Large object graphs in Fineract |
| Database RAM | 32 GB+ | shared_buffers = 25% of RAM |
| Database Storage | SSD/NVMe | Required for IOPS |
| PgBouncer (recommended) | max_client_conn=6000 | Connection pooling layer |

---

## 12. POST-TEST ANALYSIS

```bash
# Generate HTML report from .jtl file
jmeter -g results/results_TIMESTAMP.jtl -o results/html_report/

# Key metrics to extract:
# - Average Response Time per endpoint
# - 90th/95th/99th percentile response times
# - Error rate (target: < 1%)
# - Throughput (requests/sec)
# - Network bytes/sec
```

### Performance SLAs for Banking Applications:
| Metric | Target | Critical |
|--------|--------|----------|
| Avg Response (Light Read) | < 500ms | > 2000ms |
| Avg Response (Heavy Read) | < 2000ms | > 5000ms |
| Avg Response (Write) | < 1000ms | > 3000ms |
| Error Rate | < 0.5% | > 2% |
| Throughput | > 500 req/s | < 200 req/s |
| p99 Response | < 5000ms | > 10000ms |
