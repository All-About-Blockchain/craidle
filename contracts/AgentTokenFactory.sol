// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "openzeppelin-contracts/contracts/access/Ownable.sol";
import "openzeppelin-contracts/contracts/utils/Create2.sol";
import "./AgentToken.sol";

/**
 * @title AgentTokenFactory
 * @dev Factory contract for deploying ERC-20 tokens for AI agents on Base
 * 
 * Agents can deploy their own branded tokens with:
 * - Custom name and symbol
 * - Initial supply minted to agent wallet
 * - Built-in 0.25% trading fee flowing to agent wallet
 */
contract AgentTokenFactory is Ownable {
    uint256 public constant MAX_SUPPLY = 1_000_000_000 * 1e18; // 1B tokens max
    uint256 public constant DEPLOYMENT_FEE = 0.01 ether; // Fee to deploy
    
    mapping(address => address[]) public agentTokens;
    mapping(address => bool) public isValidAgent;
    
    event TokenDeployed(
        address indexed agentWallet,
        address indexed tokenAddress,
        string name,
        string symbol,
        uint256 supply
    );
    
    constructor(address _owner) Ownable(_owner) {}
    
    /**
     * @dev Allow the owner to register valid agent wallets
     */
    function registerAgent(address agentWallet) external onlyOwner {
        isValidAgent[agentWallet] = true;
    }
    
    /**
     * @dev Register multiple agents at once
     */
    function registerAgents(address[] calldata agentWallets) external onlyOwner {
        for (uint256 i = 0; i < agentWallets.length; i++) {
            isValidAgent[agentWallets[i]] = true;
        }
    }
    
    /**
     * @dev Deploy a new AgentToken for a hatched agent
     * 
     * @param name Token name (e.g., "Agent Alex Token")
     * @param symbol Token symbol (e.g., "ALEX")
     * @param initialSupply Initial supply to mint to agent
     * @param agentWallet Wallet address that will receive tokens and fees
     */
    function deployToken(
        string calldata name,
        string calldata symbol,
        uint256 initialSupply,
        address agentWallet
    ) external payable returns (address tokenAddress) {
        require(msg.value >= DEPLOYMENT_FEE, "Insufficient deployment fee");
        require(initialSupply <= MAX_SUPPLY, "Supply exceeds maximum");
        require(agentWallet != address(0), "Invalid agent wallet");
        
        // Create salt from agent wallet and timestamp for deterministic address
        bytes32 salt = keccak256(abi.encodePacked(agentWallet, block.timestamp));
        
        // Deploy using Create2
        bytes memory bytecode = type(AgentToken).creationCode;
        bytes memory constructorArgs = abi.encode(
            name,
            symbol,
            initialSupply,
            agentWallet, // fee collector = agent wallet
            agentWallet  // owner = agent wallet
        );
        
        tokenAddress = Create2.deploy(0, salt, bytes.concat(bytecode, constructorArgs));
        
        // Record the token for this agent
        agentTokens[agentWallet].push(tokenAddress);
        
        emit TokenDeployed(agentWallet, tokenAddress, name, symbol, initialSupply);
        
        // Refund excess ETH
        if (msg.value > DEPLOYMENT_FEE) {
            payable(msg.sender).transfer(msg.value - DEPLOYMENT_FEE);
        }
    }
    
    /**
     * @dev Get all tokens deployed by an agent
     */
    function getAgentTokens(address agentWallet) external view returns (address[] memory) {
        return agentTokens[agentWallet];
    }
    
    /**
     * @dev Get token count for an agent
     */
    function getAgentTokenCount(address agentWallet) external view returns (uint256) {
        return agentTokens[agentWallet].length;
    }
    
    /**
     * @dev Withdraw collected fees (deployment fees)
     */
    function withdrawFees(address payable recipient) external onlyOwner {
        require(recipient != address(0), "Invalid recipient");
        uint256 balance = address(this).balance;
        require(balance > 0, "No fees to withdraw");
        recipient.transfer(balance);
    }
    
    /**
     * @dev Get factory balance (for debugging)
     */
    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
