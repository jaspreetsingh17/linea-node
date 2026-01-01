#!/bin/bash

# Linea Node Monitoring Script

RPC_URL="http://localhost:8545"

while true; do
    clear
    echo "=========================================="
    echo "          Linea Node Monitor"
    echo "=========================================="
    echo ""
    
    # Check if node is running
    if ! systemctl is-active --quiet linea-besu; then
        echo "WARNING: Linea node is not running!"
        sleep 5
        continue
    fi
    
    echo "Status: Running"
    echo ""
    
    # Chain Info
    echo "CHAIN INFO"
    echo "----------"
    
    CHAIN_ID=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$CHAIN_ID" ] && [ "$CHAIN_ID" != "null" ]; then
        echo "Chain ID: $((16#${CHAIN_ID:2})) (Linea Mainnet)"
    fi
    
    # Client Version
    VERSION=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"web3_clientVersion","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    echo "Client: ${VERSION:-N/A}"
    
    # Sync Status
    echo ""
    echo "SYNC STATUS"
    echo "-----------"
    
    BLOCK=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$BLOCK" ] && [ "$BLOCK" != "null" ]; then
        BLOCK_DEC=$((16#${BLOCK:2}))
        echo "Current Block: ${BLOCK_DEC}"
    fi
    
    SYNC=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_syncing","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ "$SYNC" == "false" ]; then
        echo "Synced: Yes"
    else
        echo "Synced: No (syncing...)"
        if [ "$SYNC" != "null" ] && [ -n "$SYNC" ]; then
            CURRENT=$(echo $SYNC | jq -r '.currentBlock' 2>/dev/null)
            HIGHEST=$(echo $SYNC | jq -r '.highestBlock' 2>/dev/null)
            if [ -n "$CURRENT" ] && [ -n "$HIGHEST" ]; then
                CURRENT_DEC=$((16#${CURRENT:2}))
                HIGHEST_DEC=$((16#${HIGHEST:2}))
                echo "Progress: ${CURRENT_DEC}/${HIGHEST_DEC}"
            fi
        fi
    fi
    
    # Gas Price
    echo ""
    echo "GAS"
    echo "---"
    
    GAS=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_gasPrice","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$GAS" ] && [ "$GAS" != "null" ]; then
        GAS_DEC=$((16#${GAS:2}))
        GAS_GWEI=$(echo "scale=6; $GAS_DEC / 1000000000" | bc)
        echo "Gas Price: ${GAS_GWEI} Gwei"
    fi
    
    # Peers
    echo ""
    echo "NETWORK"
    echo "-------"
    
    PEERS=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$PEERS" ] && [ "$PEERS" != "null" ]; then
        echo "Peers: $((16#${PEERS:2}))"
    fi
    
    # System Resources
    echo ""
    echo "SYSTEM"
    echo "------"
    
    BESU_PID=$(pgrep -f "besu" | head -1)
    if [ -n "$BESU_PID" ]; then
        MEM=$(ps -o rss= -p $BESU_PID | awk '{printf "%.1f GB", $1/1024/1024}')
        CPU=$(ps -o %cpu= -p $BESU_PID)
        echo "Memory: ${MEM}"
        echo "CPU: ${CPU}%"
    fi
    
    echo ""
    echo "STORAGE"
    echo "-------"
    du -sh /var/lib/linea 2>/dev/null | awk '{print "Data: " $1}'
    df -h /var/lib/linea | tail -1 | awk '{print "Disk Free: " $4}'
    
    echo ""
    echo "Last updated: $(date)"
    echo "Press Ctrl+C to exit"
    
    sleep 30
done
