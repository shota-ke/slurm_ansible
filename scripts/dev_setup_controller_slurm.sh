#!/bin/bash
# Docker-only helper for installing Slurm on the controller container.
#
# Usage:
#   docker exec controller /ansible/scripts/dev_setup_controller_slurm.sh
#
set -e

SLURM_VERSION="${SLURM_VERSION:-24.11.6}"
SLURM_BUILD_DIR="/usr/local/src/slurm_build"

echo "======================================"
echo " SLURM Controller Setup for controller"
echo " Version: ${SLURM_VERSION}"
echo "======================================"

# Install required packages.
echo "[1/8] Installing build dependencies..."
apt-get update
apt-get install -y \
    build-essential \
    munge \
    libmunge-dev \
    libhwloc-dev \
    libbpf-dev \
    libdbus-1-dev \
    libcgroup-dev \
    libpam0g-dev \
    libmariadb-dev \
    bzip2 \
    wget

# Create the slurm user when the base image does not already provide it.
echo "[2/8] Creating slurm user..."
if ! id slurm &>/dev/null; then
    groupadd -g 64120 slurm || true
    useradd -u 64120 -g 64120 -s /bin/bash slurm || true
fi

# Configure Munge.
echo "[3/8] Configuring munge..."
mkdir -p /etc/munge /var/log/munge /var/lib/munge /run/munge
chown munge:munge /etc/munge /var/log/munge /var/lib/munge /run/munge
chmod 700 /etc/munge

# Install munge.key from the mounted local secrets directory.
echo "[4/8] Installing munge.key..."
if [ -f /ansible/secrets/munge/munge.key ]; then
    cp /ansible/secrets/munge/munge.key /etc/munge/munge.key
    chown munge:munge /etc/munge/munge.key
    chmod 400 /etc/munge/munge.key
    echo "   munge.key installed from secrets"
else
    echo "   ERROR: munge.key not found in /ansible/secrets/munge/"
    exit 1
fi

# Start Munge.
echo "[5/8] Starting munge..."
pkill munged || true

munged --force
sleep 1
munge -n | unmunge | grep STATUS && echo "   munge is working!"

# Download and build Slurm.
echo "[5/8] Downloading SLURM ${SLURM_VERSION}..."
mkdir -p ${SLURM_BUILD_DIR}
cd ${SLURM_BUILD_DIR}

if [ ! -f "slurm-${SLURM_VERSION}.tar.bz2" ]; then
    wget -q "https://download.schedmd.com/slurm/slurm-${SLURM_VERSION}.tar.bz2"
fi

# Remove a previous extracted source directory.
rm -rf "slurm-${SLURM_VERSION}"

if [ ! -f "slurm-${SLURM_VERSION}.tar.bz2" ]; then
    wget -q "https://download.schedmd.com/slurm/slurm-${SLURM_VERSION}.tar.bz2"
fi

tar -jxf "slurm-${SLURM_VERSION}.tar.bz2"
cd "slurm-${SLURM_VERSION}"

echo "[6/8] Building SLURM (this may take a while)..."
./configure --quiet
make -j$(nproc) --quiet
make install --quiet
ldconfig -n /usr/local/lib

# Create runtime directories and log files.
echo "[7/8] Creating SLURM directories..."
mkdir -p /var/spool/slurmd /var/spool/slurmctld /var/log
touch /var/run/slurmctld.pid /var/log/slurmctld.log /var/log/slurmd.log
chown -R slurm:slurm /var/spool/slurmd /var/spool/slurmctld
chown slurm:slurm /var/run/slurmctld.pid /var/log/slurmctld.log /var/log/slurmd.log

# Add Slurm binaries to the default shell path.
echo "[8/8] Updating PATH..."
if ! grep -q "/usr/local/sbin" /etc/profile; then
    echo 'export PATH="/usr/local/sbin:/usr/local/bin:$PATH"' >> /etc/profile
fi

# Summary.
echo ""
echo "======================================"
echo " SLURM Controller Setup Complete!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. Copy slurm.conf from a compute node:"
echo "   scp gpu1:/usr/local/etc/slurm.conf /usr/local/etc/slurm.conf"
echo ""
echo "2. Start slurmctld:"
echo "   /usr/local/sbin/slurmctld -D &"
echo ""
echo "3. Check status:"
echo "   /usr/local/bin/sinfo"
echo "   /usr/local/bin/squeue"
echo ""
