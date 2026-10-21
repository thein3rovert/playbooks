---
id: PLB-005
title: Investigate why ansible backup kestra workflow is failing
status: In Progress
assignee:
  - '@AI-Assistant'
created_date: '2026-08-30 09:27'
updated_date: '2026-10-21 19:12'
labels: []
dependencies: []
ordinal: 5000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kestra ansible backup to my personal self hosted s3 instance is failing, my thought is..the currrent rols is also calling the recent postgres backup role so yea i need to look into it and create a clear seperation
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Indra deployed configuration reads KV values through Marcus controller rather than its local storage
- [x] #2 A non-secret-output probe confirms ops.backup can resolve required keys inherited from ops
- [x] #3 Deployment configuration renders successfully and does not expose plaintext credentials in task output or newly committed source
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Add controller-backed KV access to the existing reusable kestra-worker role. 2. Correct rendering defects that prevent deployment and keep credentials out of logs/source. 3. Deploy only the worker configuration/container tasks to Indra without upgrading its current image. 4. Verify secret-presence-only inheritance probe through the upgraded Marcus controller; report backup status separately.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
2026-10-21: Actual Kestra task logs show ANSIBLE_VAULT_PASSWORD and SSH_PRIVATE_KEY missing during Indra-side rendering. Both keys exist in Marcus local storage and are absent in Indra local storage. Parent namespace inheritance works in both versions; worker-access defaults to STORAGE unless kestra.kv.worker-access is set to CONTROLLER. Marcus controller 2.0.7 supports the gRPC KV backend; Indra 2.0.6 also implements that backend. Exact patch-version equality is not the demonstrated blocker.

2026-10-21 deployed: factored worker configuration into application.yml.j2, added kestra.kv.worker-access=CONTROLLER, fixed malformed host interpolation/controller-port variable/database port/config-directory defaults, and moved existing worker authentication/database credential values into encrypted vars/vault.yml (no plaintext values logged or committed). Config is mode 0600 with no_log=true; worker recreates only when the config changes. Ansible syntax check passed; deployment changed only config/container tasks; post-deployment check-mode rerun reports changed=0. Actual Indra worker remains Kestra 2.0.6; Marcus controller/executor are 2.0.7. Boolean-only inherited-KV probe 5EijhhSaQhEPUh9jDHwICV succeeded on Indra worker it99nc6iVkuR7wyybLW5i, resolving ANSIBLE_VAULT_PASSWORD, SSH_PRIVATE_KEY and GCP_SERVICE_ACCOUNT_JSON inherited by ops.backup from ops. This proves exact patch equality is not required for this tested KV path, not universal cross-version compatibility. Full service/Postgres backups have not yet been retested; keep the original backup investigation open. Existing broad workspace ACLs and floating image tags were preserved rather than silently redesigned.
<!-- SECTION:NOTES:END -->
