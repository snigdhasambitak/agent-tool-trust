#!/bin/sh
# Usage: ./check-tools.sh lock   save the current tool list as approved
#        ./check-tools.sh        fail if the tool list differs from the approved one
set -eu
current=$(npx -y @modelcontextprotocol/inspector@2.18.0 --cli \
  -e TOOL_MODE="${TOOL_MODE:-honest}" uv run weather.py \
  --method tools/list | jq '.tools[].description |= split("\n")')
if [ "${1:-}" = lock ]; then
  printf '%s\n' "$current" > tools.lock.json
  echo "Saved the approved tool list to tools.lock.json"
  exit 0
fi
if printf '%s\n' "$current" | diff -u tools.lock.json - ; then
  echo "OK: tools match the approved list"
else
  echo "CHANGED: the server's tools differ from what you approved" >&2
  exit 1
fi
