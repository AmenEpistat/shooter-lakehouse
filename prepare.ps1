param([ValidateSet("light","full")][string]$Mode = "light")
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Check-Exit { if ($LASTEXITCODE -ne 0) { throw "Docker command failed: $LASTEXITCODE" } }
$target = if ($Mode -eq "full") { "10" } else { "0.15" }
if (!(Test-Path .env)) {
  $minioPassword = [Guid]::NewGuid().ToString("N")
  $grafanaPassword = [Guid]::NewGuid().ToString("N")
  @("MINIO_USER=lakeadmin", "MINIO_PASSWORD=$minioPassword", "GRAFANA_PASSWORD=$grafanaPassword") | Set-Content -Encoding ascii .env
}
New-Item -ItemType Directory -Force snapshot-backup | Out-Null
$env:LAKEHOUSE_ALLOW_EMPTY = "1"
try {
  docker compose up -d --build --wait
  Check-Exit
} finally {
  Remove-Item Env:LAKEHOUSE_ALLOW_EMPTY -ErrorAction SilentlyContinue
}
docker compose run --rm --no-deps --build generator generate --target-gb $target --users 100000 --days 90 --start-date 2026-08-01 --seed 42 --resume
Check-Exit
docker compose run --rm --no-deps --build analytics --bootstrap
Check-Exit
