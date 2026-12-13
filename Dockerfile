# syntax=docker/dockerfile:1.7
# Built by CI (.github/workflows/ci.yml) and pushed as ghcr.io/<owner>/stationharbor:sha-<commit>;
# scripts/deploy.sh pulls it. Dependencies are installed before the source is copied so the
# dependency layers survive source-only changes.
FROM oven/bun:1.4 AS base
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1

FROM base AS dependencies
COPY package.json bun.lock ./
RUN --mount=type=cache,target=/root/.bun/install/cache,sharing=locked \
    bun install --frozen-lockfile

FROM dependencies AS build
COPY . .
# .next/cache is build-time only (compiler cache); keep it out of the image.
RUN bun run build && rm -rf .next/cache

FROM base AS production-dependencies
COPY package.json bun.lock ./
RUN --mount=type=cache,target=/root/.bun/install/cache,sharing=locked \
    bun install --frozen-lockfile --production

FROM base AS runtime
ENV NODE_ENV=production
ENV PORT=3000
WORKDIR /app
COPY --from=production-dependencies /app/node_modules ./node_modules
COPY package.json bun.lock next.config.ts ./
COPY --from=build /app/.next ./.next
COPY --from=build /app/public ./public
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD bun -e "fetch('http://127.0.0.1:3000/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
CMD ["bun", "run", "start", "--", "--port", "3000"]
