# Ansible Playbooks

Ansible playbooks and roles for managing development and production infrastructure.

## Architecture: State vs Operations

This project separates automation into two playbook layers over a shared role library:

- **State layer** — `playbooks/site.yml`: converges hosts to their declared config. Hosts opt into roles via their `enabled_roles` list in `host_vars`. Used for bootstrapping and periodic config runs. Contains no host-specific logic.
- **Operations layer** — `playbooks/<use-case>.yml`: thin, named entrypoints (~10 lines) that import one role for one job — e.g. `postgres-backup-sync.yml`, `sync-sources.yml`. This is what the orchestrator (kestra) invokes. Exit code = job success.
- **Role library** — `roles/<domain>/<role>`: the reusable units. Fat roles, thin playbooks.

**Rules of thumb:** a playbook with more than ~20 lines of tasks wants to be a role. A role that knows about specific hosts wants that knowledge in `host_vars`. Playbooks never live inside `roles/`.

## Quick Start

This project includes a `justfile` for simplified command execution. You can use either `just` commands or run `ansible-playbook` directly.

**Note:** Vault credentials are not stored in this repository. The local
default is `~/.config/ansible/vault-password`; CI can override it with
`ANSIBLE_VAULT_PASSWORD_FILE`.

### Using Just (Recommended)

#### List available commands:
```bash
just
```

#### Run all roles on production:
```bash
just all
```

#### Run all roles on dev:
```bash
just all-dev
```

#### Run specific role on production:
```bash
just run backup
```

#### Run specific role on dev:
```bash
just run-dev backup
```

#### Run on specific host (production):
```bash
just host bellamy
```

#### Run on specific host (specify environment):
```bash
just host ubuntu-srv-01 dev
```

#### Run specific role on specific host:
```bash
just run-host backup bellamy              # Production (default)
just run-host backup nixos-runner dev     # Dev environment
```

#### Dry run commands:
```bash
just dry-run-host ping bellamy            # Production (default)
just dry-run-host ping nixos-runner dev   # Dev environment
just dry-all                              # Dry run all on production
just dry-all-dev                          # Dry run all on dev
```

### Using Ansible Directly

#### Run all roles on production:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml
```

#### Run all roles on dev:
```bash
ansible-playbook -i inventory/dev.yml playbooks/site.yml
```

#### Run specific role with tags:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --tags backup
```

#### Run on specific host:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --limit bellamy
```

#### Run specific role on specific host:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --limit bellamy --tags backup
```

## Directory Structure

Roles are organized by domain (see `ROLES.md` for the governance standard). `ansible.cfg` `roles_path` lists every domain directory so roles are always referenced by flat name — `site.yml`, `import_role`, and `enabled_roles` never use paths.

```
.
├── ansible.cfg              # Ansible configuration (roles_path covers all domains)
├── inventory/               # Inventory files and variables
│   ├── production.yml       # Production hosts
│   ├── dev.yml              # Development hosts
│   ├── localhost.yml        # Local execution
│   ├── group_vars/          # Group-level variables
│   └── host_vars/           # Host-specific variables (incl. enabled_roles)
├── playbooks/               # ALL playbooks live here
│   ├── playbooks/site.yml             # State layer: hosts + enabled_roles convergence
│   ├── postgres-backup-sync.yml   # Operations layer: thin use-case entrypoints
│   └── sync-sources.yml     # (what the orchestrator invokes)
├── roles/                   # Role library, organized by domain
│   ├── base/                # bootstrap, common, user, nix, systemd, ping
│   ├── networking/          # tailscale
│   ├── storage/             # nfs-server, longhorn
│   ├── backup/              # backup, postgres-gcs-backup, sync-sources
│   ├── observability/       # prometheus, k3s-inventory
│   ├── apps/                # kestra, linkding, github-runner, docker-sandbox
│   ├── kubernetes/          # argocd, k8s-prereqs
│   └── security/            # vault, hardening
├── vars/                    # Additional variables
│   ├── vault.yml            # Encrypted secrets
│   └── tailscale.yml        # Tailscale configuration
└── archive/                 # Non-production learning material (k8s course etc.)
```

> Note: the migration to this exact layout is tracked as task **PLB-007** in this project's backlog. The structure and conventions described here are the standard for all new work regardless.

## Inventory

See [inventory/README.md](inventory/README.md) for detailed inventory documentation.

### Environments

- **Production**: bellamy, finn, trikru
- **Development**: ubuntu-srv-01

