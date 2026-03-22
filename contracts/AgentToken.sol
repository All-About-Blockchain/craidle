// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import "openzeppelin-contracts/contracts/access/Ownable.sol";

/**
 * @title AgentToken
 * @dev ERC-20 token with configurable fee collection for agent revenue streams
 */
contract AgentToken is ERC20, Ownable {
    uint256 public constant FEE_BASIS_POINTS = 25; // 0.25% in basis points (25/10000)
    address public feeCollector;
    
    mapping(address => bool) public isExcludedFromFee;
    
    event FeeCollectorUpdated(address indexed newFeeCollector);
    
    constructor(
        string memory name,
        string memory symbol,
        uint256 initialSupply,
        address _feeCollector,
        address _owner
    ) ERC20(name, symbol) Ownable(_owner) {
        require(_feeCollector != address(0), "Fee collector cannot be zero address");
        feeCollector = _feeCollector;
        isExcludedFromFee[_feeCollector] = true;
        isExcludedFromFee[_owner] = true;
        
        _mint(_owner, initialSupply);
    }
    
    /**
     * @dev Update the fee collector address
     */
    function setFeeCollector(address newFeeCollector) external onlyOwner {
        require(newFeeCollector != address(0), "Cannot set zero address");
        isExcludedFromFee[feeCollector] = false;
        feeCollector = newFeeCollector;
        isExcludedFromFee[feeCollector] = true;
        emit FeeCollectorUpdated(newFeeCollector);
    }
    
    /**
     * @dev Hook that is called during any token transfer
     */
    function _update(address from, address to, uint256 amount) internal override {
        // Skip fee for minting (from == address(0)) and burning (to == address(0))
        if (from != address(0) && to != address(0)) {
            // Skip fee for excluded addresses
            if (!isExcludedFromFee[from] && !isExcludedFromFee[to]) {
                uint256 feeAmount = (amount * FEE_BASIS_POINTS) / 10000;
                if (feeAmount > 0) {
                    uint256 transferAmount = amount - feeAmount;
                    super._update(from, feeCollector, feeAmount);
                    super._update(from, to, transferAmount);
                    return;
                }
            }
        }
        super._update(from, to, amount);
    }
    
    /**
     * @dev Batch transfer (useful for airdrops, distributions)
     */
    function batchTransfer(address[] calldata recipients, uint256[] calldata amounts) external {
        require(recipients.length == amounts.length, "Length mismatch");
        require(recipients.length > 0, "Empty array");
        
        for (uint256 i = 0; i < recipients.length; i++) {
            transfer(recipients[i], amounts[i]);
        }
    }
}
