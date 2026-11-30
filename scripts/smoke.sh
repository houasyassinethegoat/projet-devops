#!/usr/bin/env bash
# ============================================================================
# smoke.sh — Vérification "smoke" simple : Passed / Failed (exigence énoncé)
#
# Usage : bash scripts/smoke.sh [url]
#   ex.  bash scripts/smoke.sh http://localhost:3000/health
#
# Comportement :
#   • écrit le détail du test dans artifacts/smoke-result.txt (archivé ensuite
#     par le stage Archive Artifacts de Jenkins) ;
#   • exit 0  → le stage Smoke Test est marqué PASSED ;
#   • exit 1  → le stage est marqué FAILED (le pipeline s'arrête en rouge).
# ============================================================================
set -u

URL="${1:-http://localhost:3000/health}"
mkdir -p artifacts

HTTP_CODE=$(curl -s -o artifacts/smoke-response.txt -w "%{http_code}" \
             --max-time 10 "$URL") || HTTP_CODE="000"

{
  echo "date:   $(date -Iseconds)"
  echo "url:    $URL"
  echo "status: $HTTP_CODE"
  echo "body:   $(cat artifacts/smoke-response.txt 2>/dev/null)"
} > artifacts/smoke-result.txt

if [ "$HTTP_CODE" = "200" ] && grep -q "OK" artifacts/smoke-response.txt 2>/dev/null; then
    echo "SMOKE TEST: PASSED (HTTP 200 depuis $URL)"
    exit 0
else
    echo "SMOKE TEST: FAILED (HTTP $HTTP_CODE depuis $URL)"
    exit 1
fi
