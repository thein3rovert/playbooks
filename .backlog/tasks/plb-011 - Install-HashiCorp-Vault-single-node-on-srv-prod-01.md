---
id: PLB-011
title: Install HashiCorp Vault single-node on srv-prod-01
status: Done
assignee: []
created_date: '2026-10-20 22:10'
updated_date: '2026-10-20 23:30'
labels: []
dependencies: []
ordinal: 11000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Extend security/vault with idempotent install state reusable for future dedicated Vault VM. Single-node Raft, Tailscale TLS, Shamir unseal.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Vault installs idempotently via enabled_roles without breaking existing access
- [x] #2 Config templated with raft storage, no plaintext secrets in repo
- [x] #3 Service enabled + healthy, unseal documented, reruns are no-ops
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Vault 1.21.4 installed on srv-prod-01, healthy but uninitialized. Homelab Vault on becca is live/unsealed with data; migration deferred pending snapshot/restore plan. Secret rotation pending (values appeared in session output).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Vault 1.21.4 single-node Raft installed on srv-prod-01 via security/vault install state. Verified: service enabled + healthy, config templated, rerun no-ops (ok=13 changed=0), no plaintext secrets.
<!-- SECTION:FINAL_SUMMARY:END -->
