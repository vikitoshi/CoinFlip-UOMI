// contracts/Faucet.sol
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract Faucet is Ownable {
    IERC20 public token;
    uint256 public dripAmount = 100 * 10**18; // Memberikan 100 GMTK
    mapping(address => uint256) public lastRequestTime;
    uint256 public cooldown = 1 minutes;

    event TokensDripped(address indexed recipient, uint256 amount);

    constructor(address tokenAddress) Ownable(msg.sender) {
        token = IERC20(tokenAddress);
    }

    function requestTokens() public {
        require(block.timestamp >= lastRequestTime[msg.sender] + cooldown, "Cooldown period not over yet.");
        require(token.balanceOf(address(this)) >= dripAmount, "Faucet is empty, please refill.");

        lastRequestTime[msg.sender] = block.timestamp;
        token.transfer(msg.sender, dripAmount);

        emit TokensDripped(msg.sender, dripAmount);
    }

    // Fungsi untuk mengisi ulang Faucet
    function refillFaucet(uint256 amount) public onlyOwner {
        require(token.transferFrom(msg.sender, address(this), amount), "Refill failed.");
    }

    // Fungsi untuk menarik sisa token oleh owner
    function withdraw() public onlyOwner {
        token.transfer(owner(), token.balanceOf(address(this)));
    }
}