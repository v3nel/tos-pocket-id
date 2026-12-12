#!/bin/sh
# Optional. TOS does not run this script. The pocket-id-key service creates
# data/encryption_key on first start when the file is missing, and it does
# not replace a key that is already there.
#
# Run this on the NAS only to pre-create a key you chose, or to repair
# ownership if the data directory is not writable by UID 65532. It needs
# root for chown. It does not print the key and does not set APP_URL.
set -eu

VOL="${1:-/Volume1}"
BASE="${VOL}/DockerAppData/pocket-id"
DATA="${BASE}/data"
CACHE="${BASE}/cache"

install -d -o 65532 -g 65532 -m 750 "${DATA}"
install -d -o 65532 -g 65532 -m 750 "${CACHE}"

if [ -s "${DATA}/encryption_key" ]; then
  echo "encryption_key already exists; left unchanged: ${DATA}/encryption_key"
else
  key="$(openssl rand -base64 32 | tr -d '\n')"
  printf '%s' "${key}" > "${DATA}/encryption_key"
  chown 65532:65532 "${DATA}/encryption_key"
  chmod 600 "${DATA}/encryption_key"
  echo "created ${DATA}/encryption_key"
fi

echo "The package does not need this file to exist before the first start."
echo "Set APP_URL in the installed docker-compose.yml before creating a passkey."
