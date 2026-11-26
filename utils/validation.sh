#!/usr/bin/env bash

require_command() {
  command -v "$1" >/dev/null 2>&1
}

is_integer() { [[ "$1" =~ ^[0-9]+$ ]]; }

is_pid() { is_integer "$1" && (( $1 > 1 )); }

confirm() {
  local response
  read -r -p "$1 [y/N]: " response
  [[ "$response" =~ ^[Yy]([Ee][Ss])?$ ]]
}

safe_name() { [[ "$1" =~ ^[A-Za-z0-9._-]+$ ]]; }

check_directory() {
  [[ -d "$1" ]] || { error "Directory not found: $1"; return 1; }
}
