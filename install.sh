#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$ROOT_DIR"/{reports,backups,logs}
chmod +x "$ROOT_DIR/main.sh" "$ROOT_DIR/install.sh"
printf 'LSAST installed. Start it with:\n  %s/main.sh\n' "$ROOT_DIR"
printf 'Optional Ubuntu/Debian packages: sudo apt install sysstat traceroute dnsutils curl ufw shellcheck\n'
