#!/usr/bin/env sh

set -eux

run_suexec() {
  if [ $# -lt 3 ]; then
    echo "requires at least three arguments to run_suexec() UID and GID and commands" >&2
    return 1
  fi

  arg_uid=$1
  arg_gid=$2
  shift 2

  if [ "${arg_uid}" -ne 0 ]; then
    su-exec "${arg_uid}:${arg_gid}" "$@"
  else
    "$@"
  fi
  return 0
}

# Read Docker secrets into environment variables
export DATABASE_PASSWORD="$(cat ${DATABASE_PASSWORD_FILE})"
export MY_ADMIN_PASSWORD="$(cat ${MY_ADMIN_PASSWORD_SECRET_FILE})"

# Construct DATABASE_URL for SQLx and Axum
export DATABASE_URL="postgres://${DATABASE_USER}:${DATABASE_PASSWORD}@${DATABASE_HOST}:${DATABASE_PORT}/${DATABASE_DB}"
export REDIS_URL="redis://${REDIS_HOST:-redis}:${REDIS_EXPOSE_PORT}"

WORK_DIRECTORY=/app
RUST_DIR=${WORK_DIRECTORY}/backend

mkdir -p "${RUST_DIR}"

USER_ID=${PUID:-$(stat -c '%u' "$RUST_DIR" 2>/dev/null || echo 1000)}
GROUP_ID=${PGID:-$(stat -c '%g' "$RUST_DIR" 2>/dev/null || echo 1000)}

USER_NAME=appuser
USER_GROUP=appgroup

if [ "${USER_ID}" -ne 0 ]; then
  if ! getent group "${GROUP_ID}"; then
    groupadd -g "${GROUP_ID}" "${USER_GROUP}"
  else
    USER_GROUP=$(getent group "${GROUP_ID}" | grep -oP "^.*?(?=:)")
  fi

  if ! getent passwd "${USER_ID}"; then
    useradd -u "${USER_ID}" -g "${GROUP_ID}" -m -s /bin/sh "${USER_NAME}"
  else
    USER_NAME=$(getent passwd "${USER_ID}" | cut -d: -f1)
  fi

  chown -R "${USER_ID}:${GROUP_ID}" /app
  chown -R "${USER_ID}:${GROUP_ID}" /usr/local/cargo
fi

chown -R "${USER_ID}:${GROUP_ID}" /shared_storage

cd "${RUST_DIR}"

# Initialize a new Rust Axum project if Cargo.toml does not exist in /app/backend
if [ ! -f "Cargo.toml" ]; then
  printf "Creating new Rust Axum project...\n"
  run_suexec "${USER_ID}" "${GROUP_ID}" cargo init --name suttawit-backend .

  if [ -d "/app/saves" ] && [ -n "$(ls -A /app/saves 2>/dev/null)" ]; then
    printf "Restoring project from /app/saves\n"
    run_suexec "${USER_ID}" "${GROUP_ID}" cp -r /app/saves/* ./ || true
  fi

  if [ -f "/app/Cargo.toml" ]; then
    run_suexec "${USER_ID}" "${GROUP_ID}" cp /app/Cargo.toml "${RUST_DIR}/Cargo.toml"
  fi
  if [ -f "/app/Cargo.lock" ]; then
    run_suexec "${USER_ID}" "${GROUP_ID}" cp /app/Cargo.lock "${RUST_DIR}/Cargo.lock"
  fi
fi

# Run SQLx migrations if the migrations directory exists
if [ -d "${RUST_DIR}/migrations" ]; then
  printf "Running SQLx database migrations...\n"
  run_suexec "${USER_ID}" "${GROUP_ID}" sqlx migrate run
fi

# Execute custom command if passed (e.g., `make go-backend`), otherwise start server
if [ $# -ne 0 ]; then
  if [ "${USER_ID}" -ne 0 ]; then
    exec su-exec "${USER_ID}:${GROUP_ID}" "$@"
  else
    exec "$@"
  fi
else
  if [ "${MY_PRODUCTION_MODE:-FALSE}" = "FALSE" ]; then
    printf "Starting Rust Axum in DEVELOPMENT mode (cargo-watch)...\n"
    if [ "${USER_ID}" -ne 0 ]; then
      exec su-exec "${USER_ID}:${GROUP_ID}" cargo watch -x run
    else
      exec cargo watch -x run
    fi
  else
    printf "Building and starting Rust Axum in PRODUCTION mode...\n"
    run_suexec "${USER_ID}" "${GROUP_ID}" cargo build --release
    if [ "${USER_ID}" -ne 0 ]; then
      exec su-exec "${USER_ID}:${GROUP_ID}" ./target/release/suttawit-backend
    else
      exec ./target/release/suttawit-backend
    fi
  fi
fi
