# Slurm Cluster Ansible Playbook

Ubuntu servers for a small GPU/CPU Slurm cluster can be provisioned from this
repository with Ansible. It installs Slurm, Munge, optional NVIDIA/CUDA support,
SlurmDBD accounting, Prometheus, Grafana, Node Exporter, and DCGM Exporter.

The repository is prepared for public release: real host inventories, generated
hardware caches, SSH keys, Munge keys, and local `.env` files are ignored.

## What This Builds

- A Slurm controller and multiple compute nodes
- GPU and CPU partitions
- Munge-based cluster authentication
- SlurmDBD accounting with configurable account/group names
- Prometheus and Grafana monitoring
- Docker Compose based development environment for testing the playbook safely

## Quick Start: Docker Test Cluster

Install Docker and [Task](https://taskfile.dev/), then run:

```bash
task dev:up
task dev:deploy
task status ENV=docker
```

`task dev:up` generates Docker-only SSH and Munge keys under `secrets/` when
they are missing. These files are local generated state and are not committed.

Useful development commands:

```bash
task dev:down
task dev:clean
task dev:shell
task dev:logs
```

## Production Setup

1. Edit `ansible/inventory/hosts.yml` for your controller and compute nodes.
2. Set your Slurm account/group variables in that inventory.
3. Put your production Munge key at `secrets/munge/munge.key`.
4. Ensure the control machine can SSH to every node.
5. Run:

```bash
task ping
task deploy -- -K
task status
```

For a more careful walkthrough, see
[docs/test_environment_setup_guide.md](docs/test_environment_setup_guide.md).

## Security Notes

Do not commit generated or production secrets. The following are intentionally
ignored:

- `.env`, `.env.local`
- `secrets/**`
- `ansible/roles/munge/files/munge.key`
- `ansible/inventory/host_vars/*.yml`
- `ansible/inventory/host_vars_docker/*.yml`

Before publishing, run:

```bash
rg -n "PRIVATE KEY|BEGIN .*KEY|password|token|api[_-]?key|ssh-rsa|ssh-ed25519" -S
git status --short
```

More detail is in [docs/security.md](docs/security.md).

## Repository Layout

```text
.
├── Taskfile.yml
├── docker-compose.yml
├── docker/
├── scripts/
├── docs/
└── ansible/
    ├── inventory/
    ├── playbooks/
    └── roles/
```

## Public Web Page

`docs/index.md` is written as a GitHub Pages entry point. If you publish this
repository with GitHub Pages, choose the `docs/` directory as the Pages source.
