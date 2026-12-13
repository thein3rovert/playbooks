---
id: PLB-013
title: Centralize service credentials in self-hosted Vault KV
status: To Do
assignee: []
created_date: '2026-10-23 19:57'
updated_date: '2026-10-23 19:59'
labels: []
dependencies: []
ordinal: 13000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Move service credentials (Tailscale API token, GCP rotation SA key, similar) out of Kestra KV and Ansible Vault into Vault KV on srv-prod-01, fetched at runtime with short-lived tokens. Bootstrap-only secrets stay in Ansible Vault.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each in-scope credential exists in Vault KV with no plaintext in repo, Kestra KV, or logs
- [ ] #2 Rotation job, Kestra flows, and Ansible each retrieve their credential from Vault at runtime
- [ ] #3 Bootstrap still works from Ansible Vault alone; Vault outage runbook documents fallback
- [ ] #4 Old copies removed from Kestra KV and Ansible Vault after cutover verified
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
KV layout on srv-prod-01 secret/: proxmox, s3, ssh (no service-creds area yet). Write plan: vault kv put secret/tailscale (api_token, reusable key ref) + secret/gcp (rotation SA key) via env-passed values. BLOCKED on values: fresh Tailscale API token (console mint, old dies today) and new GCP SA key (console create). Temp root token revoked after mapping.
<!-- SECTION:NOTES:END -->
