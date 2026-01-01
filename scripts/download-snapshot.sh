#!/bin/bash

# Download Linea Snapshot

set -e

DATA_DIR="/var/lib/linea"

echo "Linea Snapshot Download"
echo "======================="
echo ""

# Stop node if running
if systemctl is-active --quiet linea-besu; then
    echo "Stopping Linea node..."
    sudo systemctl stop linea-besu
fi

echo "Select snapshot source:"
echo "1) Official Linea snapshot"
echo "2) Custom URL"
read -p "Enter choice (1/2): " CHOICE

case $CHOICE in
    1)
        echo ""
        echo "Downloading official Linea snapshot..."
        
        # Backup existing data
        if [ -d "${DATA_DIR}/database" ]; then
            echo "Backing up existing data..."
            sudo mv ${DATA_DIR}/database ${DATA_DIR}/database.backup.$(date +%Y%m%d)
        fi
        
        # Install dependencies
        if ! command -v aria2c &> /dev/null; then
            sudo apt install -y aria2
        fi
        
        # Download snapshot (check Linea docs for current URL)
        SNAPSHOT_URL="https://linea-mainnet-snapshots.s3.amazonaws.com/latest.tar.gz"
        
        cd /tmp
        echo "Downloading snapshot..."
        aria2c -x 16 -s 16 ${SNAPSHOT_URL} -o linea-snapshot.tar.gz
        
        echo "Extracting snapshot..."
        sudo tar -xzf linea-snapshot.tar.gz -C ${DATA_DIR}/
        
        # Cleanup
        rm linea-snapshot.tar.gz
        ;;
    2)
        read -p "Enter snapshot URL: " SNAPSHOT_URL
        
        cd /tmp
        wget -q --show-progress ${SNAPSHOT_URL} -O snapshot.tar.gz
        sudo tar -xzf snapshot.tar.gz -C ${DATA_DIR}/
        rm snapshot.tar.gz
        ;;
esac

# Set permissions
sudo chown -R linea:linea ${DATA_DIR}

echo ""
echo "Snapshot restored successfully!"
echo "Start node with: sudo systemctl start linea-besu"
