---
id: PLB-011
title: 'Tailscale re-auth: reach expired nodes and keep their tailscale flags'
status: Done
assignee:
  - '@opencode'
created_date: '2026-12-25 10:50'
updated_date: '2026-12-25 11:25'
labels:
  - tailscale
  - key-rotation
dependencies: []
priority: high
type: bug
ordinal: 11000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
playbooks/key-rotation.yml re-auths nodes with 'tailscale up --authkey=KEY'. Every target sets non-default flags (--ssh --accept-routes --operator=root), so tailscale up refuses ('requires mentioning all non-default flags'). failed_when: false hides it, so re-auth has never worked. github-runner's key expired on 2026-11-13 (NeedsLogin), and the inventory reaches it on its Tailscale IP, which is dead exactly when re-auth is needed. github-runner is also being added to the Kestra rotation targets (infrastructure repo).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Re-auth passes the node's tailscale flags (rotation_reauth_up_flags, default --ssh --accept-routes --operator=root, overridable per host)
- [x] #2 github-runner inventory uses its LAN address 192.168.0.120 so it is reachable after its key expires
- [x] #3 A Kestra rotation run re-auths github-runner: it is Running on the tailnet with SSH and accept-routes restored and a new key expiry
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Probed every target's prefs (tailscale debug prefs): srv-prod-01, lincoln, raven, indra and octavia all have RunSSH, RouteAll and OperatorUser=root; github-runner had RunSSH and RouteAll. A probe with an invalid key on github-runner: 'tailscale up --authkey' fails the flag check without changing anything, but 'tailscale login --auth-key' reset its prefs to defaults (RunSSH/RouteAll false), so login is not a safe substitute. Re-auth restores the flags.
The default lives in the command via | default(...), not in play vars, because play vars outrank inventory host vars and would block per-host overrides.
Authorized the infra key (Vault secret/ssh infra-private-key-main) for root on github-runner. indra reaches 192.168.0.120:22 over the LAN.
Not done (out of scope, follow-up): the infra key is refused by root@indra (192.168.0.114) and root@octavia (192.168.0.113). For nodes still Running, tailscale up --authkey without --force-reauth does not renew the key, so 'nearing expiry' re-auth is effectively a no-op.

2026-12-25 follow-up (user: fix the remaining gaps):
- Authorized the Kestra infra key for root on indra (192.168.0.114) and octavia (192.168.0.113), alongside github-runner, by hand; no role manages root's authorized_keys (the user role manages a separate login user). All 6 targets accept it.
- Re-auth now records tailscale state, runs tailscale up detached with the flags (+ --force-reauth when Running), waits for the connection, then requires Running and a later KeyExpiry (registered as reauth_result for the digest). Verified the logic with a local run against octavia (LAN, threshold forced to 999): fetch OK, detached re-auth ran, node stayed Running with RunSSH/RouteAll/OperatorUser intact, and verify correctly returned rc=1 because tailscale reported 'invalid key: API key does not exist'.
- Root causes outside this repo (infrastructure repo): the rotation SA lacked secretAccessor (granted via Terraform); Secret Manager latest (v3, 2026-12-13) holds kWskEVAwNK11, which Tailscale no longer knows, pushed by Terraform from stale tfvars; rotate.py tracked the API token kaJKQey3 instead of the auth key. Fixed in infrastructure commits 2c2304e, 345713e, e75da3a.
- Local runs need PYTHONPATH pointing at a python env with google-cloud-secret-manager, because the nix ansible wrapper puts its own python3 first on PATH.

Verified 2026-12-25 11:24 UTC, Kestra execution 2PbxfyA7M50THKYDL7frGT (SUCCESS): github-runner reauth_needed=True, verify step state=Running after=2027-06-23T11:24:02Z rc=0. On the node: BackendState Running, KeyExpiry 2027-06-23, RunSSH/RouteAll true, OperatorUser root, same Tailscale IP 100.87.59.51 (no duplicate node). Other 5 targets healthy. Digest lists all six targets.
Getting there also needed (infrastructure repo): secretmanager.admin on tailscale-authkey for label/annotation writes (f04f52c; custom role not possible, Terraform identity can't manage roles), rotation state moved from labels to annotations because label values reject timestamps and mixed-case ids (0659a69), and pinned ed25519 host keys for the six targets in the flow (ca87041). Rotation created key kkoxfR3TXA21 (expires 2027-03-25).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Re-auth now passes each node's tailscale flags, forces re-auth on nodes that are still Running, runs detached and verifies Running plus a later KeyExpiry. github-runner is reached over LAN. Verified by a live Kestra run that brought the expired github-runner back (Running, key to 2027-06-23, SSH/accept-routes/operator restored, same IP).
<!-- SECTION:FINAL_SUMMARY:END -->
