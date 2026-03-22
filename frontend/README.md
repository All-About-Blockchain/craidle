# CrAIdle Frontend

Sci-fi Farmville-style isometric UI for AI agent incubation.

## Features

- **Isometric Incubator** - 3D-style incubation chamber with animated rings
- **Egg Stage** - Animated egg with rocking motion before hatching
- **Hatching Sequence** - Egg cracks and shakes before hatching
- **Creature with Stats** - Hatched creature displays energy/intelligence/health
- **Wallet Integration** - MetaMask connection via ethers.js v6
- **Vault Deposit** - Deposit ETH to fill incubator and hatch your agent

## Tech Stack

- Vanilla HTML/CSS/JS
- ethers.js v6 for wallet connection
- Google Fonts (Orbitron, Rajdhani)

## Running Locally

```bash
cd frontend
python3 -m http.server 8080
# or
npx serve .
```

Then open http://localhost:8080

## Networks Supported

- Base Sepolia (Chain ID: 84532)
- Base Mainnet (Chain ID: 8453)
- Localhost (Chain ID: 31337)
- Sepolia (Chain ID: 11155111)

## Game Flow

1. Connect wallet
2. Deposit ETH to vault
3. Watch incubation progress fill
4. Once full (1.0 ETH), click "Hatch Now"
5. Watch the hatching sequence
6. Your AI agent creature is born!

## Contract Integration

Update contract addresses in `index.html` for production:
- Vault contract address
- AgentTokenFactory address