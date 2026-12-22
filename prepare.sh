#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-light}" in
  light) target=0.15 ;;
  full) target=10 ;;
  *) echo "Use: bash prepare.sh [light|full]" >&2; exit 2 ;;
esac
if [[ ! -f .env ]]; then
  (umask 077; printf 'MINIO_USER=lakeadmin\nMINIO_PASSWORD=%s\nGRAFANA_PASSWORD=%s\n' "$(openssl rand -hex 24)" "$(openssl rand -hex 24)" > .env)
fi
mkdir -p snapshot-backup
LAKEHOUSE_ALLOW_EMPTY=1 docker compose up -d --build --wait
docker compose run --rm --no-deps --build generator generate --target-gb "$target" --users 100000 --days 90 --start-date 2026-08-01 --seed 42 --resume
docker compose run --rm --no-deps --build analytics --bootstrap
