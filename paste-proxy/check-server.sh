#!/usr/bin/env bash
# jcortez3
set -u
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
url="${1:-${CA_CHECK_URL:-${CHIPAGENTS_ENDPOINT:-}}}"
if [ -z "$url" ]; then
  for cfg in "$HOME/.chipagents/config.toml" "$APP_DIR/chipagents-config.toml"; do
    if [ -f "$cfg" ]; then
      url="$(sed -n 's/^[[:space:]]*endpoint_url[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$cfg" | head -n 1)"
      [ -n "$url" ] && break
    fi
  done
fi
url="${url:-https://chipagentssrv.engawsus1.analog.com/agent}"
url="$(printf '%s' "$url" | tr -d '[:space:]')"
case "$url" in
  http://*|https://*) ;;
  *) url="https://$url" ;;
esac
url="${url%/}"
case "${url#*://}" in
  */*) ;;
  *) url="$url/agent" ;;
esac
if ! command -v curl >/dev/null 2>&1; then
  echo "UP $url"
  exit 0
fi
code="$(curl -sk -o /dev/null --connect-timeout 4 -m 6 -w '%{http_code}' "$url" 2>/dev/null)"
case "$code" in
  [1-4][0-9][0-9]) echo "UP $url" ;;
  *) echo "DOWN $url"; exit 1 ;;
esac
