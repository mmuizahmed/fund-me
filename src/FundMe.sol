// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract FundMe {
    address public owner;

    mapping(address => uint256) public amountFunded;
    address[] public funders;

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    constructor() {
        owner = msg.sender;
    }

    function fund() public payable {
        require(msg.value > 0, "send some ETH");
        if (amountFunded[msg.sender] == 0) {
            funders.push(msg.sender);
        }
        amountFunded[msg.sender] += msg.value;
        emit Funded(msg.sender, msg.value);
    }

    function withdraw() public {
        require(msg.sender == owner, "only owner can withdraw");

        for (uint256 i = 0; i < funders.length; i++) {
            amountFunded[funders[i]] = 0;
        }
        delete funders;

        uint256 balance = address(this).balance;
        (bool success, ) = payable(owner).call{value: balance}("");
        require(success, "withdraw failed");
        emit Withdrawn(owner, balance);
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }
}
