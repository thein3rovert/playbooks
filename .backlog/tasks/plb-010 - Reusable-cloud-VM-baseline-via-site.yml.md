---
id: PLB-010
title: Reusable cloud VM baseline via site.yml
status: Done
assignee:
  - '@AI'
created_date: '2026-10-20 21:30'
updated_date: '2026-10-20 23:30'
labels: []
dependencies: []
ordinal: 10000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Adapted from cloud-baseline plan to repo standards: reuse base/bootstrap + base/user, add base/common + security/hardening as state roles, wire via site.yml enabled_roles, add srv-prod-01 inventory without duplicating structure.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No duplicate flat roles/bootstrap structure; roles use domain layout + flat names
- [x] #2 bootstrap + user reused, common + hardening are idempotent state roles with defaults
- [x] #3 site.yml converges via enabled_roles; no per-role wrapper playbook
- [x] #4 srv-prod-01 declared without plaintext secrets; existing access preserved
- [x] #5 syntax-check + lint pass with exceptions documented
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Reuse base/bootstrap + base/user, add base/common + security/hardening as state roles 2. Wire site.yml via enabled_roles, add srv-prod-01 host_vars + production entry 3. Validate syntax + inventory + tags
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
srv-prod-01 converged: run1 created thein3rovert + SSH hardening, run2 idempotent ok=21 changed=0. ansible_user ubuntu->thein3rovert. Live IP via -e only.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Baseline via site.yml + enabled_roles: reused base/bootstrap + base/user, added base/common + security/hardening. Verified: prod+dev syntax-check pass, inventory parses, run1 converged (thein3rovert + SSH), run2 idempotent ok=21 changed=0. Lint unavailable (documented). No secrets in repo.
<!-- SECTION:FINAL_SUMMARY:END -->
