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

# Checks that all required commands are available and warns about missing
# optional ones. Required tools missing causes the toolkit to exit before
# the menu loads; optional tools missing only produces a warning, since
# individual modules already handle their absence gracefully.
check_deps() {
  local required=("$@") missing=() cmd
  for cmd in "${required[@]}"; do
    require_command "$cmd" || missing+=("$cmd")
  done
  if (( ${#missing[@]} > 0 )); then
    error "Missing required commands: ${missing[*]}"
    error "Install them with: sudo apt install coreutils findutils procps iproute2 iputils-ping"
    return 1
  fi
  return 0
}

# Warns (without exiting) about optional commands that are missing.
check_optional_deps() {
  local optional=("$@") missing=() cmd
  for cmd in "${optional[@]}"; do
    require_command "$cmd" || missing+=("$cmd")
  done
  if (( ${#missing[@]} > 0 )); then
    warn "Optional tools not found (related features will be skipped): ${missing[*]}"
    warn "To enable them: sudo apt install sysstat curl ufw cron"
  fi
}