# infra-sbx-agent — personal OpenCode sandbox template for nightblood (sbx host)
# Base: Docker's official opencode-docker variant (Debian 13 hardened image,
# opencode v2.5.1, git, inner Docker daemon, rg/jq/gh/tmux preinstalled).
# v2 (slim): essentials baked in; heavy toolchains (go, terraform, tofu,
# kubectl, helm, ansible, java) install ON DEMAND inside the sandbox.
# Build on a host WITH Docker, then load:
#   sbx template load <tar>   (see build.sh)
FROM docker.io/docker/sandbox-templates:opencode-docker

USER root

# --- apt toolchain -----------------------------------------------------------
# just (workflow), node/npm (JS), python3+pip (glue), fd/yq/vim/sqlite3.
# Heavy toolchains install on demand (see below).
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      just \
      nodejs npm \
      python3 python3-pip python3-venv \
      fd-find yq vim sqlite3 \
      ca-certificates curl wget gnupg unzip \
 && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
 && rm -rf /var/lib/apt/lists/*

# --- heavy infra tools: ON DEMAND (not baked in) -------------------------------
# terraform/tofu/kubectl/helm/ansible/go/java install inside the sandbox
# when a task needs them (apt/tarball/pip), under the sandbox network policy.
# See README "On-demand installs".

# --- smoke checks in-build (fail the build early if a tool is broken) -------
RUN opencode --version \
 && just --version \
 && node --version \
 && python3 --version \
 && fd --version \
 && yq --version \
 && sqlite3 --version

USER agent
