-- Read-only experiments for demonstrating Iceberg and Trino.
SELECT count(*) AS data_files, sum(record_count) AS total_rows,
       round(sum(file_size_in_bytes)/1e9,3) AS size_gb,
       round(avg(file_size_in_bytes)/1e6,2) AS avg_file_mb
FROM "fact_events$files" WHERE content=0;

SELECT committed_at,snapshot_id,operation
FROM "fact_events$snapshots"
ORDER BY committed_at DESC LIMIT 10;

SELECT * FROM "fact_events$manifests" LIMIT 5;
SELECT * FROM "fact_events$partitions" LIMIT 5;

EXPLAIN ANALYZE SELECT sum(length(event_name)) FROM fact_events
WHERE event_ts >= TIMESTAMP '2026-10-29 00:00:00'
AND event_ts < TIMESTAMP '2026-10-30 00:00:00';

-- Full scan versus one-day partition — queries have the same aggregate.
EXPLAIN ANALYZE SELECT sum(length(event_name)) FROM fact_events;

SELECT count(*) AS rows, count(DISTINCT "$path") AS files,
       to_hex(checksum(event_id)) AS checksum
FROM fact_events
WHERE event_ts >= TIMESTAMP '2026-10-29 00:00:00'
AND event_ts < TIMESTAMP '2026-10-30 00:00:00';
