---
id: PLB-010
title: Reusable cloud VM baseline via site.yml
status: In Progress
assignee:
  - '@AI'
created_date: '2026-10-20 21:30'
updated_date: '2026-10-20 21:35'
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
- [ ] #1 No duplicate flat roles/bootstrap structure; roles use domain layout + flat names
- [ ] #2 bootstrap + user reused, common + hardening are idempotent state roles with defaults
- [ ] #3 site.yml converges via enabled_roles; no per-role wrapper playbook
- [ ] #4 srv-prod-01 declared without plaintext secrets; existing access preserved
- [ ] #5 syntax-check + lint pass with exceptions documented
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Reuse base/bootstrap + base/user, add base/common + security/hardening as state roles 2. Wire site.yml via enabled_roles, add srv-prod-01 host_vars + production entry 3. Validate syntax + inventory + tags
<!-- SECTION:PLAN:END -->
