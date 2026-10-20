# Hardening role

Safe-by-default security baseline. All disruptive changes OFF unless enabled.

Does:
- Installs + enables `unattended-upgrades` on Debian when `hardening_unattended_upgrades_enabled: true` (default true).
- Optional SSH extra hardening only when `hardening_ssh_enabled: true` (default false), validated with `sshd -t`, via `Reload SSH` handler. Refuses when GCE OS Login detected and `hardening_preserve_gce_oslogin: true`.
- Optional UFW only when `hardening_firewall_enabled: true` (default false). Always allows `hardening_firewall_ssh_port` + `hardening_firewall_allow_ports` before enabling deny-by-default.

Does not:
- Replace `user` role SSH hardening (canonical). This role adds extras only.
- Assume UFW / OS Login / auth method present. Checks first, fails safe.
- Open app ports by itself — list them explicitly per host.

Recovery: SSH/firewall tasks validate before reload/enable. Test with `--check` + `--limit`, keep an active session open, verify a fresh SSH login before closing.
