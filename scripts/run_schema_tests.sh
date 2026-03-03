#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

POSTGRES_USER="${POSTGRES_USER:-postgres}"
POSTGRES_DB="${POSTGRES_DB:-aspire_fitness_test}"

ok_dir="tests/sql/ok"
fail_dir="tests/sql/fail"

if [[ ! -d "$ok_dir" || ! -d "$fail_dir" ]]; then
  echo "Missing test directories under tests/sql" >&2
  exit 1
fi

echo "Preparing test database..."
scripts/test_ddl_with_compose.sh >/dev/null

echo "Running success cases..."
for file in "$ok_dir"/*.sql; do
  echo "  PASS EXPECTED: $file"
  docker compose exec -T postgres psql \
    -U "$POSTGRES_USER" \
    -d "$POSTGRES_DB" \
    -v ON_ERROR_STOP=1 \
    -f - < "$file" >/dev/null
  echo "    OK"
done

echo "Running rejection cases..."
for file in "$fail_dir"/*.sql; do
  echo "  FAIL EXPECTED: $file"
  if docker compose exec -T postgres psql \
    -U "$POSTGRES_USER" \
    -d "$POSTGRES_DB" \
    -v ON_ERROR_STOP=1 \
    -f - < "$file" >/dev/null 2>&1; then
    echo "    ERROR: expected failure but script succeeded" >&2
    exit 1
  fi
  echo "    OK (failed as expected)"
done

echo "All schema tests passed."
