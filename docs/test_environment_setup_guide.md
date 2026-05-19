# Setup And Operations Guide

This guide explains how to test the playbook in Docker first, then adapt it to a
real Slurm cluster.

## 1. Docker Validation

Docker is the safest way to verify that the Ansible roles still compose
correctly.

```bash
task dev:up
task dev:deploy
task status ENV=docker
```

The Docker inventory uses four generic nodes:

| Node | Role |
| --- | --- |
| `controller` | Slurm controller, SlurmDBD, Prometheus, Grafana |
| `gpu1` | Example GPU compute node |
| `gpu2` | Example GPU compute node |
| `cpu1` | Example CPU compute node |

The Docker cluster stores generated keys in `secrets/` and discovered hardware
facts in `ansible/inventory/host_vars_docker/`. Both are ignored by Git.

## 2. Production Inventory

Edit `ansible/inventory/hosts.yml`.

Required values:

- `slurm_cluster_name`
- `slurm_controller_host`
- `slurm_controller_ip`
- `slurm_uid`, `slurm_gid`, `munge_uid`, `munge_gid`
- `slurm_account_name`
- `slurm_account_group`
- `ssh_allowed_groups`, if you override SSH policy

Put compute nodes into either `gpu_servers` or `cpu_servers`. The playbook
discovers CPU, memory, and GPU resources with `slurmd -C` and `nvidia-smi`, then
caches those facts locally under `ansible/inventory/host_vars/`.

## 3. Secrets

Production keys must be supplied locally and must not be committed.

```bash
mkdir -p secrets/munge
install -m 0400 /path/to/munge.key secrets/munge/munge.key
```

The Taskfile copies the Munge key into `ansible/roles/munge/files/` before a
Docker run. That copied file is also ignored.

For SSH, make sure the machine running Ansible can connect to every node:

```bash
ssh-add /path/to/private_key
task ping
```

## 4. Deploy

Run the full playbook:

```bash
task deploy -- -K
```

Use tags when iterating on one layer:

```bash
task deploy -- --tags common -K
task deploy -- --tags "munge,slurm" -K
task deploy -- --tags monitoring -K
```

## 5. Verify

```bash
task status
sacctmgr list cluster
```

Monitoring endpoints are exposed on the controller:

| Service | URL |
| --- | --- |
| Grafana | `http://<controller>:3000` |
| Prometheus | `http://<controller>:9090` |

## 6. Common Recovery Steps

If nodes are `down` or `drain`, inspect the node log:

```bash
sudo tail -n 100 /var/log/slurmd.log
```

If Munge authentication fails, confirm all nodes share the same
`/etc/munge/munge.key`, that it is owned by `munge:munge`, has mode `0400`, and
that clocks are synchronized.

If SSH changes could lock users out, run the SSH role in check mode first:

```bash
cd ansible
ansible-playbook -i inventory/hosts.yml playbooks/site.yml --tags ssh --check -K
```
