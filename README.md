# Slurm Cluster Ansible Playbook

Ansible roles and Docker-based validation environment for a small Ubuntu Slurm
cluster. The playbook provisions a controller, CPU/GPU compute nodes, Munge,
SlurmDBD accounting, Prometheus, Grafana, Node Exporter, and optional NVIDIA GPU
monitoring.

This repository is prepared for public use. Real inventories, generated hardware
facts, SSH keys, Munge keys, local environment files, and other machine-specific
state are ignored by Git.

## What You Get

- Slurm controller and compute node provisioning
- CPU and GPU partitions with discovered node resources
- Munge authentication
- SlurmDBD accounting
- Prometheus and Grafana monitoring
- A disposable Docker Compose cluster for testing changes before touching real
  machines
- A small `sres` reference command for viewing Slurm node resources

## Repository Status

The Docker environment has been validated with:

- Ansible deployment into one controller and three compute containers
- Slurm node discovery and scheduling
- `sinfo`, `squeue`, and `sres`
- Prometheus target scraping
- Grafana login and dashboard rendering

Example monitoring output:

![Grafana Slurm dashboard overview](docs/assets/screenshots/grafana-slurm-dashboard-overview.png)

Prometheus target validation:

![Prometheus targets](docs/assets/screenshots/prometheus-targets.png)

## Quick Start

Install:

- Docker
- [Task](https://taskfile.dev/)

Then start and provision the local Docker cluster:

```bash
task dev:up
task dev:deploy
task status ENV=docker
```

The Docker environment creates local-only SSH and Munge keys under `secrets/`
when they are missing. These files are generated test state and are not tracked.

Useful development commands:

```bash
task dev:shell     # open a shell on the controller container
task dev:logs      # follow container logs
task dev:down      # stop the Docker cluster
task dev:clean     # rebuild the Docker cluster from scratch
```

To run the bundled `sres` reference command inside the Docker controller:

```bash
docker compose exec controller python3 /ansible/reference/commands/sres
```

## Production Use

Start from the example inventory:

```text
ansible/inventory/hosts.yml
```

At minimum, update:

- controller and compute node hostnames/IP addresses
- Slurm cluster name
- Slurm and Munge UID/GID values
- Slurm accounting account/group names
- SSH access policy, if you use the SSH role

Then place your production Munge key locally:

```bash
mkdir -p secrets/munge
install -m 0400 /path/to/munge.key secrets/munge/munge.key
```

Verify connectivity and deploy:

```bash
task ping
task deploy -- -K
task status
```

For a more careful walkthrough, see
[docs/test_environment_setup_guide.md](docs/test_environment_setup_guide.md).

## Documentation

- [Setup and operations guide](docs/test_environment_setup_guide.md)
- [Security and publishing checklist](docs/security.md)
- [GitHub Pages entry point](docs/index.md)

If publishing with GitHub Pages, configure Pages to serve from the `docs/`
directory.

## Security Model

This repository intentionally keeps secrets and local machine facts out of Git.
The following paths are ignored:

- `.env`, `.env.local`
- `secrets/**`
- `ansible/roles/munge/files/munge.key`
- `ansible/inventory/host_vars/*.yml`
- `ansible/inventory/host_vars_docker/*.yml`
- `ansible/logs/`

Before publishing a fork or pushing a new public branch, run:

```bash
git status --short
rg -n "PRIVATE KEY|BEGIN .*KEY|password|token|api[_-]?key|ssh-rsa|ssh-ed25519|known_hosts" -S
```

Expected matches should be documentation, placeholder variable names, or example
commands only. See [docs/security.md](docs/security.md) for the full checklist.

## Layout

```text
.
├── ansible/
│   ├── inventory/
│   ├── playbooks/
│   └── roles/
├── docker/
├── docs/
├── reference/
│   └── commands/sres
├── scripts/
├── docker-compose.yml
└── Taskfile.yml
```

## Notes

The Docker environment is designed for validation and documentation. Production
deployments still require review of inventory values, access control policy,
user/group IDs, network layout, and site-specific operational requirements.
