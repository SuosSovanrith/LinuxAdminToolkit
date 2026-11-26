#!/usr/bin/env bash

log_message() {
  local level="$1" message="$2"
  mkdir -p "$LOG_DIR"
  printf '%s [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$level" "$message" >> "$LOG_DIR/toolkit.log"
}

info() { printf '[INFO] %s\n' "$*"; log_message INFO "$*"; }
success() { printf '[OK] %s\n' "$*"; log_message OK "$*"; }
warn() { printf '[WARNING] %s\n' "$*"; log_message WARNING "$*"; }
error() { printf '[ERROR] %s\n' "$*" >&2; log_message ERROR "$*"; }
