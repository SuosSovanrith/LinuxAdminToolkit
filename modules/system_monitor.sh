#!/usr/bin/env bash

memory_usage_percent() {
  free | awk '/^Mem:/ { printf "%.0f", ($3 / $2) * 100 }'
}

cpu_usage_percent() {
  if require_command mpstat; then
    mpstat 1 1 | awk '/Average:/ { printf "%.0f", 100 - $NF }'
  else
    awk '/^cpu / { total=$2+$3+$4+$5+$6+$7+$8; printf "%.0f", (($2+$3+$4+$6+$7+$8)/total)*100 }' /proc/stat
  fi
}

status_for_usage() {
  local value="$1" threshold="$2"
  if (( value >= threshold )); then printf 'WARNING'; else printf 'OK'; fi
}

system_monitor_summary() {
  local cpu memory root_disk
  cpu="$(cpu_usage_percent)"; memory="$(memory_usage_percent)"
  root_disk="$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')"
  printf 'CPU Usage: %s%% [%s]\n' "$cpu" "$(status_for_usage "$cpu" "$CPU_WARNING")"
  printf 'Memory Usage: %s%% [%s]\n' "$memory" "$(status_for_usage "$memory" "$MEMORY_WARNING")"
  printf 'Root Disk Usage: %s%% [%s]\n' "$root_disk" "$(status_for_usage "$root_disk" "$DISK_WARNING")"
}

system_monitor_menu() {
  printf '\n=== System Monitoring ===\n'
  printf 'Hostname: %s\nKernel: %s\nUser: %s\nUptime: %s\n' "$(hostname)" "$(uname -r)" "$(whoami)" "$(uptime -p)"
  system_monitor_summary
  printf '\nFilesystem usage:\n'; df -hT -x tmpfs -x devtmpfs 2>/dev/null
  printf '\nLogged-in users:\n'; who || true
}
