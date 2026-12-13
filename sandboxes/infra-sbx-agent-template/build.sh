#!/usr/bin/env bash
# Build infra-sbx-agent template and load it into nightblood's sbx runtime.
# Run on a host WITH Docker (nixos host docker or the builder sandbox).
set -euo pipefail

IMG="infra-sbx-agent:v2"
TAR="/tmp/infra-sbx-agent.tar"
NIGHTBLOOD="thein3rovert@100.84.135.1" # tailnet; LAN 192.168.0.105 also works
KEY="$HOME/.ssh/id_ed25519"

echo "== build =="
# podman on nixos (no docker binary). Default OCI manifest + save --format docker-archive
# is the proven path (v1 loaded fine); --format docker builds produce truncated tars - do not use.
podman build -t "$IMG" .

echo "== export =="
# rm first: podman save refuses to overwrite an existing tar
# ("docker-archive doesn't support modifying existing images" - it means the FILE)
rm -f "$TAR"
podman save --format docker-archive "$IMG" -o "$TAR"

echo "== copy to nightblood + load into sbx runtime =="
scp -i "$KEY" "$TAR" "$NIGHTBLOOD:/tmp/infra-sbx-agent.tar"
ssh -i "$KEY" "$NIGHTBLOOD" "sbx template load /tmp/infra-sbx-agent.tar && sbx template ls"

echo "== test run (creates + removes a throwaway sandbox) =="
ssh -i "$KEY" "$NIGHTBLOOD" '
  mkdir -p ~/sbx-tpl-smoke
  sbx create --name tpl-test --pull never -t localhost/infra-sbx-agent:v2 opencode ~/sbx-tpl-smoke
  sbx exec tpl-test bash -c "
    opencode --version; just --version; node --version; python3 --version
    fd --version; yq --version; sqlite3 --version
    curl -sI https://registry.npmjs.org | head -1
    curl -sI https://pypi.org | head -1
    curl -sI https://example.com | head -1
  "
  sbx stop tpl-test; sbx rm --force tpl-test
'
echo "done. network spot-checks: npmjs+pypi should succeed, example.com should be BLOCKED by infra-sbx-agent policy."
