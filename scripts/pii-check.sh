#!/usr/bin/env bash
set -euo pipefail

MODE="${1:?mode: diff or commits}"
BASE="${2:?base ref}"

if [ "$MODE" = "diff" ]; then
  TEXT=$(git diff "origin/$BASE"...HEAD -U0 -- . ':!scripts/pii-check.sh' ':!composer.lock' | grep -E '^\+[^+]' || true)
else
  TEXT=$(git log "origin/$BASE"..HEAD --format=%B || true)
fi

FOUND=0
check() {
  if echo "$TEXT" | grep -Eq "$2"; then
    echo "Possible PII found: $1"
    echo "$TEXT" | grep -En "$2" | head -5
    FOUND=1
  fi
}

check "email address" '[A-Za-z0-9._%+-]+@(gmail|yahoo|outlook|hotmail)\.[A-Za-z]{2,}'
check "mobile number" '(^|[^0-9])[6-9][0-9]{9}([^0-9]|$)'
check "Aadhaar-style number" '(^|[^0-9])[0-9]{4} [0-9]{4} [0-9]{4}([^0-9]|$)'
check "PAN-style number" '(^|[^A-Z])[A-Z]{5}[0-9]{4}[A-Z]([^A-Z]|$)'

if [ "$FOUND" -eq 1 ]; then
  echo "PII check failed"
  exit 1
fi
echo "PII check succeeded"