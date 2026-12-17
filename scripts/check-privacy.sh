#!/usr/bin/env bash
set -euo pipefail

if rg -n \
  'fetch[[:space:]]*\(|XMLHttpRequest|WebSocket|urllib\.request|requests\.(get|post)|httpx\.|aiohttp|HttpClient[[:space:]]*\(' \
  app components backend/app mobile/lib; then
  echo "Privacy check failed: runtime network client found in app source."
  exit 1
fi

echo "Privacy check passed: no runtime network clients found in app source."
