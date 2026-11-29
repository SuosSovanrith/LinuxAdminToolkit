#!/usr/bin/env bash

backup_manager_menu() {
  local choice source destination archive restore_to
  printf '\n=== Backup & Recovery ===\n1. Create backup\n2. List backups\n3. Verify backup\n4. Restore backup\n5. Return\n'
  read -r -p 'Select an option: ' choice
  case "$choice" in
    1) read -r -p 'Source directory: ' source; create_backup "$source" ;;
    2) find "$BACKUP_DIR" -maxdepth 1 -name '*.tar.gz' -type f -printf '%TY-%Tm-%Td %TT %p\n' 2>/dev/null | sort -r ;;
    3) read -r -p 'Backup archive path: ' archive; verify_backup "$archive" ;;
    4) read -r -p 'Backup archive path: ' archive; read -r -p 'Empty restore directory: ' restore_to; restore_backup "$archive" "$restore_to" ;;
    5) return ;;
    *) error "Invalid selection." ;;
  esac
}

create_backup() {
  local source="$1" name archive
  check_directory "$source" || return 1
  name="$(basename "${source%/}")_$(date '+%Y%m%d_%H%M%S').tar.gz"; archive="$BACKUP_DIR/$name"
  tar -C "$(dirname "${source%/}")" -czf "$archive" "$(basename "${source%/}")" && sha256sum "$archive" > "$archive.sha256" && success "Created $archive" || error "Backup failed."
}

verifverify_backup() {
  [[ -f "$1" && -f "$1.sha256" ]] || { error "Archive or checksum file not found."; return 1; }
  (cd "$(dirname "$1")" && sha256sum -c "$(basename "$1").sha256") || { error "Backup verification failed — archive may be corrupted."; return 1; }
}y_backup() { [[ -f "$1" && -f "$1.sha256" ]] || { error "Archive or checksum file not found."; return 1; }; (cd "$(dirname "$1")" && sha256sum -c "$(basename "$1").sha256"); }

restore_backup() {
  [[ -f "$1" ]] || { error "Backup archive not found."; return 1; }
  [[ ! -e "$2" || ( -d "$2" && -z "$(find "$2" -mindepth 1 -print -quit 2>/dev/null)" ) ]] || { error "Restore directory must be new or empty."; return 1; }
  if confirm "Extract $1 into $2?"; then mkdir -p "$2" && tar -xzf "$1" -C "$2" && success "Restore completed."; else info "Restore cancelled."; fi
}
