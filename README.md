# Linux System Administration & Security Toolkit (LSAST)

LSAST is a modular Bash application for Linux system monitoring, network
diagnostics, process inspection, security auditing, backups, log analysis,
reporting, and scheduled automation. It was created for the CYBR 352 Linux
Fundamentals final project.

## Features

- Monitor CPU, memory, disk, filesystems, uptime, and logged-in users.
- Test ping, DNS, HTTPS connectivity, routes, addresses, and listening ports.
- Inspect processes and services and safely send `SIGTERM` to a selected PID.
- Audit users, firewall status, world-writable files, and file checksums.
- Create, verify, and restore compressed backups.
- Review journal errors, failed logins, and recent login activity.
- Generate timestamped system health and security reports.
- Install or remove a daily report cron job.

## Project Structure

```text
LinuxAdminToolkit/
├── main.sh                 # Application entry point and menus
├── install.sh              # Creates runtime directories and sets permissions
├── config/
│   └── settings.conf       # Thresholds, targets, and scan settings
├── modules/                # Toolkit feature modules
├── utils/                  # Logging, validation, and report helpers
├── backups/                # Generated backup archives
├── logs/                   # Runtime logs
└── reports/                # Generated system reports
```

The `backups`, `logs`, and `reports` directories are created automatically and
their generated contents are not committed to Git.

## Prerequisites

- A Linux operating system
- Bash 4 or newer
- Standard Linux utilities, including `awk`, `df`, `find`, `free`, `getent`,
  `ping`, `ps`, `sha256sum`, and `tar`
- `ip` and `ss` from the `iproute2` package

Some features also use `systemctl` and `journalctl` and therefore work best on
a systemd-based distribution.

### Optional Dependencies

- `curl` — HTTPS connectivity tests
- `sysstat` — CPU monitoring through `mpstat`
- `ufw` — firewall status
- `cron` — scheduled report generation
- `last` and `lastb` — login-history analysis
- `shellcheck` — development-time Bash validation

On Debian, Ubuntu, or Kali Linux, install the commonly needed packages with:

```bash
sudo apt update
sudo apt install procps iproute2 iputils-ping curl sysstat ufw cron
```

Missing optional commands are reported or skipped without stopping the main
application.

## Installation

Clone the repository:

```bash
git clone https://github.com/tokata453/LinuxAdminToolkit.git
cd LinuxAdminToolkit
```

Prepare the runtime directories and executable permissions:

```bash
chmod +x install.sh main.sh
./install.sh
```

The installer does not install system packages.

## Usage

### Interactive Mode

Start the menu-driven toolkit:

```bash
./main.sh
```

The main menu provides access to all monitoring, diagnostic, security, backup,
log, reporting, and scheduling features.

### Generate a Report

Generate a complete report without opening the interactive menu:

```bash
./main.sh --report
```

Reports are saved as:

```text
reports/system_report_YYYYMMDD_HHMMSS.txt
```

### Scheduled Reports

Select **Scheduled Automation** from the main menu to:

1. Preview the report cron entry.
2. Install a daily report job for 8:00 AM.
3. Remove cron entries created by LSAST.

The toolkit only manages cron lines marked with `# LSAST`.

## Example Output

### Normal run — system report generation

```
$ ./main.sh --report
LINUX SYSTEM HEALTH AND SECURITY REPORT
======================================
Generated: Mon Nov 30 09:14:02 UTC 2026

System Monitoring:
CPU Usage: 12% [OK]
Memory Usage: 41% [OK]
Root Disk Usage: 63% [OK]

Network Diagnostics:
External Ping: PASS
DNS Resolution: PASS
Web Connectivity: PASS
Listening Ports: 7

Top CPU Processes:
    PID USER     COMMAND          %CPU %MEM
      1 root     systemd           0.0  0.1
    842 user     main.sh           0.3  0.2
    901 user     sshd              0.1  0.3

Security Audit:
World-writable files in configured paths: 2
Firewall Status: ACTIVE

Backup Status:
Latest backup: home_20261129_221500.tar.gz (2026-11-29 22:15:00)

Log Analysis:
Journal errors (last 24 hours): 3
Failed login records: 1

[OK] Report saved to /home/user/LinuxAdminToolkit/reports/system_report_20261130_091402.txt
```

### Interactive run — System Monitoring menu

```
$ ./main.sh

LINUX SYSTEM ADMINISTRATION & SECURITY TOOLKIT
Version 1.0 | CYBR 352 Final Project
1. System Monitoring
2. Network Diagnostics
3. Process & Service Management
4. Security Auditing
5. Backup & Recovery
6. System Log Analysis
7. Generate Full System Report
8. Scheduled Automation
9. Exit
Select an option: 1

=== System Monitoring ===
Hostname: cybr352-vm
Kernel: 6.8.0-45-generic
User: student
Uptime: up 2 hours, 14 minutes
CPU Usage: 9% [OK]
Memory Usage: 38% [OK]
Root Disk Usage: 63% [OK]

Filesystem usage:
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda1      ext4   40G   25G   13G  65% /

Logged-in users:
student  tty7         2026-11-30 07:00
Press Enter to continue...
```

