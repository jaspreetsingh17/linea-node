# Linea Node Deployment

Complete guide for deploying a Linea full node.

## Overview

Linea is a zkEVM Layer 2 rollup by Consensys, using zero-knowledge proofs for Ethereum scaling. This guide covers running a Linea full node.

## Requirements

- Ubuntu 22.04 LTS or Debian 12
- 8 CPU cores
- 16GB RAM
- 500GB NVMe SSD
- Stable network connection
- Ethereum L1 RPC endpoint (optional for full verification)

## Architecture

```
+------------------+
|   Linea Besu     |
|  (Execution)     |
+--------+---------+
         |
+--------+---------+
|   linea-sequencer|
|   (Consensus)    |
+--------+---------+
         |
+--------+---------+
|   Ethereum L1    |
+------------------+
```

## Quick Start

```bash
git clone https://github.com/jaspreetsingh17/linea-node.git
cd linea-node
chmod +x scripts/install.sh
./scripts/install.sh
```

## Directory Structure

```
.
├── config/
│   └── linea-besu.toml
├── scripts/
│   ├── install.sh
│   ├── start.sh
│   ├── download-snapshot.sh
│   └── monitor.sh
├── docker/
│   └── docker-compose.yml
├── systemd/
│   └── linea-besu.service
└── docs/
    └── troubleshooting.md
```

## Node Types

### Full Node
- Syncs blockchain state
- Serves JSON-RPC
- Validates transactions

### Archive Node
- Complete historical state
- Higher storage requirements

## Ports

| Port | Purpose |
|------|---------|
| 8545 | HTTP JSON-RPC |
| 8546 | WebSocket |
| 30303 | P2P |
| 9545 | Metrics |

## Network Information

- Chain ID: 59144
- Native Token: ETH
- Block Time: ~2-3 seconds

## License

MIT License
