#!/usr/bin/env sh
# Healthcheck script for Rust Axum backend

set -eu

if [ -z "${PORT:-}" ]; then
  exit 1
fi

# Check if the Axum server is accepting TCP connections on 127.0.0.1:$PORT
nc -z -w 3 127.0.0.1 "${PORT}"
