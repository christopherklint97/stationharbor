# StationHarbor

Dark-first, iPhone-first live radio PWA for Sweden, Denmark, United Kingdom, and United States. Country coverage can expand without changing product identity.

## Status

Active development. The directory, canonical stream grouping, playback with bounded fallback, favorites, sleep timer, station profiles, PWA shell, and Docker deployment are working.

## Stack

Next.js, React, TypeScript, Tailwind CSS, Bun, Vitest, Playwright, Dexie, Zustand, and Radio Browser directory data.

## Local development

```bash
bun install
bun run dev
bun run test
bun run lint
bun run typecheck
bun run build
```

## CI and deploy

GitHub Actions runs lint, typecheck, unit tests and a production build smoke test on every pull request. On `main` it also builds an arm64 image and publishes `ghcr.io/<owner>/stationharbor:sha-<commit>` once those checks pass. Nothing is built on the server.

On the server, from the main checkout (one-time: `docker login ghcr.io`):

```bash
./scripts/deploy.sh --wait            # pull main, wait for its image, deploy, wait for /api/health
./scripts/deploy.sh --rollback        # put the previous image back (or pass a rollback-deploy-* tag)
```

The deploy script tags the running image `stationharbor:rollback-deploy-<time>` before switching and keeps the five newest. The server stores no data, so there is no database snapshot step.

The container publishes port 3004 on `127.0.0.1` only. Expose it to other devices through a reverse proxy on the host (for example `tailscale serve`), not by publishing it on all interfaces.

## Radio data and playback limits

Station metadata comes from Radio Browser, a community-run service. Directory availability, stream availability, current programmes, and sports rights are not guaranteed. Compatible duplicate sources are grouped and ranked automatically. This self-hosted deployment has a narrowly validated relay for HTTP-only directory streams; direct HTTPS remains preferred.

When a station has an HTTPS homepage, the details sheet can fetch a bounded, cached page description through the station-profile endpoint. The endpoint resolves the station UUID through Radio Browser, rejects private/reserved network targets, validates redirects, and caps response size. Programme and live-event claims still require the broadcaster's schedule.

iPhone background audio and AirPlay routing are controlled by iOS/WebKit. Physical-device validation is required before release.

## License

MIT. See [LICENSE](LICENSE).
