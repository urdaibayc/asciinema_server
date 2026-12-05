# asciinema_server

Lean rootless Podman/Docker Compose stack for self-hosting the official [asciinema-server](https://github.com/asciinema/asciinema-server) at `https://casts.urdaibayc.com` and feeding `.cast` recordings to `https://me.urdaibayc.com`.

## Stack

- **postgres** (`postgres:14`) — internal network only (never published)
- **asciinema** (`ghcr.io/asciinema/asciinema-server:20260626`) — internal port `4000`
- **caddy** (`caddy:2-alpine`) — internal reverse proxy on `127.0.0.1:8080`, adding `Access-Control-Allow-Origin: https://me.urdaibayc.com` on `/a/*.cast` and `/healthz`
- **cloudflared** (`cloudflare/cloudflared:latest`) — Cloudflare Tunnel outbound connector for `casts.urdaibayc.com` (zero public HTTP/HTTPS ports needed on the VPS)

## VPS setup

1. Install Podman (`podman` + `podman-compose`) or Docker Engine with Compose v2.
2. Create the data directory owned by the deploy user:
   ```sh
   sudo mkdir -p /srv/asciinema/asciinema /srv/asciinema/postgres
   sudo chown -R "$USER:$USER" /srv/asciinema
   ```
3. Create `.env` from `.env.example` in the deploy directory (default `/opt/asciinema_server`):
   - Generate `SECRET_KEY_BASE`: `tr -dc A-Za-z0-9 </dev/urandom | head -c 64 ; echo`
   - Paste your Cloudflare Zero Trust Tunnel token into `CLOUDFLARE_TUNNEL_TOKEN`
   - In Cloudflare Zero Trust → Tunnels → Public Hostname, route `casts.urdaibayc.com` → `http://caddy:8080`
4. Start the stack:
   ```sh
   podman compose up -d
   curl -fsS http://127.0.0.1:8080/healthz
   ```

## Authentication & publishing casts

- Sign-in links are printed to the `asciinema` container logs (no SMTP required):
  ```sh
  podman compose logs asciinema | grep http
  ```
- Link your CLI (`asciinema auth`) to `https://casts.urdaibayc.com`, upload a recording (`asciinema upload file.cast`), and copy its `.cast` URL (`https://casts.urdaibayc.com/a/<id>.cast`) into `landing/public/casts/index.json`.

## CI / Deploy (Home Server via Tailscale)

- **Pull requests:** validates `compose.yml`, `caddy/Caddyfile`, and security invariants.
- **Push to `main`:** re-runs validation, joins your Tailnet via `tailscale/github-action` (`tag:ci`), and deploys over SSH with zero open public ports when `TS_OAUTH_CLIENT_ID`, `TS_OAUTH_SECRET`, `VPS_HOST`, `VPS_USER`, and `VPS_SSH_KEY` secrets are configured in the `production` GitHub environment.
