#!/usr/bin/env bash
# Guardian Vault — Backend verification script.
# Hits the live Supabase REST API to confirm:
#   1. .env credentials work
#   2. profiles / devices / auth_sessions tables exist (RLS-protected)
#   3. 5 storage buckets exist
#   4. Auth (signup) endpoint is reachable
#
# Run AFTER applying supabase/MASTER_SETUP.sql in Supabase Studio.

set -euo pipefail

cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
  echo "ERROR: .env not found. Run from project root or create .env first."
  exit 1
fi

# shellcheck disable=SC1091
set -a; source .env; set +a

: "${SUPABASE_URL:?SUPABASE_URL missing in .env}"
: "${SUPABASE_ANON_KEY:?SUPABASE_ANON_KEY missing in .env}"

echo "============================================================"
echo " Guardian Vault — Backend Verification"
echo " Project: $(basename "$SUPABASE_URL" | sed 's/.supabase.co//')"
echo "============================================================"

ok=0
fail=0

check() {
  local label="$1"; shift
  local expected="$1"; shift
  local got
  got=$(curl -s -o /dev/null -w "%{http_code}" "$@")
  if [[ "$got" == "$expected" ]]; then
    echo "  [PASS $got] $label"
    ok=$((ok+1))
  else
    echo "  [FAIL $got (want $expected)] $label"
    fail=$((fail+1))
  fi
}

echo ""
echo "1. Tables reachable via REST (expect 401 — RLS denies anon SELECT):"
check "profiles"      401 -H "apikey: $SUPABASE_ANON_KEY" \
                          -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
                          "$SUPABASE_URL/rest/v1/profiles?select=id&limit=1"
check "devices"       401 -H "apikey: $SUPABASE_ANON_KEY" \
                          -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
                          "$SUPABASE_URL/rest/v1/devices?select=id&limit=1"
check "auth_sessions" 401 -H "apikey: $SUPABASE_ANON_KEY" \
                          -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
                          "$SUPABASE_URL/rest/v1/auth_sessions?select=id&limit=1"

echo ""
echo "2. Storage buckets reachable via REST (expect 200 — bucket list is public):"
for bucket in profile photos videos exports temp; do
  check "bucket:$bucket" 200 -H "apikey: $SUPABASE_ANON_KEY" \
                              -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
                              "$SUPABASE_URL/storage/v1/bucket/$bucket"
done

echo ""
echo "3. Auth endpoint reachable (expect 400 — invalid email probe):"
check "auth.signup" 400 -H "apikey: $SUPABASE_ANON_KEY" \
                         -H "Content-Type: application/json" \
                         -X POST \
                         "$SUPABASE_URL/auth/v1/signup" \
                         -d '{"email":"probe@invalid","password":"x"}'

echo ""
echo "============================================================"
echo " Result: $ok passed, $fail failed"
echo "============================================================"
[[ "$fail" -eq 0 ]] && exit 0 || exit 1
