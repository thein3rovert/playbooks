# Common role

Shared Linux baseline. Safe to rerun.

Does:
- Sets timezone (`common_timezone`, default `Europe/London`).
- Installs base packages from `common_packages` + `common_packages_extra`.
- Sets hostname only when `common_set_hostname: true` + `common_hostname` set.

Does not:
- Manage users/keys/sudo (see `user`).
- Touch sshd hardening, firewall, auto-updates (see `hardening`).
- Hold app config (Vault storage, Docker, Kestra ports).

Requirements: `community.general` collection for `community.general.timezone`.