### Error case — invalid PID in Process Management

```
Select an option: 3

=== Process & Service Management ===
1. Top CPU processes
2. Top memory processes
3. Search process
4. Inspect/terminate PID
5. Service status
6. Return
Select an option: 4
PID: abc123
[ERROR] Invalid PID.
Press Enter to continue...
```

### Error case — missing required tool at startup

```
$ ./main.sh
[ERROR] Missing required commands: ss
[ERROR] Install them with: sudo apt install coreutils findutils procps iproute2 iputils-ping
$ echo $?
1
```

### Error case — checksum verification failure

```
Select an option: 5
Backup archive path: backups/home_20261129_221500.tar.gz
backups/home_20261129_221500.tar.gz: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
[WARNING] One or more integrity checks failed.
```

## Module Overview

### System Monitoring

Displays host information, uptime, CPU usage, memory usage, root disk usage,
mounted filesystems, and logged-in users. Usage values are compared with the
warning thresholds in `config/settings.conf`.

### Network Diagnostics

Shows network addresses and routes, tests external ping, DNS resolution, and
HTTPS connectivity, and lists listening TCP and UDP ports.

### Process and Service Management

Lists processes by CPU or memory usage, searches for processes, inspects a PID,
and reads systemd service status. Process termination validates the PID, asks
for confirmation, and sends `SIGTERM`.

### Security Auditing

Lists local accounts and sudo-group members, checks UFW status, searches the
configured paths for world-writable files, and records or verifies SHA-256
checksums for selected files.

### Backup and Recovery

Creates timestamped `.tar.gz` archives with SHA-256 checksum files. Backups can
be listed, verified, and restored into a new or empty directory.

### Log Analysis

Counts recent system journal errors and failed-login records and displays
recent journal errors and login activity. Access to some records may require
elevated privileges.

## Configuration

Edit `config/settings.conf` to change toolkit behavior:

| Setting | Purpose | Default |
| --- | --- | --- |
| `CPU_WARNING` | CPU usage warning threshold | `80` |
| `MEMORY_WARNING` | Memory usage warning threshold | `80` |
| `DISK_WARNING` | Root disk usage warning threshold | `85` |
| `BACKUP_RETENTION_DAYS` | Intended backup retention period | `30` |
| `PING_TARGET` | Address used for ping tests | `1.1.1.1` |
| `DNS_TEST_DOMAIN` | Domain used for DNS tests | `cloudflare.com` |
| `WEB_TEST_URL` | URL used for HTTPS tests | Google connectivity endpoint |
| `LOG_LOOKBACK_HOURS` | Journal-analysis timeframe | `24` |
| `SECURITY_SCAN_PATHS` | Paths scanned for writable files | `/tmp /var/tmp` |
| `INTEGRITY_FILE` | Checksum database path | `config/integrity_checksums.sha256` |

## Generated Files

- `backups/` contains backup archives and their checksum files.
- `logs/toolkit.log` contains toolkit activity messages.
- `logs/cron.log` contains output from scheduled reports.
- `reports/` contains generated system reports.
- `config/integrity_checksums.sha256` contains recorded file checksums.

## Safety

- The toolkit is read-only by default.
- Process termination requires PID validation and confirmation.
- Processes receive `SIGTERM`; the toolkit does not force-kill them.
- Restoration requires a new or empty destination and confirmation.
- Backups include SHA-256 checksums for integrity verification.
- Cron changes require confirmation and only affect entries marked `# LSAST`.
- Missing optional tools do not stop the toolkit.

## Permissions

Run the toolkit as a regular user for normal operation. Some firewall, journal,
login-history, service, and process information may require elevated
privileges. Only use `sudo` when you understand why a specific operation needs
it.

## Known Limitations

- `BACKUP_RETENTION_DAYS` is reserved for future cleanup logic and is not
  currently enforced.
- Service and journal features depend on systemd.
- Firewall information depends on UFW.
- Login-history results depend on `last` and `lastb`.
- The toolkit is designed for Linux and does not support Windows or macOS.

## Troubleshooting

### Permission denied

Ensure the entry scripts are executable:

```bash
chmod +x install.sh main.sh
```

### A command is unavailable

Install the package providing the command. Optional features will otherwise be
skipped or marked unavailable.

### Firewall information is unavailable

Install UFW and run the firewall check with sufficient privileges:

```bash
sudo apt install ufw
sudo ufw status
```

### Journal results are empty

The current user may not have permission to read the system journal, or no
matching errors may exist during the configured lookback period.

### Cron is unavailable

Install and enable the cron service before using Scheduled Automation.

## Contributing

Issues and pull requests are welcome. Keep changes modular, follow the existing
Bash style, and validate scripts before submitting:

```bash
bash -n main.sh install.sh utils/*.sh modules/*.sh
shellcheck main.sh install.sh utils/*.sh modules/*.sh
```

## Author

Created by [TOKATA453](https://github.com/tokata453) for CYBR 352 Linux
Fundamentals.
