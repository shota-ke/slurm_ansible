# Slurm Cluster Ansible Playbook

This project provides an Ansible playbook for building and maintaining a small
Ubuntu-based Slurm cluster with optional GPU support and monitoring.

## Highlights

- Slurm controller and compute node provisioning
- Munge authentication
- SlurmDBD accounting
- GPU and CPU partitions
- Prometheus and Grafana dashboards
- Docker Compose test environment

## Try It Locally

```bash
task dev:up
task dev:deploy
task status ENV=docker
```

## Verified Docker Environment

The Docker Compose environment provisions one controller and three compute
nodes. A local validation run confirmed Slurm scheduling, Prometheus scraping,
and Grafana startup.

Current `sres` output from the Docker cluster:

```text
┌───────────┬────┬─────────┬──────────────┬──────────────────────┐
│      node │ ST │   CPU   │    memory    │       CPU-JOBS       │
├───────────┼────┼─────────┼──────────────┼──────────────────────┤
│      cpu1 │ 🐟 │  6 / 6  │  23 / 23  GB │       CPU free       │
├───────────┼────┼─────────┼──────────────┼──────────────────────┤
│      gpu1 │ 🐟 │  6 / 6  │  23 / 23  GB │       CPU free       │
├───────────┼────┼─────────┼──────────────┼──────────────────────┤
│      gpu2 │ 🐟 │  6 / 6  │  23 / 23  GB │       CPU free       │
└───────────┴────┴─────────┴──────────────┴──────────────────────┘
```

![Prometheus targets showing all node_exporter endpoints up](assets/screenshots/prometheus-targets.png)

Logged-in Grafana dashboard overview:

![Grafana Slurm dashboard overview with node status, CPU usage, and memory usage](assets/screenshots/grafana-slurm-dashboard-overview.png)

## Documentation

- [Setup and operations guide](test_environment_setup_guide.md)
- [Security and publishing checklist](security.md)

## Publishing

For GitHub Pages, configure Pages to serve from the `docs/` directory.
