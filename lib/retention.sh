#!/usr/bin/env bash
# shellcheck shell=bash
# Age and count retention for prompt-backup archive folders.

pb_list_archives() {
  local root="$1" entry
  [ -d "$root" ] || return 0
  for entry in "$root"/*; do
    [ -d "$entry" ] || continue
    printf '%s\n' "${entry##*/}"
  done
}

pb_prune_by_age() {
  local root="$1" days="$2" entry
  [ -d "$root" ] || return 0
  for entry in "$root"/*; do
    [ -d "$entry" ] || continue
    if [ -n "$(find "$entry" -maxdepth 0 -mtime +"$days" 2>/dev/null)" ]; then
      rm -rf -- "$entry"
      printf 'pruned by age: %s\n' "${entry##*/}"
    fi
  done
}

pb_prune_by_count() {
  local root="$1" keep="$2" entry total=0 excess
  [ -d "$root" ] || return 0
  for entry in "$root"/*; do
    [ -d "$entry" ] || continue
    total=$((total + 1))
  done
  excess=$((total - keep))
  if [ "$excess" -le 0 ]; then
    return 0
  fi
  for entry in "$root"/*; do
    [ -d "$entry" ] || continue
    [ "$excess" -gt 0 ] || break
    rm -rf -- "$entry"
    printf 'pruned by count: %s\n' "${entry##*/}"
    excess=$((excess - 1))
  done
}

pb_prune() {
  local root="$1" days="$2" keep="$3"
  pb_prune_by_age "$root" "$days"
  pb_prune_by_count "$root" "$keep"
}
