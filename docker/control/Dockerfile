FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install base packages.
RUN apt-get update && apt-get install -y \
    software-properties-common \
    python3 \
    python3-pip \
    python3-venv \
    openssh-client \
    sshpass \
    git \
    vim \
    curl \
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


# Install Ansible.
RUN apt-get update && apt-get install -y ansible ansible-lint \
    && rm -rf /var/lib/apt/lists/*

# Relax host key checks inside the disposable control container.
RUN mkdir -p /root/.ssh && \
    echo "Host *\n\tStrictHostKeyChecking no\n\tUserKnownHostsFile /dev/null" > /root/.ssh/config && \
    chmod 600 /root/.ssh/config

# Working directory.
WORKDIR /ansible

# Keep the container running.
CMD ["tail", "-f", "/dev/null"]
