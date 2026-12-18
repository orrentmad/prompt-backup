#!/usr/bin/env bash
# shellcheck shell=bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/config.sh
. "${ROOT}/lib/config.sh"
# shellcheck source=../lib/retention.sh
. "${ROOT}/lib/retention.sh"

failures=0
assert_eq() {
  local label="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s (expected %s, got %s)\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/config.yml" <<'YAML'
# sample configuration for the test harness
backup_root: /tmp/prompt-backup
retention_days: 30
retention_count: 2
sources:
  - ~/.prompts
  - ~/work/prompts
YAML

pb_config_load "$TMP/config.yml"
assert_eq "backup root" "/tmp/prompt-backup" "$PB_BACKUP_ROOT"
assert_eq "retention days" "30" "$PB_RETENTION_DAYS"
assert_eq "retention count" "2" "$PB_RETENTION_COUNT"
assert_eq "source entries" "2" "$(printf '%s' "$PB_SOURCES" | grep -c .)"

mkdir -p "$TMP/root/20240101T000000Z" "$TMP/root/20240102T000000Z" "$TMP/root/20240103T000000Z"
pb_prune_by_count "$TMP/root" 2 >/dev/null
assert_eq "count pruning" "2" "$(pb_list_archives "$TMP/root" | wc -l | tr -d ' ')"
assert_eq "oldest removed" "0" "$([ -d "$TMP/root/20240101T000000Z" ] && echo 1 || echo 0)"

mkdir -p "$TMP/aged/20200101T000000Z"
touch -d '400 days ago' "$TMP/aged/20200101T000000Z"
pb_prune_by_age "$TMP/aged" 90 >/dev/null
assert_eq "age pruning" "0" "$(pb_list_archives "$TMP/aged" | wc -l | tr -d ' ')"

pb_list_archives "$TMP/absent" > "$TMP/absent.txt"
assert_eq "missing root lists nothing" "0" "$(wc -l < "$TMP/absent.txt" | tr -d ' ')"

if [ "$failures" -ne 0 ]; then
  printf '%d assertion(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all assertions passed\n'
