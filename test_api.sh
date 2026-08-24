#!/usr/bin/env bash
# Smoke-test every endpoint of the Customer Support RAG API.
#
#   ./test_api.sh                      # test a locally running backend
#   BASE=http://192.168.4.77:8000 ./test_api.sh    # test someone else's backend
#
# Read-only by default. Set WRITE=1 to also exercise /api/ingest.

set -uo pipefail

BASE="${BASE:-http://127.0.0.1:8000}"
WRITE="${WRITE:-0}"
pass=0
fail=0

call() {
  local name="$1" method="$2" path="$3" body="${4:-}"
  local out code
  if [[ -n "$body" ]]; then
    out=$(curl -s -m 60 -w '\n%{http_code}' -X "$method" "$BASE$path" \
      -H 'Content-Type: application/json' -d "$body")
  else
    out=$(curl -s -m 60 -w '\n%{http_code}' -X "$method" "$BASE$path")
  fi
  code="${out##*$'\n'}"
  local payload="${out%$'\n'*}"

  if [[ "$code" =~ ^2 ]]; then
    printf '  \033[32mPASS\033[0m %-3s %-28s %s\n' "$code" "$path" "$name"
    pass=$((pass + 1))
  else
    printf '  \033[31mFAIL\033[0m %-3s %-28s %s\n' "$code" "$path" "$name"
    fail=$((fail + 1))
  fi
  printf '       %.180s\n' "$payload"
}

echo "Testing $BASE"
echo

echo "-- read endpoints --"
call "service banner"     GET  "/"
call "health check"       GET  "/api/health"
call "collection stats"   GET  "/api/stats"
call "list tickets"       GET  "/api/tickets?limit=3"
call "filter by category" GET  "/api/tickets?category=billing&limit=3"
call "one ticket"         GET  "/api/tickets/TKT-1001"
call "openapi schema"     GET  "/openapi.json"

echo
echo "-- retrieval --"
call "vector search" POST "/api/search" \
  '{"query":"refund not received","top_k":3}'
call "filtered search" POST "/api/search" \
  '{"query":"login problem","top_k":3,"filters":{"category":"account"}}'

echo
echo "-- generation (RAG) --"
call "chat" POST "/api/chat" \
  '{"message":"How do I get a refund for a duplicate charge?","top_k":3}'
call "chat with history" POST "/api/chat" \
  '{"message":"What was the root cause?","history":[{"role":"user","content":"Tell me about duplicate charges"},{"role":"assistant","content":"They are caused by gateway retries."}]}'
call "triage" POST "/api/triage" \
  '{"subject":"Charged twice this month","body":"I was billed twice on my card and need this fixed urgently."}'
call "draft reply" POST "/api/draft-reply" \
  '{"subject":"Charged twice this month","body":"I was billed twice and want a refund.","tone":"friendly"}'

echo
echo "-- streaming (SSE) --"
sse=$(curl -s -N -m 60 -X POST "$BASE/api/chat/stream" \
        -H 'Content-Type: application/json' \
        -d '{"message":"login issues"}')
if [[ "$sse" == *"event: "* ]]; then
  printf '  \033[32mPASS\033[0m     %-28s %s\n' "/api/chat/stream" "SSE events received"
  pass=$((pass + 1))
else
  printf '  \033[31mFAIL\033[0m     %-28s %s\n' "/api/chat/stream" "no SSE events"
  fail=$((fail + 1))
fi

if [[ "$WRITE" == "1" ]]; then
  echo
  echo "-- write endpoints --"
  call "reindex documents/" POST "/api/ingest" '{"reset":false}'
fi

echo
echo "passed: $pass   failed: $fail"
[[ "$fail" -eq 0 ]]
