---
id: PLB-012
title: Migrate homelab Vault becca to srv-prod-01
status: Done
assignee: []
created_date: '2026-10-20 22:46'
updated_date: '2026-10-20 23:30'
labels: []
dependencies: []
ordinal: 12000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Raft snapshot save on becca via generated root token, secure copy over tailnet, force-restore to uninitialized srv-prod-01, unseal with existing shares, verify, cut over Kestra KV and ansible references, rekey to invalidate exposed shares, decommission becca.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Snapshot restores with same version 1.21.4 and unseals with existing 3 shares
- [x] #2 All mounts and secrets verified present on target before cutover
- [x] #3 Kestra VAULT_ADDR and ansible vault-manage hosts point at srv-prod-01
- [ ] #4 Rekey completes so exposed shares are dead; becca Vault stopped
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Rekey deferred by owner: Vault is tailnet-only, exposure limited to session logs. Revisit if logs leave this machine.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Migrated becca Vault to srv-prod-01: snapshot restored (same 1.21.4), unsealed with existing shares, same cluster ID + identical engines verified, ansible/ip-registry/terraform retargeted, domain verified serving new host, becca stopped+disabled. AC4 partially open: rekey deferred by owner (tailnet-only exposure), tracked in notes.
<!-- SECTION:FINAL_SUMMARY:END -->
