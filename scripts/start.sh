#!/bin/bash

# Start Linea Node

set -e

CONFIG_DIR="/etc/linea"

echo "Starting Linea Node..."

# Check config exists
if [ ! -f "${CONFIG_DIR}/config.toml" ]; then
    echo "ERROR: Config not found. Run install.sh first."
    exit 1
fi

# Check genesis exists
if [ ! -f "${CONFIG_DIR}/genesis.json" ]; then
    echo "ERROR: Genesis not found. Run install.sh first."
    exit 1
fi

# Start via systemd
sudo systemctl start linea-besu

# Wait for startup
echo "Waiting for node to start..."
sleep 15

# Check if running
if systemctl is-active --quiet linea-besu; then
    echo "Linea node started successfully!"
    echo ""
    
    # Check block
    BLOCK=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
        http://localhost:8545 2>/dev/null | jq -r '.result')
    
    if [ -n "$BLOCK" ] && [ "$BLOCK" != "null" ]; then
        BLOCK_DEC=$((16#${BLOCK:2}))
        echo "Current Block: ${BLOCK_DEC}"
    else
        echo "Node is initializing..."
    fi
    
    echo ""
    echo "HTTP RPC: http://localhost:8545"
    echo "WebSocket: ws://localhost:8546"
    echo "Metrics: http://localhost:9545/metrics"
else
    echo "Failed to start Linea node"
    sudo journalctl -u linea-besu --no-pager -n 30
    exit 1
fi
