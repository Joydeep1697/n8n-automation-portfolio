#!/usr/bin/env bash
# Fills POSTGRES_PASSWORD and N8N_ENCRYPTION_KEY in .env with random values.
# Run once. Running it again on a live install would lock you out of saved credentials,
# so it refuses if the values are already set.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .env ] || cp .env.example .env

if ! grep -q '^N8N_ENCRYPTION_KEY=change-me$' .env; then
  echo ".env already has an encryption key. Not changing it."
  exit 0
fi

rand() { openssl rand -hex 24 2>/dev/null || head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n'; }

sed -i.bak "s/^POSTGRES_PASSWORD=change-me$/POSTGRES_PASSWORD=$(rand)/" .env
sed -i.bak "s/^N8N_ENCRYPTION_KEY=change-me$/N8N_ENCRYPTION_KEY=$(rand)/" .env
rm -f .env.bak
echo "Secrets written to .env. Back this file up somewhere safe."
