# infra-sbx-agent template — network policy design (DRAFT, for Samad's review)

Goal: sandboxes get ONLY what the toolchain needs. Everything else denied.
Current global policy is `balanced` (set earlier via `sbx policy init balanced`).
This template uses a **sandbox-scoped** policy named `infra-sbx-agent` instead —
verify exact CLI at build time (`sbx policy --help`); if this sbx version only
supports global policies, STOP and escalate (do not fall back to allow-all).

## Inherited kit defaults (preserve, do not widen)
The opencode kit already allows its provider endpoints. Keep them as-is.
Observed in sandbox env: egress proxy `gateway.docker.internal:3128`,
`MCP_GATEWAY_URL=http://mcp-gateway.docker.internal/mcp`.
Provider: opencode-go → allow `opencode.ai` (+ kit defaults).

## Additional allow-list (ONLY these)
| Domain | For |
|---|---|
| registry.npmjs.org, registry.yarnpkg.com | npm |
| pypi.org, files.pythonhosted.org | pip / ansible-core |
| proxy.golang.org, sum.golang.org, dl.google.com | Go modules |
| releases.hashicorp.com, checkpoint-api.hashicorp.com | Terraform (+ version check) |
| github.com, raw.githubusercontent.com, objects.githubusercontent.com, codeload.github.com | gh, tofu/helm tarballs, git |
| dl.k8s.io, storage.googleapis.com | kubectl |
| get.helm.sh | Helm installer |
| registry.hub.docker.com, auth.docker.io, production.cloudflare.docker.com | Docker Hub pulls |
| deb.debian.org, security.debian.org | apt inside sandbox |

## Explicitly NOT allowed
- example.com and general web (spot-check must FAIL)
- cloud metadata endpoints (169.254.169.254)
- anything not in the tables above

## Commands (verify flags at build time)
```bash
sbx policy create infra-sbx-agent            # or equivalent - check --help
sbx policy allow network "registry.npmjs.org:443,registry.yarnpkg.com:443"  # shape TBD by CLI
# ...repeat per domain group...
sbx run --policy infra-sbx-agent -t infra-sbx-agent:v1 opencode <path>
```

## Secrets
Never bake API keys into the template (saved snapshots embed filesystem
secrets). Use `sbx secret set` — the proxy injects at runtime.
