#!/bin/sh
# Run on the TOS NAS as root, after Pocket ID is installed, before the first
# successful start. Creates the encryption key in the application data
# directory. Does not print the key. Does not set APP_URL.
set -eu

VOL="${1:-/Volume1}"
BASE="${VOL}/DockerAppData/pocket-id"
DATA="${BASE}/data"
CACHE="${BASE}/cache"

install -d -o 65532 -g 65532 -m 750 "${DATA}"
install -d -o 65532 -g 65532 -m 750 "${CACHE}"

if [ -f "${DATA}/encryption_key" ]; then
  echo "encryption_key already exists; left unchanged: ${DATA}/encryption_key"
else
  key="$(openssl rand -base64 32)"
  # No trailing newline: Pocket ID treats the file bytes as the key.
  printf '%s' "${key}" > "${DATA}/encryption_key"
  chown 65532:65532 "${DATA}/encryption_key"
  chmod 600 "${DATA}/encryption_key"
  echo "created ${DATA}/encryption_key"
fi

echo "Next: set APP_URL in the installed docker-compose.yml to the public HTTPS address, then start Pocket ID."
