# infra-sbx-agent — sandbox template (DRAFT — review before building)

Personal OpenCode sandbox template for the **nightblood** sbx host.
Extends Docker's official `opencode-docker` base with Sam's fleet toolchain
and a tight, allow-list-only network policy.

## What's in it
Base (already in `docker/sandbox-templates:opencode-docker`, Debian 13):
opencode v2.5.1 · git · inner Docker daemon · ripgrep · jq · gh · tmux · make

Added by this template (see `Dockerfile`):
just · node+npm · python3+pip+venv · go · fd · yq · vim · sqlite3 ·
build-essential · terraform · tofu · kubectl · helm · ansible-core (venv)

## Network policy
Sandbox-scoped `infra-sbx-agent` policy — allow-list only (npm/pypi/go/
terraform/github/k8s/helm/dockerhub/debian + kit defaults). Everything
else denied. Design: `policy.md`. **Global `balanced` policy is NOT modified.**

## Build & test
```bash
./build.sh    # docker build -> save tar -> sbx template load -> smoke run
```
Build host needs Docker. Nightblood host Docker was purged, so either build
on nixos (if docker present) or inside the builder sandbox, then
`sbx template load`. `build.sh` documents the flow; review `policy.md`
first — if the build's downloads get blocked by policy, fix the allow-list,
never switch to allow-all.

## Usage
```bash
sbx run --policy infra-sbx-agent -t infra-sbx-agent:v1 opencode ~/Documents/project/<x>
# or via sbx-task wrapper on nightblood (pass --template/-t through)
```

## Status
DRAFT created 13 Dec 2026 for Samad's review. Not built, not committed.
Template tag: `infra-sbx-agent:v1`. Bump the tag on every rebuild.
