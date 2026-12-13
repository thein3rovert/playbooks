# Ansible Playbook Runner
#
# Authentication: supply the Vault password with --ask-vault-pass or set
#                 ANSIBLE_VAULT_PASSWORD_FILE to a credential source outside
#                 this repository. Become password is stored in vars/vault.yml.
#
# Note: Host environment defaults to "production" unless specified
#       Use 'dev' as second parameter for dev hosts
#       Example: just run-host ping nixos-runner dev

# Show all commands
default:
    @just --list

# ==============================
#       PLAYBOOK EXECUTION
# ==============================

# Run all playbooks on production
[group('playbooks')]
all:
    ansible-playbook -i inventory/production.yml playbooks/site.yml

# Run all playbooks on dev
[group('playbooks')]
all-dev:
    ansible-playbook -i inventory/dev.yml playbooks/site.yml

# Run on specific host (default: production, specify 'dev' for dev hosts)
[group('playbooks')]
host hostname env="production":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/site.yml --limit {{ hostname }}

# Provision nightblood (VMID 105, renamed from sbx Dec 2026) — Docker sbx CLI
# sandbox host for ephemeral agents (PLB-014). Bootstrap as root is done; runs
# use ansible_user thein3rovert (see inventory/host_vars/nightblood.yml).
[group('playbooks')]
nightblood:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --limit nightblood

# Dry-run nightblood provisioning (no changes)
[group('dry-run')]
nightblood-dry:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --limit nightblood --check

# Start an ephemeral sbx sandbox task on nightblood via sbx-task wrapper (PLB-014).
# Example: just nightblood-task shell ~/my-project
[group('playbooks')]
nightblood-task agent path:
    ssh nightblood ~/.local/bin/sbx-task start {{ agent }} {{ path }}

# Stop an ephemeral sbx sandbox task on nightblood (t kills tailcat, removes sandbox + state).
[group('playbooks')]
nightblood-task-stop name:
    ssh nightblood ~/.local/bin/sbx-task stop {{ name }}

# ==============================
#       ROLES
# ==============================

# Run a specific role on production
[group('roles')]
run role:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --tags {{ role }}

# Run a specific role on dev
[group('roles')]
run-dev role:
    ansible-playbook -i inventory/dev.yml playbooks/site.yml --tags {{ role }}

# Run a specific role on a specific host (default: production, add 'dev' for dev hosts)
[group('roles')]
run-host role host env="production":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/site.yml --tags {{ role }} --limit {{ host }}

# ==============================
#       OPERATIONS PLAYBOOKS
# ==============================

# Run any operations playbook (env accepts: production, dev, localhost)
# Example: just playbook sync-sources nixos_host localhost
[group('playbooks')]
playbook playbook host env="production":
    ansible-playbook -i inventory/{{ env }}.yml "playbooks/{{ playbook }}.yml" --limit {{ host }}

# Sync backup sources to nightblood NFS staging (HML-037 - orchestrator entrypoint)
# Each host declares its own sources in inventory/host_vars/<host>.yml
# Example: just sync nixos_host localhost / just sync roan production
[group('backup')]
sync host="nixos_host" env="localhost":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/sync-sources.yml --limit {{ host }}

# Dry run the backup source sync
[group('backup')]
sync-dry host="nixos_host" env="localhost":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/sync-sources.yml --limit {{ host }} --check

# Test the nixos source sync directly on the machine running this repository.
# Kestra uses the normal SSH-based `sync` recipe instead.
[group('backup')]
sync-local:
    ansible-playbook -i inventory/localhost.yml playbooks/sync-sources.yml --limit nixos_host -e ansible_connection=local -e ansible_host=localhost

# ==============================
#       DRY RUN
# ==============================

# Dry run all playbooks on production
[group('dry-run')]
dry-all:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --check

# Dry run all playbooks on dev
[group('dry-run')]
dry-all-dev:
    ansible-playbook -i inventory/dev.yml playbooks/site.yml --check

# Dry run on specific host (default: production, add 'dev' for dev hosts)
[group('dry-run')]
dry-host hostname env="production":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/site.yml --limit {{ hostname }} --check

# Dry run a specific role on production
[group('dry-run')]
dry-run role:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --tags {{ role }} --check

