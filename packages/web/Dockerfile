# syntax=docker/dockerfile:1

# --- build stage: compile the app-monorepo web target ---
FROM docker.io/library/node:22.14.0-alpine AS builder

RUN apk add --update --no-cache python3 make g++ git bash

WORKDIR /workspace

COPY . .

RUN node .yarn/releases/yarn-3.2.1.cjs install

RUN node .yarn/releases/yarn-3.2.1.cjs build:web

# Bake the default sync server into the built index.html. The RH hardened
# nginx image (rhel9/nginx-124, S2I-based) used by the final stage has no
# /docker-entrypoint.d/ runtime-hook mechanism like docker.io nginx:alpine,
# so unlike before this can no longer be rewritten on every container start
# -- it is now fixed at build time (users can still override it from the
# Standard Notes web UI itself).
ARG DEFAULT_SYNC_SERVER=https://sync.notes.apps.ocp-centralis.nekohouse.ca
RUN sed -i "s#window.defaultSyncServer = \"[^\"]*\"#window.defaultSyncServer = \"${DEFAULT_SYNC_SERVER}\"#" packages/web/dist/index.html

# --- final stage: serve the built dist/ with Red Hat's hardened nginx ---
# (UBI9 rhel9/nginx-124 S2I image: uid 1001, listens on 8080/8443, no port 80)
FROM quay.nekohouse.ca:8443/init/sn-nginx-rh:1.24

# The image's own /etc/nginx/nginx.conf already defines the default server
# (listen 8080, root /opt/app-root/src) and includes
# /opt/app-root/etc/nginx.default.d/*.conf inside that server block, so we
# only need to drop the app's SPA location rules in there -- not a whole
# server{} block -- and place the built assets under the existing content
# root. Default file perms from the builder stage (644/755) already grant
# "other" read/execute, so uid 1001 can serve them without extra chmod.
COPY --from=builder --chown=1001:0 /workspace/packages/web/dist /opt/app-root/src
COPY --chown=1001:0 packages/web/docker/nginx.default.d.conf /opt/app-root/etc/nginx.default.d/spa.conf

# The base image's default CMD just prints S2I usage; run the S2I run
# script directly (container-entrypoint just execs "$@").
CMD ["/usr/libexec/s2i/run"]
