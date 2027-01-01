#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://localhost:4499}"
TIMEOUT="${TIMEOUT:-5}"
tmp_file="$(mktemp)"
trap 'rm -f "$tmp_file"' EXIT

http_code="$(curl --silent --show-error --max-time "$TIMEOUT" \
  --output "$tmp_file" --write-out '%{http_code}' "$URL" 2>/dev/null || true)"

echo "Application URL : $URL"
echo "HTTP status     : ${http_code:-000}"

if [[ "$http_code" =~ ^2[0-9][0-9]$ ]] && grep -Fq '<pre>' "$tmp_file"; then
  echo "Application     : UP"
  exit 0
fi

echo "Application     : DOWN"
exit 1