# Dry run a specific role on dev
[group('dry-run')]
dry-run-dev role:
    ansible-playbook -i inventory/dev.yml playbooks/site.yml --tags {{ role }} --check

# Dry run a specific role on a specific host (default: production, add 'dev' for dev hosts)
[group('dry-run')]
dry-run-host role host env="production":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/site.yml --tags {{ role }} --limit {{ host }} --check

# ==============================
#       INVENTORY
# ==============================

# List available roles
[group('inventory')]
list:
    @find roles -mindepth 2 -maxdepth 2 -type d -printf '%f\n' | sort

# List hosts in inventory
[group('inventory')]
list-hosts env="production":
    ansible-inventory -i inventory/{{ env }}.yml --list

# ==============================
#       VALIDATION
# ==============================

# Syntax check
[group('validation')]
syntax env="production":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/site.yml --syntax-check

# ==============================
#       VAULT (Ansible Vault - Encryption)
# ==============================

# Edit encrypted vault.yml
[group('vault')]
edit:
    ansible-vault edit vars/vault.yml

# Edit encrypted vault-secrets.yml (unseal keys)
[group('vault')]
edit-secrets:
    ansible-vault edit vars/vault-secrets.yml

# Encrypt vault-secrets.yml (run after pasting keys)
[group('vault')]
encrypt-secrets:
    ansible-vault encrypt vars/vault-secrets.yml

# Decrypt vault-secrets.yml (for editing manually)
[group('vault')]
decrypt-secrets:
    ansible-vault decrypt vars/vault-secrets.yml

# Change password and re-encrypt vault.yml
[group('vault')]
rekey:
    ansible-vault rekey vars/vault.yml

# Change password and re-encrypt vault-secrets.yml
[group('vault')]
rekey-secrets:
    ansible-vault rekey vars/vault-secrets.yml

# ==============================
#       HASHICORP VAULT
# ==============================

# Check Vault status
[group('hashicorp-vault')]
vault-status:
    ansible-playbook -i inventory/production.yml playbooks/vault-manage.yml -e "vault_action=status"

# Restart Vault service
[group('hashicorp-vault')]
vault-restart:
    ansible-playbook -i inventory/production.yml playbooks/vault-manage.yml -e "vault_action=restart"

# Unseal Vault (requires encrypted vault-secrets.yml)
[group('hashicorp-vault')]
vault-unseal:
    ansible-playbook -i inventory/production.yml playbooks/vault-manage.yml -e "vault_action=unseal" -e "@vars/vault-secrets.yml"

# Restart and unseal Vault in one operation
[group('hashicorp-vault')]
vault-restart-unseal:
    ansible-playbook -i inventory/production.yml playbooks/vault-manage.yml -e "vault_action=restart_unseal" -e "@vars/vault-secrets.yml"

# Clean up disk space on Vault server
[group('hashicorp-vault')]
vault-disk-cleanup:
    ansible-playbook -i inventory/production.yml playbooks/vault-manage.yml -e "vault_action=disk_cleanup"

# Full recovery: cleanup, restart, and unseal
[group('hashicorp-vault')]
vault-recover:
    @echo "🔧 Step 1: Cleaning up disk space..."
    @ansible-playbook -i inventory/production.yml playbooks/vault-manage.yml -e "vault_action=disk_cleanup"
    @echo "🔄 Step 2: Restarting and unsealing Vault..."
    @ansible-playbook -i inventory/production.yml playbooks/vault-manage.yml -e "vault_action=restart_unseal" -e "@vars/vault-secrets.yml"
    @echo "✅ Vault recovery complete!"

# ==============================
#       GITHUB RUNNER
# ==============================

# # Configure GitHub runner (set GITHUB_RUNNER_TOKEN env var)
# [group('github-runner')]
# setup:
#     GITHUB_RUNNER_TOKEN="{{ env.GITHUB_RUNNER_TOKEN }}" ansible-playbook -i inventory/production.yml playbooks/github-runner.yml --limit github-runner --extra-vars "ansible_python_interpreter=/usr/bin/python3"

# ==============================
#       TAILSCALE
# ==============================

