#!/usr/bin/env bash
set -euo pipefail

BASE_ENV="${1:-.env.mainnet}"
OUT_ENV="${2:-.env.generated}"
LOCAL_ENV=".env.local"

if [[ ! -f "$BASE_ENV" ]]; then
  echo "❌ Base env file not found: $BASE_ENV" >&2
  exit 1
fi

tmp="$(mktemp)"
cp "$BASE_ENV" "$tmp"

if [[ -f "$LOCAL_ENV" ]]; then
  # For each KEY=... line in .env.local, remove KEY=... from base then append override.
  while IFS= read -r line; do
    [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
    key="${line%%=*}"
    # Skip invalid lines
    [[ -z "$key" || "$key" == "$line" ]] && continue
    # Delete existing key definitions
    grep -v -E "^${key}=" "$tmp" > "${tmp}.next" || true
    mv "${tmp}.next" "$tmp"
    echo "$line" >> "$tmp"
  done < "$LOCAL_ENV"
fi

mv "$tmp" "$OUT_ENV"
echo "✅ Wrote merged env to $OUT_ENV (base=$BASE_ENV, local=${LOCAL_ENV:-none})"