Production and development use separate inventory files. Within each file,
every host has an `enabled_roles` list that controls which general roles run.
Edit that list to match the host's operating system and purpose; a host can
enable multiple roles without being defined more than once. Kubernetes cluster
topology remains represented by the `k3s_server` and `k3s_nodes` groups.

## Available Roles

Organized by domain — run via tags: `--tags <role-name>` (add the domain tag to run a whole domain, e.g. `--tags backup`).

| Domain | Role | Purpose |
| --- | --- | --- |
| base | `bootstrap` | Initial host setup |
| base | `common` | Timezone, base packages, opt-in hostname |
| base | `user` | User accounts and permissions |
| base | `nix` | Nix package manager setup |
| base | `systemd` | Systemd service management |
| base | `ping` | Connectivity check |
| networking | `tailscale` | Tailscale VPN |
| storage | `nfs-server` | NFS server setup |
| storage | `longhorn` | Longhorn distributed storage (k3s) |
| backup | `backup` | Backup configuration |
| backup | `postgres-gcs-backup` | Postgres backups to GCS |
| observability | `prometheus` | Monitoring |
| observability | `k3s-inventory` | K3s cluster reporting |
| apps | `kestra` | Kestra orchestration |
| apps | `linkding` | Linkding bookmarks |
| apps | `github-runner` | GitHub Actions runner |
| apps | `docker-sandbox` | Docker Engine on Ubuntu sandbox hosts (ephemeral agent workloads) |
| kubernetes | `argocd` | ArgoCD gitops |
| kubernetes | `k8s-prereqs` | Kubernetes prerequisites |
| security | `vault` | Secrets management |
| security | `hardening` | Auto-updates, opt-in SSH/firewall (safe defaults) |

Example:

```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --tags nfs-server
```

## Common Operations

### Using Just

#### List available roles:
```bash
just list
```

#### List hosts in inventory:
```bash
just list-hosts           # Production (default)
just list-hosts dev       # Development
```

#### Check what would change (dry run):
```bash
just check                # Production
just check dev            # Development
```

#### Syntax check:
```bash
just syntax
```

#### Manage vault:
```bash
just vault                # Edit vault file
just rekey-vault          # Change vault password
```

### Using Ansible Directly

#### Check what would change (dry run):
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --check
```

#### Run with verbose output:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml -v
```

#### Run with become password prompt:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --ask-become-pass
```

#### Run with vault password prompt:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --ask-vault-pass
```

#### List all hosts in inventory:
```bash
ansible-inventory -i inventory/production.yml --list
```

#### List all tags:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --list-tags
```

#### List all tasks:
```bash
ansible-playbook -i inventory/production.yml playbooks/site.yml --list-tasks
```

## Configuration

The `ansible.cfg` file contains default settings. Key configurations:

- **Inventory**: Specify with `-i` flag (production.yml or dev.yml)
- **Vault password**: `~/.config/ansible/vault-password`, overridable through `ANSIBLE_VAULT_PASSWORD_FILE`
- **Forks**: 5 parallel processes
- **Python interpreter**: /usr/bin/python3
- **Host key checking**: Enabled

### Setting Up Authentication

1. **Choose a secure Vault password workflow:**
   ```bash
   # Interactive (recommended for local use)
   ansible-playbook -i inventory/production.yml playbooks/site.yml --ask-vault-pass

   # Or point Ansible to a protected file or password-client script
   # stored outside this repository.
   export ANSIBLE_VAULT_PASSWORD_FILE="$HOME/.config/ansible/vault-pass-client"
   ```

2. **Add become password to vault:**
   ```bash
   just edit
   # Add line: ansible_become_password: your_sudo_password
   ```

Before connecting, populate `~/.ssh/known_hosts` with host keys verified
through a trusted channel. Ansible will reject unknown or changed host keys.

## Vault Management

Encrypted variables are stored in `vars/vault.yml`.

### Edit vault:
```bash
ansible-vault edit vars/vault.yml
```

### Encrypt new file:
```bash
ansible-vault encrypt vars/newfile.yml
```

### Decrypt file:
```bash
ansible-vault decrypt vars/vault.yml
```

## Development

### Testing changes locally:
```bash
ansible-playbook -i inventory/localhost.yml playbooks/site.yml --tags <role>
```

### Testing on dev environment:
```bash
ansible-playbook -i inventory/dev.yml playbooks/site.yml --check
```

## Requirements

- Ansible 2.9+
- Python 3.x
- SSH access to target hosts
- [just](https://github.com/casey/just) command runner (optional, but recommended)

## Support

For issues or questions, refer to the Ansible documentation at https://docs.ansible.com
