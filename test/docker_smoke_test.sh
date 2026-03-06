#!/usr/bin/env bash
# Docker Compose smoke test
# Usage: bash test/docker_smoke_test.sh
#
# Verifies:
#   1. docker compose build succeeds
#   2. docker compose up starts the app
#   3. Health check endpoint responds
#   4. Root page (articles#index) responds
#   5. Clean shutdown

set -euo pipefail

PROJECT="life-browser-test"
COMPOSE="docker compose -p ${PROJECT}"
BASE_URL="http://localhost:3000"
MAX_WAIT=60

cleanup() {
  echo "--- Cleaning up ---"
  $COMPOSE down --volumes --remove-orphans 2>/dev/null || true
}
trap cleanup EXIT

echo "=== 1. Building Docker image ==="
$COMPOSE build --no-cache
echo "PASS: build succeeded"

echo "=== 2. Starting services ==="
$COMPOSE up -d

echo "=== 3. Waiting for health check (max ${MAX_WAIT}s) ==="
elapsed=0
until curl -sf "${BASE_URL}/up" > /dev/null 2>&1; do
  if [ $elapsed -ge $MAX_WAIT ]; then
    echo "FAIL: health check did not pass within ${MAX_WAIT}s"
    echo "--- Container logs ---"
    $COMPOSE logs
    exit 1
  fi
  sleep 2
  elapsed=$((elapsed + 2))
  echo "  waiting... (${elapsed}s)"
done
echo "PASS: health check responded (${elapsed}s)"

echo "=== 4. Checking root page ==="
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/")
if [ "$HTTP_STATUS" -eq 200 ]; then
  echo "PASS: root page returned 200"
else
  echo "FAIL: root page returned ${HTTP_STATUS}"
  $COMPOSE logs
  exit 1
fi

echo "=== 5. Checking db:prepare ran (schema exists) ==="
$COMPOSE exec -T web bin/rails runner "puts Article.count" > /dev/null 2>&1
if [ $? -eq 0 ]; then
  echo "PASS: database is accessible"
else
  echo "FAIL: database is not accessible"
  $COMPOSE logs
  exit 1
fi

echo ""
echo "=== All smoke tests passed ==="
