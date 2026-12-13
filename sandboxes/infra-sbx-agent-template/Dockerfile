# infra-sbx-agent — personal OpenCode sandbox template for nightblood (sbx host)
# Base: Docker's official opencode-docker variant (Debian 13 hardened image,
# opencode v2.5.1, git, inner Docker daemon, rg/jq/gh/tmux preinstalled).
# Adds Sam's fleet toolchain. Build on a host WITH Docker, then load:
#   sbx template load <tar>   (see build.sh)
FROM docker.io/docker/sandbox-templates:opencode-docker

USER root

# --- apt toolchain -----------------------------------------------------------
# just (workflow), node/npm (JS), python3+pip (glue), go, fd/yq/vim/sqlite3,
# build-essential (gcc/make for native builds).
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      just \
      nodejs npm \
      python3 python3-pip python3-venv \
      golang-go \
      fd-find yq vim sqlite3 \
      build-essential \
      ca-certificates curl wget gnupg unzip \
 && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
 && rm -rf /var/lib/apt/lists/*

# --- tarball tools (official releases, root-owned, on PATH) ------------------
# Versions pinned loosely (*.x) - bump deliberately, rebuild template.
RUN set -eu; \
    mkdir -p /tmp/tools; cd /tmp/tools; \
    \
    # Terraform (HashiCorp releases)
    TF=$(curl -fsSL https://checkpoint-api.hashicorp.com/v1/check/terraform | sed -n 's/.*"current_version":"\([^"]*\)".*/\1/p'); \
    curl -fsSL -o tf.zip "https://releases.hashicorp.com/terraform/${TF}/terraform_${TF}_linux_amd64.zip" \
    && unzip -q tf.zip terraform -d /usr/local/bin \
    \
    # OpenTofu (GitHub releases)
    && TO=$(curl -fsSL https://api.github.com/repos/opentofu/opentofu/releases/latest | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -1) \
    && curl -fsSL -o tofu.tar.gz "https://github.com/opentofu/opentofu/releases/download/${TO}/tofu_${TO#v}_linux_amd64.tar.gz" \
    && mkdir -p /tmp/tofu-x && tar -xzf tofu.tar.gz -C /tmp/tofu-x && install -m 0755 /tmp/tofu-x/tofu /usr/local/bin/tofu && rm -rf /tmp/tofu-x \
    \
    # kubectl (dl.k8s.io stable)
    && curl -fsSL -o /usr/local/bin/kubectl "https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" \
    && chmod +x /usr/local/bin/kubectl \
    \
    # Helm (get.helm.sh)
    && curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash \
    \
    && rm -rf /tmp/tools

# --- Ansible (isolated venv, symlinked binaries) ----------------------------
# Debian 13: externally-managed env, so no system pip installs.
RUN python3 -m venv /opt/ansible \
 && /opt/ansible/bin/pip install --no-cache-dir --upgrade pip \
 && /opt/ansible/bin/pip install --no-cache-dir ansible-core \
 && for b in ansible ansible-playbook ansible-vault ansible-galaxy; do \
      ln -sf "/opt/ansible/bin/$b" "/usr/local/bin/$b"; \
    done

# --- smoke checks in-build (fail the build early if a tool is broken) -------
RUN opencode --version \
 && just --version \
 && node --version \
 && python3 --version \
 && go version \
 && terraform --version \
 && tofu --version \
 && kubectl version --client \
 && helm version --short \
 && ansible --version > /tmp/ansver.txt 2>&1 && head -1 /tmp/ansver.txt \
 && fd --version \
 && yq --version \
 && sqlite3 --version

USER agent
