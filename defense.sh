#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p local-results
run_sql() {
  docker compose exec -T trino trino --catalog lake --schema shooter --output-format ALIGNED "$@"
}
run_sql --execute "SHOW TABLES"
run_sql --execute "SELECT * FROM agg_metrics_daily WHERE dt=DATE '2026-10-29'"
run_sql < sql/02_smoke_checks.sql | tee local-results/smoke-checks.txt
run_sql < sql/03_explain_user_daily.sql | tee local-results/explain-user-daily.txt
