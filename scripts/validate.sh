#!/usr/bin/env bash
set -euo pipefail

compose_cmd() {
  if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
    docker compose "$@"
  elif command -v podman >/dev/null 2>&1; then
    podman compose "$@"
  else
    echo "Neither docker compose nor podman compose is installed." >&2
    exit 1
  fi
}

echo "Validating compose.yml..."
compose_cmd -f compose.yml config --quiet

echo "Checking security & service invariants..."
if grep -qE '^\s*-\s*["\x27]?([0-9.]+:)?5432:' compose.yml; then
  echo "ERROR: postgres port 5432 must never be published" >&2
  exit 1
fi

grep -q 'Access-Control-Allow-Origin "https://me.urdaibayc.com"' caddy/Caddyfile
grep -q 'cloudflared:' compose.yml
grep -q 'asciinema:' compose.yml
grep -q 'postgres:' compose.yml
grep -q 'caddy:' compose.yml

if [ -f .env ] && git ls-files --error-unmatch .env >/dev/null 2>&1; then
  echo "ERROR: .env must not be tracked in git" >&2
  exit 1
fi

echo "All asciinema_server checks passed."
