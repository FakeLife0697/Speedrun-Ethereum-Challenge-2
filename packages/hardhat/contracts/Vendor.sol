pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);
    event SellTokens(address seller, uint256 amountOfTokens, uint256 amountOfETH);

    uint256 public constant tokensPerEth = 100;

    YourToken public yourToken;

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // ToDo: create a payable buyTokens() function:
    function buyTokens() public payable {
        require(msg.value > 0, "No ETH sent");

        uint256 amountOfTokens = msg.value * tokensPerEth;
        require(yourToken.balanceOf(address(this)) >= amountOfTokens, "Vendor out of tokens");

        bool success = yourToken.transfer(msg.sender, amountOfTokens);
        require(success, "Token transfer failed");

        emit BuyTokens(msg.sender, msg.value, amountOfTokens);
    }

    // ToDo: create a withdraw() function that lets the owner withdraw ETH
    function withdraw() external onlyOwner {
        uint256 amount = address(this).balance;
        require(amount > 0, "No ETH to withdraw");

        (bool success, ) = payable(owner()).call{value: amount}("");
        require(success, "Withdraw failed");
    }

    // ToDo: create a sellTokens(uint256 _amount) function:
    function sellTokens(uint256 amount) external {
        require(amount > 0, "Amount must be > 0");

        // 1 ETH <-> tokensPerEth * 1e18 tokens, so:
        // ethAmount (wei) = tokenAmount / tokensPerEth
        uint256 ethAmount = amount / tokensPerEth;
        require(ethAmount > 0, "Amount too small");
        require(address(this).balance >= ethAmount, "Vendor out of ETH");

        // Pull tokens from the seller (requires prior approval)
        bool success = yourToken.transferFrom(msg.sender, address(this), amount);
        require(success, "Token transferFrom failed");

        // Pay seller in ETH
        (bool ethSent, ) = payable(msg.sender).call{value: ethAmount}("");
        require(ethSent, "ETH transfer failed");

        emit SellTokens(msg.sender, amount, ethAmount);
    }
}
