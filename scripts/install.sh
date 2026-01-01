#!/bin/bash

# Linea Node Installation Script
# Tested on Ubuntu 22.04 LTS

set -e

BESU_VERSION="24.1.0"
DATA_DIR="/var/lib/linea"
CONFIG_DIR="/etc/linea"

echo "Installing Linea Node..."

# Update system
sudo apt update && sudo apt upgrade -y

# Install dependencies
sudo apt install -y \
    wget \
    curl \
    jq \
    git \
    openjdk-17-jdk

# Verify Java
java -version

# Create linea user
if ! id "linea" &>/dev/null; then
    sudo useradd -r -m -s /bin/bash linea
fi

# Create directories
sudo mkdir -p ${DATA_DIR}
sudo mkdir -p ${CONFIG_DIR}
sudo mkdir -p /var/log/linea

# Download Besu with Linea plugin
echo "Downloading Besu..."
cd /tmp
wget -q https://github.com/hyperledger/besu/releases/download/${BESU_VERSION}/besu-${BESU_VERSION}.tar.gz -O besu.tar.gz
tar -xzf besu.tar.gz
sudo mv besu-${BESU_VERSION} /opt/besu
sudo ln -sf /opt/besu/bin/besu /usr/local/bin/besu

# Verify installation
besu --version

# Download Linea genesis
echo "Downloading Linea genesis..."
wget -q https://docs.linea.build/files/mainnet/genesis.json -O genesis.json
sudo mv genesis.json ${CONFIG_DIR}/

# Download Linea plugin (if available separately)
echo "Linea plugin is bundled with official Linea Besu releases."
echo "For production, use the official Linea Besu Docker image."

# Copy configuration
sudo cp ../config/linea-besu.toml ${CONFIG_DIR}/config.toml

# Set permissions
sudo chown -R linea:linea ${DATA_DIR}
sudo chown -R linea:linea ${CONFIG_DIR}
sudo chown -R linea:linea /var/log/linea

# Install systemd service
sudo cp ../systemd/linea-besu.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable linea-besu

# Configure firewall
sudo ufw allow 8545/tcp
sudo ufw allow 8546/tcp
sudo ufw allow 30303/tcp
sudo ufw allow 30303/udp

echo ""
echo "Installation complete!"
echo ""
echo "For faster sync, download a snapshot:"
echo "  ./scripts/download-snapshot.sh"
echo ""
echo "Start the node with: sudo systemctl start linea-besu"
echo "View logs: sudo journalctl -u linea-besu -f"
