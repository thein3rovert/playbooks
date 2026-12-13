---
id: PLB-014
title: >-
  Provision sbx Docker sandbox VM (VMID 105) via Ansible with ephemeral tailcat
  agent access
status: To Do
assignee: []
created_date: '2026-12-13 02:57'
labels: []
dependencies: []
references:
  - roles/apps/docker-sandbox/
  - inventory/host_vars/sbx.yml
ordinal: 14000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
sbx is the repurposed nightblood VM (Terraform done by user), Ubuntu 22.04, purpose Docker sandbox for ephemeral agent workloads. Ansible deliverables: new docker-sandbox role, tailscale role reuse, host_vars/inventory drafted by Hermes/OpenCode.

tailcat layer: per-task ephemeral `tailcat serve --ssh-authorized-keys` (and/or docker API forward) so agents get one-task access with no standing fleet credentials - ephemeral keys per run, address dies when task ends. Tailscale remains the permanent fleet access path (governance/ACL/MagicDNS); tailcat is only the ephemeral agent-access layer. Hosted DERP relay metadata caveat noted.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 ansible-playbook --syntax-check passes for site.yml with sbx limited
- [ ] #2 docker-sandbox role idempotent (second run no changes)
- [ ] #3 docker hello-world run + rm cleanup verified on sbx
- [ ] #4 tailscale up shows sbx online in tailnet
- [ ] #5 ephemeral tailcat SSH smoke test (connect, run id, disconnect, key dead)
- [ ] #6 docker prune timer active
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
tailcat binary is not vendored in this repo. Install method (nix/apt/go) to be decided at execution time - recorded here so it is explicit; the docker-sandbox role only provisions Docker Engine, not tailcat.
<!-- SECTION:NOTES:END -->
