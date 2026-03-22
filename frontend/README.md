# CrAIdle Frontend

## Wallet Integration with ethers.js and MetaMask

This frontend provides wallet connection functionality using ethers.js v6 and MetaMask.

## Features

- **Wallet Connection**: Connect to MetaMask wallet
- **Balance Display**: Shows connected wallet's ETH balance
- **Vault Interaction**: Deposit ETH to any vault contract address
- **Token Deployment**: Deploy ERC-20 tokens via AgentTokenFactory

## Running Locally

### Option 1: Simple HTTP Server

```bash
cd frontend
python3 -m http.server 8080
# or
npx serve .
```

Then open http://localhost:8080

### Option 2: With Local Blockchain

1. Start a local Hardhat node:
```bash
cd ..
npx hardhat node
```

2. Update `FACTORY_ADDRESS` in `index.html` with your deployed contract address

3. Open the frontend and connect to localhost network (Chain ID: 31337)

## Networks Supported

- Localhost (Chain ID: 31337)
- Base Sepolia (Chain ID: 84532)
- Base Mainnet (Chain ID: 8453)
- Sepolia (Chain ID: 11155111)
- Ethereum Mainnet (Chain ID: 1)

## Contract Addresses

Update these in the code for your deployment:

- `FACTORY_ADDRESS` - AgentTokenFactory contract address

## Usage

1. Click "Connect Wallet" to connect MetaMask
2. View your ETH balance
3. Enter a vault address to check balance or deposit
4. Use the token deployment form to create new ERC-20 tokens (0.01 ETH fee)
