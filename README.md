# Linux System Administration & Security Toolkit (LSAST)

A modular Bash application for the CYBR 352 Linux Fundamentals final project. It combines Linux monitoring, diagnostics, process inspection, security auditing, backups, log review, reporting, and cron automation.

## Run

```bash
chmod +x install.sh main.sh
./install.sh
./main.sh
```

Generate a report non-interactively:

```bash
./main.sh --report
```

## Optional Ubuntu/Debian dependencies

```bash
sudo apt install sysstat traceroute dnsutils curl ufw shellcheck
```

Core functions use standard tools such as `bash`, `ps`, `df`, `free`, `ip`, `ss`, `tar`, `sha256sum`, `journalctl`, and `systemctl`. Missing optional tools are reported without stopping the application.

## Safety

- The toolkit is read-only by default.
- Process termination requires PID validation and confirmation and uses `SIGTERM`.
- Restoration requires a new or empty target directory and confirmation.
- Cron changes show a proposed entry and affect only lines labeled `# LSAST`.
- Some firewall and journal data require appropriate system privileges.

## Configuration

Edit `config/settings.conf` to change warning thresholds, network targets, log timeframe, and security scan paths.

## Suggested demonstration

1. Run system monitoring and explain thresholds.
2. Run network diagnostics and inspect listening ports.
3. Display top processes; inspect a harmless PID.
4. Run security audit and discuss firewall and permissions.
5. Create and verify a backup of a test directory.
6. Analyze logs and generate a full report.
7. Show the scheduled-report cron preview.
