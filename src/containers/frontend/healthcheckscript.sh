#!/usr/bin/env sh

set -eu

# health check script for checking the nextjs
# server is actually running

FRONTEND_PORT=${MY_FRONTEND_EXPOSE_PORT}

if netstat -tulnp | grep -E -q ":${FRONTEND_PORT}[[:space:]]+"; then
  exit 0
else
  exit 1
fi

