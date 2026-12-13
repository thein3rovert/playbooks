# ROLES.md — Governance Standard

How roles and playbooks are structured, named, and added in this project.
Agent-facing summary lives in `AGENTS.md`; this is the full reference.

## Architecture: two playbook layers over a role library

- **State layer** — `playbooks/site.yml`: converges hosts to their declared config.
  Hosts opt into roles via `enabled_roles` (defined in `inventory/production.yml`
  and `inventory/dev.yml` YAML anchors). No host-specific logic lives here.
  Used for bootstrapping and periodic config runs.
- **Operations layer** — `playbooks/<use-case>.yml`: thin, named entrypoints
  (~10 lines: hosts, `import_role`, tags, `vars_files`). One per use-case.
  This is what the orchestrator (kestra) invokes — never `site.yml --tags`.
  Exit code = job success. `postgres-backup-sync.yml` is the reference example.
- **Role library** — `roles/<domain>/<role>`: reusable configuration units.

**Rules of thumb:** a playbook with more than ~20 lines of tasks wants to be a
role. A role that knows about specific hosts wants that knowledge in
`host_vars` / inventory. Playbooks never live inside `roles/`.

## Two kinds of roles — pick the right lane

| Kind | Describes | Opt-in | Entry point | Own playbook? |
| --- | --- | --- | --- | --- |
| **State role** (most) | host configuration (`user`, `nix`, `tailscale`) | `enabled_roles` | `site.yml` (`--tags` / justfile for ad-hoc) | No |
| **Operation role** | a job, not a state (`sync-sources`, `postgres-gcs-backup`) | never in `enabled_roles` | its use-case playbook in `playbooks/` | Yes — its only entrypoint |

Do NOT create per-role playbook wrappers for state roles — `site.yml --tags <role>`
and the justfile already cover ad-hoc runs.

> Known exception: `postgres-gcs-backup` currently sits in both lanes (in the
> `all_general_roles` anchor and via `playbooks/postgres-backup-sync.yml`) because
> the kestra flow invokes it through `site.yml`. Resolve to the operations lane
> when the failing kestra workflow is fixed (PLB-005).

## Role domains

| Domain | Roles |
| --- | --- |
| `base` | bootstrap, common, user, nix, systemd, ping |
| `networking` | tailscale |
| `storage` | nfs-server, longhorn |
| `backup` | backup, postgres-gcs-backup, sync-sources |
| `observability` | prometheus, k3s-inventory |
| `apps` | kestra, linkding, github-runner, docker-sandbox |
| `kubernetes` | argocd, k8s-prereqs |
| `security` | vault, hardening |

`ansible.cfg` `roles_path` lists every domain directory, so roles are always
referenced by **flat name** — `import_role: name=nfs-server`, never a path.
Adding a domain = new dir under `roles/` + `roles_path` entry + update this
table and the README domain map.

## Role anatomy

```
roles/<domain>/<role-name>/
├── tasks/main.yml        # required — the role's task flow
├── defaults/main.yml     # ALL tunables, with sane defaults (no hardcoded values in tasks)
├── handlers/main.yml     # service restarts, notified only on change
├── templates/            # (optional) jinja templates
├── files/                # (optional) static files
└── README.md             # (optional) purpose + variables + usage
```

- `vars/` inside a role only for computed/internal values — anything a user
  might tune belongs in `defaults/`
- Idempotent by default: re-runs are no-ops when nothing changed
- Handlers for restarts — never unconditional restart tasks

## Naming conventions

**Roles — name the thing** (answers "what is this?"):
- kebab-case, never underscores; singular (`user`, not `users`)
- State roles: noun / noun-phrase — `nfs-server`, `tailscale`, `github-runner`
- Operation roles: verb-noun — `sync-sources`, `backup-postgres`, `rotate-keys`
- No domain prefix in the name — the domain dir carries it
  (`roles/backup/sync-sources`, not `backup-sync-sources`)
- **Names are frozen** once referenced in `enabled_roles` or by the orchestrator

**Playbooks — name the job** (answers "what does this do?"):
- kebab-case, `.yml`
- verb-noun for the use-case: `sync-sources.yml`, `postgres-backup-sync.yml`
- Never named after a role — if the names would be identical, the playbook
  shouldn't exist
- `site.yml` is the one exception (conventional state entrypoint)

## Tags

Every role is tagged with:
1. its own name (`nfs-server`)
2. its domain (`storage`)

Run one role: `--tags nfs-server`. Run a whole domain: `--tags storage`.

## Secrets policy

- Secrets live in `vars/vault.yml` (ansible-vault) or env lookups
- Never inline in roles or playbooks
- Never committed in plain text
- Vault password via `~/.config/ansible/vault-password` or
  `ANSIBLE_VAULT_PASSWORD_FILE` (CI)

## New role checklist

1. Pick the lane: state role or operation role (table above)
2. Pick the domain (or create one: dir + `roles_path` + update tables)
3. Create `roles/<domain>/<name>/` with the anatomy above
4. Tag tasks with role name + domain
5. State role → add `import_role` block to `playbooks/site.yml` + document in
   the inventory `enabled_roles` anchors; Operation role → create
   `playbooks/<use-case>.yml`
6. Verify: `just syntax` and `ansible-playbook ... --check` against a dev host
7. Update the domain tables here and in `README.md`

## Non-production material

Learning exercises, course manifests, experiments → `archive/`, never the main
tree (the k8s course lives at `archive/kubernetes/`).
