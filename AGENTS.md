
<!-- BACKLOG.MD GUIDELINES START -->
<!-- backlog.md-instructions-version: 1.48.0 -->
<CRITICAL_INSTRUCTION>

## Backlog.md Workflow

This project uses Backlog.md for task and project management.

**For every user request in this project, run `backlog instructions overview` before answering or taking action.**

Use the overview to decide whether to search, read, create, or update Backlog tasks.

Before task lifecycle actions, read the matching detailed guide:
- `backlog instructions task-creation` before creating or splitting tasks
- `backlog instructions task-execution` before planning, changing status or assignee, adding a plan or implementation notes, or implementing task work
- `backlog instructions task-finalization` before checking acceptance criteria, writing final summaries, or moving tasks to terminal statuses

Use `backlog <command> --help` before running unfamiliar commands. Help shows options, fields, and examples.

Do not edit Backlog task, draft, document, decision, or milestone markdown files directly. Use the `backlog` CLI so metadata, relationships, and history stay consistent.

</CRITICAL_INSTRUCTION>
<!-- BACKLOG.MD GUIDELINES END -->

# Project Conventions for Agents

## Architecture: two playbook layers over a role library

- **State layer** — `playbooks/site.yml`: converges hosts to declared config via per-host `enabled_roles` (in `inventory/host_vars/`). No host-specific logic here. Used for bootstrap/periodic config runs.
- **Operations layer** — `playbooks/<use-case>.yml`: thin named entrypoints (~10 lines: hosts, `import_role`, tags, vars_files). ONE per use-case. This is what the orchestrator (kestra) invokes — never `site.yml --tags`. Exit code = job success.
- **Role library** — `roles/<domain>/<role>`: reusable configuration units. Fat roles, thin playbooks.

## Where new work goes

| You are adding... | It goes in... |
| --- | --- |
| A configuration capability | `roles/<domain>/<role-name>/` |
| An orchestrator job / one-shot action | `playbooks/<use-case>.yml` importing the role |
| Host-specific values | `inventory/host_vars/<host>/` (incl. `enabled_roles`) |
| Secrets | `vars/vault.yml` or env lookups — never inline in roles/playbooks |
| Learning / non-production material | `archive/` — never the main tree |

## Two kinds of roles — pick the right lane

- **State roles** (most roles: `user`, `nix`, `tailscale`, ...) — describe host configuration. Opted into via `enabled_roles` in host_vars, run through `site.yml` (or `--tags` / justfile for ad-hoc). **No playbook of their own.**
- **Operation roles** (`sync-sources`, `postgres-gcs-backup`, ...) — describe a *job*, not a host state. **Never listed in `enabled_roles`, never run via site.yml.** Their only entrypoint is their use-case playbook in `playbooks/`, which the orchestrator invokes.

Do NOT create a per-role playbook wrapper for state roles — `site.yml --tags <role>` and the justfile already cover ad-hoc runs. An operations playbook exists per **use-case**, not per role.

## Naming conventions

**Roles — name the thing** (answers "what is this?"):
- kebab-case, never underscores; singular (`user`, not `users`)
- State roles: noun / noun-phrase — `nfs-server`, `tailscale`, `github-runner`
- Operation roles: verb-noun — `sync-sources`, `backup-postgres`, `rotate-keys`
- No domain prefix in the name — the domain dir carries it (`roles/backup/sync-sources`, not `backup-sync-sources`)
- Names are frozen once referenced in `enabled_roles` or by the orchestrator

**Playbooks — name the job** (answers "what does this do?"):
- kebab-case, `.yml`
- verb-noun for the use-case: `sync-sources.yml`, `postgres-backup-sync.yml`, `bootstrap-cluster.yml`
- Never named after a role — if a playbook's name equals its role's name, it is a pointless wrapper; name the job instead
- `site.yml` is the one exception: conventional state-layer entrypoint

Quick test: `nfs-server` (role) reads as a thing; `sync-sources.yml` (playbook) reads as an action. If both names would be identical, the playbook shouldn't exist.

## Role domains

`base` (bootstrap, user, nix, systemd, ping) · `networking` (tailscale) · `storage` (nfs-server, longhorn) · `backup` (backup, postgres-gcs-backup, sync-sources) · `observability` (prometheus, k3s-inventory) · `apps` (kestra, linkding, github-runner) · `kubernetes` (argocd, k8s-prereqs) · `security` (vault)

`ansible.cfg` `roles_path` lists every domain dir so roles are referenced by **flat name only** — never by path. A new domain = new dir + `roles_path` entry + update `ROLES.md` and README domain map.

## Role anatomy standard (governed by ROLES.md)

- `tasks/main.yml` required; `defaults/main.yml` for ALL tunables (no hardcoded values); `handlers/main.yml` for service restarts
- Idempotent — re-runs must be no-ops when nothing changed
- Tags: always `role-name` + domain tag
- Names: lowercase, hyphenated (e.g. `nfs-server`)
- **Role names never change once referenced in `enabled_roles` or by the orchestrator**
- Playbooks NEVER live inside `roles/`

## Hard rules

1. Never place a playbook in `roles/`
2. Never reference a role by path — flat name only (roles_path resolves domains)
3. Never commit secrets — vault or env lookups only
4. Never add host-specific knowledge to a role — that belongs in host_vars
5. New use-case playbook = thin `import_role` wrapper; if it grows logic, extract a role

The migration of the existing flat layout to this standard is tracked as **PLB-007**. All new work must follow this standard immediately, regardless of whether PLB-007 has executed yet.
