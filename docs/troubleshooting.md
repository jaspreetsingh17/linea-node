# Linea Node Troubleshooting

## Common Issues

### Node Not Starting

**Solutions**:
1. Check Java installation
2. Verify config file syntax
3. Check file permissions

```bash
# Check Java
java -version

# Validate config
besu --config-file=/etc/linea/config.toml --dry-run

# Check permissions
ls -la /var/lib/linea/

# View logs
sudo journalctl -u linea-besu -n 100
```

### Sync Issues

**Solutions**:
1. Download snapshot
2. Check peer connections
3. Verify network config

```bash
# Check sync status
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_syncing","params":[],"id":1}' \
    http://localhost:8545

# Compare with network
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
    https://rpc.linea.build
```

### No Peers

**Solutions**:
1. Check firewall
2. Verify P2P port is open
3. Check bootnodes

```bash
# Allow P2P
sudo ufw allow 30303/tcp
sudo ufw allow 30303/udp

# Check peers
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}' \
    http://localhost:8545

# Admin peers (if enabled)
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"admin_peers","params":[],"id":1}' \
    http://localhost:8545
```

### Out of Memory

```bash
# Check memory
free -h

# Adjust Java heap in systemd
Environment="JAVA_OPTS=-Xmx12g -Xms6g"

# Or add swap
sudo fallocate -l 16G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

### Database Corruption

**Solutions**:
1. Stop node
2. Remove database
3. Restore from snapshot

```bash
sudo systemctl stop linea-besu
sudo rm -rf /var/lib/linea/database
# Download snapshot
sudo systemctl start linea-besu
```

## RPC Methods

### Standard Ethereum

```bash
# Block number
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
    http://localhost:8545

# Chain ID
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}' \
    http://localhost:8545

# Gas price
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_gasPrice","params":[],"id":1}' \
    http://localhost:8545

# Get balance
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_getBalance","params":["0x...", "latest"],"id":1}' \
    http://localhost:8545
```

### Besu Specific

```bash
# Client version
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"web3_clientVersion","params":[],"id":1}' \
    http://localhost:8545

# Net version
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"net_version","params":[],"id":1}' \
    http://localhost:8545

# Peer count
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}' \
    http://localhost:8545
```

## Service Management

```bash
# Start
sudo systemctl start linea-besu

# Stop
sudo systemctl stop linea-besu

# Restart
sudo systemctl restart linea-besu

# Status
sudo systemctl status linea-besu
```

## Logs

```bash
# Follow logs
sudo journalctl -u linea-besu -f

# Last 500 lines
sudo journalctl -u linea-besu -n 500

# Filter errors
sudo journalctl -u linea-besu | grep -i error
```

## Metrics

Access Prometheus metrics:
```bash
curl http://localhost:9545/metrics
```

Key metrics:
- `besu_blockchain_height`
- `besu_peers_connected_total`
- `besu_synchronizer_*`

## Docker Commands

```bash
# View logs
docker logs -f linea-node

# Restart
docker restart linea-node

# Shell access
docker exec -it linea-node /bin/bash
```

## Resources

- Docs: https://docs.linea.build/
- Explorer: https://lineascan.build/
- RPC: https://rpc.linea.build/
