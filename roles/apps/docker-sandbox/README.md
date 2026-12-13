# docker-sandbox

> **SUPERSEDED by docker-sbx CLI (Docker Sandboxes)** — host Docker was removed
> from nightblood (VMID 105) in Dec 2026; this role is retained for reference
> and is no longer applied there. Do not re-apply without review.

State role: installs Docker Engine on Ubuntu sandbox hosts via the official apt
repository, configures the daemon for log rotation + live-restore, grants an
admin user membership in the `docker` group, and schedules a weekly
`docker system prune`.

## Variables

All tunables live in `defaults/main.yml`. Override in `inventory/host_vars/`:

- `docker_sandbox_admin_user` — user granted docker group membership (default `thein3rovert`)
- `docker_sandbox_arch` — apt repo architecture (default `amd64`)
- `docker_sandbox_log_max_size` / `docker_sandbox_log_max_file` — json-file rotation
- `docker_sandbox_live_restore` — keep containers running across daemon restarts
- `docker_sandbox_prune_enabled` / `docker_sandbox_prune_oncalendar` — prune timer toggle + schedule

## Tags

`docker-sandbox`, `apps`.
