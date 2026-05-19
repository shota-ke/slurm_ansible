# Local Secrets

This directory is intentionally ignored by Git.

`task dev:up` generates the Docker-only SSH key and Munge key under this
directory when they are missing. For production, provide your own keys locally
and never commit them.

Expected local layout:

```text
secrets/
├── munge/munge.key
├── ssh_user/id_rsa
├── ssh_user/id_rsa.pub
└── ssh_host/<node>/ssh_host_*_key
```
