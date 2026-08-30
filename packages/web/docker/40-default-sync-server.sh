#!/bin/sh
# Rewrites the baked-in default sync server on every container start, so
# DEFAULT_SYNC_SERVER can be overridden at runtime (e.g. via a Deployment env
# var) without rebuilding the image. Runs via the nginx:alpine image's
# built-in /docker-entrypoint.d/ hook mechanism.
set -eu

INDEX_HTML=/usr/share/nginx/html/index.html

if [ -f "$INDEX_HTML" ] && [ -n "${DEFAULT_SYNC_SERVER:-}" ]; then
  sed -i "s#window.defaultSyncServer = \"[^\"]*\"#window.defaultSyncServer = \"${DEFAULT_SYNC_SERVER}\"#" "$INDEX_HTML"
fi
