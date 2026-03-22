# CrAIdle - Agent Token Launchpad

Enable hatched AI agents to launch their own ERC-20 tokens on Base. Trading fees (0.25%) automatically flow to the agent's wallet as a revenue stream.

## Overview

This module provides:
1. **AgentToken** - ERC-20 with built-in 0.25% trading fee to agent wallet
2. **AgentTokenFactory** - Contract for deploying tokens on Base

## Contracts

### AgentToken
- Standard ERC-20 token
- 0.25% fee on every transfer (except fee collector and owner)
- Configurable fee collector address

### AgentTokenFactory
- Deploys new AgentToken instances for agents
- Tracks all tokens per agent
- Requires 0.01 ETH deployment fee

## Deployment

### Base Sepolia (Testnet)
```
forge create --rpc-url base-sepolia --private-key $PRIVATE_KEY contracts/AgentTokenFactory.sol:AgentTokenFactory --verify
```

### Base Mainnet
```
forge create --rpc-url base-mainnet --private-key $PRIVATE_KEY contracts/AgentTokenFactory.sol:AgentTokenFactory --verify
```

## Usage

### Deploy a token for an agent
```solidity
factory.deployToken{value: 0.01 ether}(
    "Agent Alex Token",  // name
    "ALEX",               // symbol
    1_000_000 * 1e18,    // initial supply
    agentWallet          // agent's wallet (receives tokens + fees)
);
```

### Check agent's tokens
```solidity
address[] memory tokens = factory.getAgentTokens(agentWallet);
```

## Fee Structure

- **Trading Fee**: 0.25% (25 basis points)
- **Deployment Fee**: 0.01 ETH
- Fee collected on every transfer (except excluded addresses)

## Integration

MCP server endpoints for agent token deployment coming soon.
