# syntax=docker/dockerfile:1

# --- build stage: compile the app-monorepo web target ---
FROM docker.io/library/node:22.14.0-alpine AS builder

RUN apk add --update --no-cache python3 make g++ git bash

WORKDIR /workspace

COPY . .

RUN node .yarn/releases/yarn-3.2.1.cjs install

RUN node .yarn/releases/yarn-3.2.1.cjs build:web

# --- final stage: serve the built dist/ with nginx ---
FROM docker.io/library/nginx:alpine

# Overridable at build time (--build-arg DEFAULT_SYNC_SERVER=...) and at
# container runtime (env var on the Deployment) without rebuilding the image;
# packages/web/src/index.html sets window.defaultSyncServer from this value,
# rewritten into dist/index.html by docker-entrypoint.d/40-default-sync-server.sh
# on every container start.
ARG DEFAULT_SYNC_SERVER=https://sync.notes.apps.ocp-centralis.nekohouse.ca
ENV DEFAULT_SYNC_SERVER=${DEFAULT_SYNC_SERVER}

COPY --from=builder /workspace/packages/web/dist /usr/share/nginx/html
COPY packages/web/docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY packages/web/docker/40-default-sync-server.sh /docker-entrypoint.d/40-default-sync-server.sh
RUN chmod +x /docker-entrypoint.d/40-default-sync-server.sh
