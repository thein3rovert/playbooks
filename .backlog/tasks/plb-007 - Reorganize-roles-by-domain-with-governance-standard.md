---
id: PLB-007
title: Reorganize roles by domain with governance standard
status: Done
assignee:
  - thein3rovert
created_date: '2026-09-09 16:24'
updated_date: '2026-09-09 16:52'
labels: []
dependencies: []
priority: high
type: task
ordinal: 7000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Restructure the flat roles/ directory into domain-based subdirectories for navigability, fix layering violations (playbook inside roles/, site.yml at root, k8s course manifests mixed in), and add a ROLES.md governance standard.

CURRENT ISSUES:
- 18 roles in one flat pile mixing domains (ping next to argocd next to nfs-server)
- roles/github-runner/github-runner.yml is a PLAYBOOK living inside the roles dir
- site.yml at repo root while playbooks/ has one file - entrypoints scattered
- kubernetes/ contains learning-course manifests unrelated to production automation
- No written standard for role anatomy, naming, or tags

TARGET: domain-based role dirs + roles_path so role names stay flat and site.yml/orchestrator keep working unchanged.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 roles/ reorganized into domain subdirectories (base, networking, storage, backup, observability, apps, kubernetes, security)
- [ ] #2 ansible.cfg roles_path lists all domain dirs and ansible resolves every role by flat name
- [ ] #3 site.yml and all playbooks run successfully after the move (no broken references, vars_files paths fixed)
- [ ] #4 The stray playbook (roles/github-runner/github-runner.yml) moved to playbooks/ and converted to import_role
- [ ] #5 site.yml relocated to playbooks/ with all paths updated
- [ ] #6 kubernetes course manifests moved out of the production tree (archive/ or separate location)
- [ ] #7 ROLES.md governance standard written: domains, role anatomy, naming, tags, idempotency, secrets policy, new-role checklist
- [ ] #8 enabled_roles host_vars updated if any role names changed (names should stay flat so ideally unchanged)
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
# Re-org Plan: Domain-based roles + governance

## Domain mapping (18 existing roles)
| Domain | Roles |
|---|---|
| base | bootstrap, user, nix, systemd, ping |
| networking | tailscale |
| storage | nfs-server, longhorn |
| backup | backup, postgres-gcs-backup, sync-sources (new, for HML-037 nixos-config work) |
| observability | prometheus, k3s-inventory |
| apps | kestra, linkding, github-runner |
| kubernetes | argocd, k8s-prereqs |
| security | vault |

## Steps
1. **Move roles into domain dirs** (git mv to preserve history): roles/base/bootstrap, roles/storage/nfs-server, etc.
2. **ansible.cfg**: set roles_path to colon-separated domain dirs (roles/base:roles/networking:roles/storage:roles/backup:roles/observability:roles/apps:roles/kubernetes:roles/security) — role names stay flat so site.yml, import_role references, and enabled_roles host_vars need NO changes
3. **Relocate entrypoints**: git mv site.yml playbooks/site.yml (fix vars_files relative paths); move the playbook out of roles/github-runner/github-runner.yml into playbooks/github-runner.yml rewritten to import_role
4. **Move kubernetes/ course manifests** to archive/ (or separate learning repo) — keep production tree clean
5. **Write ROLES.md governance standard**: domain map, role anatomy (tasks/main.yml required, tunables in defaults/main.yml, handlers for restarts, no vars/ unless computed), naming (lowercase-hyphenated), tags (role-name + domain tag), idempotency requirement, secrets only via vault/env, new-role checklist (pick domain -> create role -> site.yml entry -> enabled_roles in host_vars -> ROLES.md domain map)
6. **Verify**: ansible-inventory resolves; site.yml check-mode dry run (ansible-playbook --check) against localhost/dev passes; orchestrator-facing commands unchanged

## Constraints
- Role NAMES must not change (enabled_roles in host_vars and orchestrator references depend on them)
- Keep git history via git mv
- New sync-sources role (HML-037, nixos-config repo backlog) will be authored directly in roles/backup/ after this re-org lands

## Addendum (2026-09-09): Operations playbook convention + docs

