#!/usr/bin/env bash
set -euo pipefail

SRVPORT="${SRVPORT:-4499}"
RSPFILE="${RSPFILE:-/tmp/wisecow-response}"

cleanup() { rm -f "$RSPFILE"; }
trap cleanup EXIT INT TERM

get_api() {
  local line
  IFS= read -r line || true
  printf '%s\n' "$line"
}

handleRequest() {
  get_api >/dev/null
  local quote
  quote="$(fortune)"
  {
    printf 'HTTP/1.1 200 OK\r\n'
    printf 'Content-Type: text/html; charset=utf-8\r\n'
    printf 'Connection: close\r\n\r\n'
    printf '<pre>%s</pre>\n' "$(cowsay "$quote")"
  } > "$RSPFILE"
}

for cmd in fortune cowsay nc mkfifo; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing dependency: $cmd" >&2
    exit 1
  }
done

rm -f "$RSPFILE"
mkfifo "$RSPFILE"
echo "Wisecow listening on port=${SRVPORT}..."
while true; do
  cat "$RSPFILE" | nc -lN "$SRVPORT" | handleRequest || true
  sleep 0.1
done
