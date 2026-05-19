#!/bin/bash
set -e

# Persist SSH host keys in the mounted volume.
HOST_KEYS_DIR="/etc/ssh/host-keys"
mkdir -p "$HOST_KEYS_DIR"

KEY_TYPES=("rsa" "ed25519" "ecdsa")

echo "Checking SSH host keys in $HOST_KEYS_DIR..."

for type in "${KEY_TYPES[@]}"; do
    key_file="$HOST_KEYS_DIR/ssh_host_${type}_key"
    
    if [ ! -f "$key_file" ]; then
        echo "Generating $type host key..."
        ssh-keygen -t "$type" -f "$key_file" -N ""
    fi

    # sshd reads keys from /etc/ssh.
    ln -sf "$key_file" "/etc/ssh/ssh_host_${type}_key"
    ln -sf "$key_file.pub" "/etc/ssh/ssh_host_${type}_key.pub"
done

chmod 600 /etc/ssh/ssh_host_*_key
chmod 644 /etc/ssh/ssh_host_*_key.pub

if [ -f /tmp/ssh-keys/id_rsa.pub ]; then
    mkdir -p /home/ansible/.ssh
    cp /tmp/ssh-keys/id_rsa.pub /home/ansible/.ssh/authorized_keys
    chown -R ansible:ansible /home/ansible/.ssh
    chmod 700 /home/ansible/.ssh
    chmod 600 /home/ansible/.ssh/authorized_keys
    echo "SSH public key copied successfully"
fi

mkdir -p /run/sshd
echo "Starting sshd..."
exec /usr/sbin/sshd -D