The re-org now also establishes the two-layer playbook pattern:
- **State layer**: playbooks/site.yml (convergence via enabled_roles) — moved from root
- **Operations layer**: playbooks/<use-case>.yml — thin ~10-line import_role entrypoints, ONE per use-case; these are what kestra/the orchestrator invokes (never site.yml --tags)
- postgres-backup-sync.yml is the reference example; github-runner playbook (rescued from roles/) gets converted to the same pattern

DOCS (already done 2026-09-09, ahead of execution):
- README.md: added Architecture (state vs operations) section, target directory tree with domain map, domain-table Available Roles
- AGENTS.md: added Project Conventions for Agents — where new work goes table, role domains, role anatomy standard, 5 hard rules, note that new work follows the standard immediately (pre-PLB-007 execution)
- ROLES.md still to be written during execution (full governance standard)

New roles/playbooks created from now on MUST follow the standard immediately (per AGENTS.md), even before the flat->domain migration executes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
## Execution log (2026-09-09)

DONE:
- All 18 roles git-mv'd into 8 domain dirs (roles/backup collision solved via temp-dir shuffle; git history preserved)
- ansible.cfg: roles_path = roles/base:roles/networking:roles/storage:roles/backup:roles/observability:roles/apps:roles/kubernetes:roles/security
- site.yml -> playbooks/site.yml (vars_files fixed to ../vars/vault.yml, 3 occurrences); vault-manage.yml -> playbooks/vault-manage.yml; roles/github-runner/github-runner.yml -> playbooks/github-runner.yml (vars_files fixed, already import_role pattern)
- kubernetes/ -> archive/kubernetes/
- justfile: all site.yml/vault-manage.yml/kubernetes paths updated; 'just list' now finds roles across domain dirs
- Doc path refs updated across README.md, inventory/README.md, VAULT-RECOVERY.md, and all role READMEs/defaults (roles had moved, second sed pass caught them)
- kestra flows updated in nixos-config repo: postgres-backup-gcs-sync.yml + k3s-cluster-inventory.yml now call playbooks/site.yml (flows need re-sync to kestra instance - user/orchestrator action)
- ROLES.md governance standard written at project root (domains, anatomy, naming, tags, two-lane roles table, new-role checklist, secrets policy)

VERIFIED:
- ansible-playbook --syntax-check passes for all 4 playbooks (proves import_role resolution through roles_path)
- --list-tags resolves every role tag in both plays
- just syntax + just list work with new paths
- Check-mode run against localhost inventory executed to the connection stage (all parsing/role resolution successful; stopped at SSH auth - expected, no host credentials)

DEFERRED (to PLB-005): postgres-gcs-backup stays dual-lane (site.yml anchor + dedicated playbook) because the failing kestra flow invokes it via site.yml; resolving to operations lane happens with the PLB-005 fix.

NOTE: inventory/production.yml, inventory/host_vars/nightblood.yml, site.yml had uncommitted in-flight changes from before this task - worked on top of them, nothing reverted.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
## Reorganize roles by domain with governance standard

Reorganized the flat 18-role layout into 8 domain directories (base, networking, storage, backup, observability, apps, kubernetes, security) via git mv (history preserved). ansible.cfg roles_path lists all domains so roles are referenced by flat name only - site.yml, import_role, enabled_roles, and the justfile needed zero semantic changes.

Layering fixed: site.yml and vault-manage.yml relocated to playbooks/ with vars_files paths corrected; the playbook that was hiding inside roles/github-runner/ rescued to playbooks/; k8s course manifests moved to archive/. Established the two-layer architecture (site.yml = state convergence via enabled_roles; playbooks/<use-case>.yml = thin operations entrypoints for the orchestrator) - postgres-backup-sync.yml is the reference example.

Governance: ROLES.md written (domains, role anatomy, naming conventions, tags, state-vs-operation role lanes, new-role checklist, secrets policy); AGENTS.md carries the agent-facing conventions; README.md documents the architecture and domain table.

Verification: all 4 playbooks pass --syntax-check (proves import_role resolution through roles_path), --list-tags resolves every role, just syntax/just list work, and a check-mode run executed to the connection stage.

Follow-ups: kestra flows in the nixos-config repo now point at playbooks/site.yml and need re-sync to the kestra instance; postgres-gcs-backup dual-lane resolution deferred to PLB-005.
<!-- SECTION:FINAL_SUMMARY:END -->
