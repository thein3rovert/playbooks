# sync-sources

**Operation role (domain: backup)** — syncs backup sources from the nixos host
to the nightblood NFS staging area (`/srv/nfs/sources/`) that zerobyte (roan)
reads as its backup sources. Part of the unified backup architecture (HML-037
in the nixos-config backlog).

Not a host state — never listed in `enabled_roles`. Its only entrypoint is
`playbooks/sync-sources.yml`, invoked by the orchestrator (kestra).

## What it syncs

| Staging dest | Source (nixos host) |
| --- | --- |
| `/mnt/nightblood/sources/nixos-config/` | `~/nixos-config` |
| `/mnt/nightblood/sources/thein3rovert_vault/` | `~/Documents/project/thein3rovert_vault` |
| `/mnt/nightblood/sources/garage/` | `/var/storage/garage` |

Mirrored with `rsync -a --delete` (deletions in a source propagate to staging;
point-in-time history is zerobyte/restic's job).

## Safety guards

- Fails if the nightblood NFS mount is not active
- Fails if any source directory is missing or empty — `--delete` must never
  wipe staging because a source vanished

## Running as thein3rovert (no become)

The nightblood NFS export uses `root_squash`, so root writes would be squashed
to `nobody`. All sources are readable by `thein3rovert`, and staging is owned
by them, so the play connects without `become`.

## Variables (defaults/main.yml)

- `sync_sources_nfs_mount` — NFS mount to verify (`/mnt/nightblood`)
- `sync_sources_staging_root` — staging root (`/mnt/nightblood/sources`)
- `sync_sources_map` — name → source path mapping; add a source by adding an
  entry (dest is derived from the name)

## Usage

```bash
ansible-playbook -i inventory/localhost.yml playbooks/sync-sources.yml
just playbook sync-sources nixos_host
```
