#!/usr/bin/env bash

security_audit_summary() {
  local insecure firewall
  insecure="$(find "${SECURITY_PATHS[@]}" -xdev -type f -perm -0002 2>/dev/null | wc -l | tr -d ' ')"
  if require_command ufw; then
    firewall="$(ufw status 2>/dev/null | awk 'NR==1 {print $2}' | tr '[:lower:]' '[:upper:]')" || firewall=UNKNOWN
  else
    firewall=UNAVAILABLE
  fi
  printf 'World-writable files in configured paths: %s\nFirewall Status: %s\n' "$insecure" "${firewall:-UNKNOWN}"
}

security_audit_menu() {
  local choice file
  printf '\n=== Security Audit ===\n1. Run audit summary\n2. Record file checksum\n3. Verify recorded checksums\n4. Return\n'
  read -r -p 'Select an option: ' choice
  case "$choice" in
    1) run_security_audit ;;
    2) read -r -p 'File to record: ' file; [[ -f "$file" ]] || { error "Regular file not found."; return 1; }; record_integrity "$file" && success "Checksum recorded." ;;
    3) verify_integrity ;;
    4) return ;;
    *) error "Invalid selection." ;;
  esac
}

run_security_audit() {
  printf '\nLocal user accounts:\n'; getent passwd | awk -F: '{print $1, "UID=" $3, "Shell=" $7}'
  printf '\nSudo group members:\n'; getent group sudo | cut -d: -f4 || warn "No sudo group found on this system."
  printf '\nFirewall:\n'; if require_command ufw; then ufw status 2>/dev/null || warn "Firewall status needs elevated privileges."; else warn "ufw is not installed."; fi
  printf '\n'; security_audit_summary
  printf '\nWorld-writable files (configured paths):\n'; find "${SECURITY_PATHS[@]}" -xdev -type f -perm -0002 -print 2>/dev/null | head -n 25 || true
}

record_integrity() {
  local file absolute_file
  mkdir -p "$(dirname "$INTEGRITY_FILE")"
  for file in "$@"; do
    absolute_file="$(cd "$(dirname "$file")" && pwd)/$(basename "$file")"
    sha256sum "$absolute_file" >> "$INTEGRITY_FILE"
  done
}

verify_integrity() {
  [[ -f "$INTEGRITY_FILE" ]] || { warn "No integrity checksum file has been created."; return 0; }
  sha256sum -c "$INTEGRITY_FILE" || warn "One or more integrity checks failed."
}
