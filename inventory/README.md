# Inventory Structure

This directory contains Ansible inventory configurations for different environments.

## Files

- **production.yml** - Production environment hosts
- **dev.yml** - Development environment hosts
- **localhost.yml** - Local execution configuration

## Directory Structure

```
inventory/
├── production.yml          # Production hosts
├── dev.yml                 # Development hosts
├── localhost.yml           # Local execution
├── group_vars/
│   ├── production/all.yml  # Production environment variables
│   └── dev/all.yml         # Development environment variables
└── host_vars/
    ├── bellamy.yml         # Host-specific variables for bellamy
    └── finn.yml            # Host-specific variables for finn
```

## Usage

### Running playbooks against production:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml
```

### Running playbooks against dev:
```bash
ansible-playbook -i inventory/dev.yml playbooks/site.yml
```

### Running playbooks locally:
```bash
ansible-playbook -i inventory/localhost.yml playbooks/site.yml
```

## Hosts

### Production
- **bellamy** (100.105.187.63)
- **finn** (100.81.26.84)
- **trikru** (hostname-based)

### Development
- **ubuntu-srv-01** (hostname-based)

## Variables

### Group Variables
Group-level variables are defined in `group_vars/<environment>/all.yml` and apply to all hosts in that environment.

### Host Variables
Host-specific variables are defined in `host_vars/<hostname>.yml` and override group variables for that particular host.

### Role assignment

Production and development remain separate inventory files. Each host has an
`enabled_roles` list that controls which general-system roles `site.yml` runs:

```yaml
bellamy:
  ansible_host: 100.105.187.63
  enabled_roles:
    - tailscale
    - backup
    - prometheus
```

A host may enable several roles without duplicating its connection details.
Remove roles that do not apply to that host. Hosts with no `enabled_roles`
entry run no general-system roles. Kubernetes topology continues to use the
`k3s_server` and `k3s_nodes` groups.
