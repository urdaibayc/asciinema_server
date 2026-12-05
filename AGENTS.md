# AGENTS.md

Deployment repo for `asciinema-server` (`casts.urdaibayc.com`) using `compose.yml` + `caddy/Caddyfile` + `cloudflared` (no Prometheus/Grafana monitoring stack).

## Commands

- Validate: `./scripts/validate.sh`
- Start: `podman compose up -d` (or `docker compose up -d` on a Docker host)
- Logs: `podman compose logs -f asciinema`
- Stop (data persists): `podman compose down`

## Gotchas

- Never regenerate `SECRET_KEY_BASE` after first run; it invalidates sessions and encrypted DB values.
- Never publish Postgres port `5432`.
- When running rootless `podman-compose`, run `podman compose down` before `podman compose up -d` during upgrades so stale container names do not cause `exit 125`.
- Keep `.env` only on the server; never commit it.
