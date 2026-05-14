#!/usr/bin/env bash
# shellcheck shell=bash
# Minimal reader for the flat YAML configuration used by prompt-backup.

PB_SOURCES=""
PB_BACKUP_ROOT="${HOME}/.local/share/prompt-backup"
PB_RETENTION_DAYS=30
PB_RETENTION_COUNT=14

pb_trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

pb_config_load() {
  local file="$1"
  local line key="" value item
  PB_SOURCES=""
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    case "$line" in
      ''|\#*) continue ;;
    esac
    if [ "${line# }" != "$line" ]; then
      item="$(pb_trim "${line#*-}")"
      if [ "$key" = "sources" ] && [ -n "$item" ]; then
        PB_SOURCES="${PB_SOURCES}${item}"$'\n'
      fi
      continue
    fi
    key="$(pb_trim "${line%%:*}")"
    value="$(pb_trim "${line#*:}")"
    if [ -z "$value" ]; then
      continue
    fi
    case "$key" in
      backup_root) PB_BACKUP_ROOT="$value" ;;
      retention_days) PB_RETENTION_DAYS="$value" ;;
      retention_count) PB_RETENTION_COUNT="$value" ;;
      sources) PB_SOURCES="${value}"$'\n' ;;
    esac
  done < "$file"
}
