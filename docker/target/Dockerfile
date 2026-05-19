
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install base packages.
RUN apt-get update && apt-get install -y \
    openssh-server \
    sudo \
    python3 \
    python3-apt \
    systemd \
    systemd-sysv \
    vim \
    curl \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Keep service UID/GID values consistent across containers.
ARG SLURM_UID=64120
ARG SLURM_GID=64120
ARG MUNGE_UID=64121
ARG MUNGE_GID=64121

RUN groupadd -g ${SLURM_GID} slurm && \
    useradd -u ${SLURM_UID} -g ${SLURM_GID} -m -s /bin/bash slurm && \
    groupadd -g ${MUNGE_GID} munge && \
    useradd -u ${MUNGE_UID} -g ${MUNGE_GID} -m -s /sbin/nologin munge


# Configure SSH server.
RUN mkdir -p /var/run/sshd && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config && \
    sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config

# Create the Ansible user with passwordless sudo.
RUN useradd -m -s /bin/bash ansible && \
    usermod -aG sudo ansible && \
    echo "ansible ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Create the Ansible user's SSH directory.
RUN mkdir -p /home/ansible/.ssh && \
    chown -R ansible:ansible /home/ansible/.ssh && \
    chmod 700 /home/ansible/.ssh

# Script that installs the generated public key.
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# SSH port.
EXPOSE 22

# Entrypoint.
ENTRYPOINT ["/entrypoint.sh"]