# Check tailscale status on a host
[group('tailscale')]
tailscale-status host env="production":
    ansible -i inventory/{{ env }}.yml {{ host }} -m shell -a "tailscale status" -b

# ==============================
#       KESTRA
# ==============================

# Restart Kestra service
[group('kestra')]
kestra-restart:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --tags kestra --limit marcus

# ==============================
#       MONITORING (PROMETHEUS)
# ==============================

# Setup Prometheus monitoring on all production hosts
[group('monitoring')]
monitoring:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --tags monitoring

# Setup Prometheus monitoring on dev hosts
[group('monitoring')]
monitoring-dev:
    ansible-playbook -i inventory/dev.yml playbooks/site.yml --tags monitoring

# Setup monitoring on specific host (default: production, add 'dev' for dev hosts)
[group('monitoring')]
monitoring-host host env="production":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/site.yml --tags monitoring --limit {{ host }}

# Dry run monitoring setup on production
[group('monitoring')]
monitoring-dry:
    ansible-playbook -i inventory/production.yml playbooks/site.yml --tags monitoring --check

# Dry run monitoring setup on specific host
[group('monitoring')]
monitoring-dry-host host env="production":
    ansible-playbook -i inventory/{{ env }}.yml playbooks/site.yml --tags monitoring --limit {{ host }} --check

# ==============================
#       KUBERNETES LEARNING
# ==============================

# Deploy a specific K8s resource type (e.g., just k8s-deploy 01-namespace my-namespace)
[group('kubernetes')]
k8s-deploy section namespace="":
    #!/usr/bin/env bash
    if [ -n "{{ namespace }}" ]; then
        ansible-playbook archive/kubernetes/{{ section }}/deploy.yml -e "namespace_name={{ namespace }}"
    else
        ansible-playbook archive/kubernetes/{{ section }}/deploy.yml
    fi

# Dry run K8s deployment
[group('kubernetes')]
k8s-dry section namespace="":
    #!/usr/bin/env bash
    if [ -n "{{ namespace }}" ]; then
        ansible-playbook archive/kubernetes/{{ section }}/deploy.yml -e "namespace_name={{ namespace }}" --check
    else
        ansible-playbook archive/kubernetes/{{ section }}/deploy.yml --check
    fi

# Apply manifests directly with kubectl (skip Ansible)
[group('kubernetes')]
k8s-apply section:
    kubectl apply -f archive/kubernetes/{{ section }}/manifests/

# Delete namespace for a section (cleanup)
[group('kubernetes')]
k8s-clean section:
    @echo "🗑️  Deleting namespace for {{ section }}..."
    @kubectl delete namespace {{ section }} --ignore-not-found=true

## Delete a specific namespace by name
[group('kubernetes')]
k8s-delete-ns namespace:
    @echo "🗑️  Deleting namespace: {{ namespace }}..."
    kubectl delete namespace {{ namespace }}

# View resources in a section's namespace
[group('kubernetes')]
k8s-get section:
    kubectl get all -n {{ section }}

# Describe resources in a section's namespace
[group('kubernetes')]
k8s-describe section resource:
    kubectl describe {{ resource }} -n {{ section }}

# View logs for a pod in a section
[group('kubernetes')]
k8s-logs section pod:
    kubectl logs {{ pod }} -n {{ section }}

# List all K8s sections
[group('kubernetes')]
k8s-list:
    @ls -1 archive/kubernetes/ | grep -E '^[0-9]' | sort

# Deploy all sections in order (full learning path)
[group('kubernetes')]
k8s-all:
    @echo "🚀 Deploying all Kubernetes resources in order..."
    @for section in $(ls -1 archive/kubernetes/ | grep -E '^[0-9]' | sort); do \
        echo "📦 Deploying $${section}..."; \
        ansible-playbook archive/kubernetes/$${section}/deploy.yml || exit 1; \
    done
    @echo "✅ All sections deployed!"

# Clean up all K8s learning namespaces
[group('kubernetes')]
k8s-clean-all:
    @echo "🗑️  Cleaning up all K8s learning namespaces..."
    @for section in $(ls -1 archive/kubernetes/ | grep -E '^[0-9]' | sort); do \
        kubectl delete namespace $${section} --ignore-not-found=true; \
    done
    @echo "✅ Cleanup complete!"
