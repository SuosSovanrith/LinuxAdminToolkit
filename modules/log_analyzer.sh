#!/usr/bin/env bash

log_analyzer_summary() {
  local errors failed
  if require_command journalctl; then errors="$(journalctl --since "$LOG_LOOKBACK_HOURS hours ago" -p err --no-pager 2>/dev/null | wc -l | tr -d ' ')"; else errors=UNAVAILABLE; fi
  failed="$(lastb 2>/dev/null | grep -cv '^$' || true)"
  printf 'Journal errors (last %s hours): %s\nFailed login records: %s\n' "$LOG_LOOKBACK_HOURS" "$errors" "${failed:-0}"
}

log_analyzer_menu() {
  printf '\n=== System Log Analysis ===\n'; log_analyzer_summary
  if require_command journalctl; then printf '\nRecent journal errors:\n'; journalctl --since "$LOG_LOOKBACK_HOURS hours ago" -p err --no-pager 2>/dev/null | tail -n 20 || warn "Journal access is unavailable."; fi
  printf '\nRecent login activity:\n'; last -n 10 2>/dev/null || true
}
