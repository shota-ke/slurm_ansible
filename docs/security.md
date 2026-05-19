# Security And Publishing Checklist

Before publishing this repository, verify that only examples and generated-safe
configuration remain.

## Ignored Local State

The repository ignores:

- `.env`, `.env.local`
- `secrets/**`
- `ansible/roles/munge/files/*`
- `ansible/inventory/host_vars/*.yml`
- `ansible/inventory/host_vars_docker/*.yml`
- `ansible/logs/`

## Checks

Run:

```bash
git status --short
rg -n "PRIVATE KEY|BEGIN .*KEY|password|passwd|token|api[_-]?key|ssh-rsa|ssh-ed25519|known_hosts" -S
```

Expected findings should be documentation or variable names only. Real private
keys, public keys copied from a real environment, hashed `known_hosts`, and
production Munge keys should not appear.

## Rotation

If any real SSH private key, host key, or Munge key was ever committed to a
public remote, remove it from history and rotate the credential. Deleting it from
the latest commit is not enough once it has been pushed publicly.
