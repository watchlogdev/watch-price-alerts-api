#!/usr/bin/env bash
# Track a Watch with a Target Price – cURL example
# Usage: WATCHLOG_API_KEY=your-key bash create_alert.sh
set -euo pipefail

curl -sS --fail-with-body -X POST "https://www.watchlog.dev/api/v1/products" \
  -H "Authorization: Bearer ${WATCHLOG_API_KEY}" \
  -H "Content-Type: application/json" \
  --data '{"product": "126610LN", "marketplace": "com", "target_price": 13500}'
