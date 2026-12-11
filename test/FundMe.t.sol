// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address user = makeAddr("user");

    function setUp() public {
        fundMe = new FundMe();
        vm.deal(user, 10 ether);
    }

    function testFundRecordsAmount() public {
        vm.prank(user);
        fundMe.fund{value: 1 ether}();
        assertEq(fundMe.amountFunded(user), 1 ether);
        assertEq(address(fundMe).balance, 1 ether);
    }

    function testFundWithZeroReverts() public {
        vm.prank(user);
        vm.expectRevert("send some ETH");
        fundMe.fund{value: 0}();
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.prank(user);
        fundMe.fund{value: 1 ether}();

        vm.prank(user);
        vm.expectRevert("only owner can withdraw");
        fundMe.withdraw();
    }

    function testOwnerWithdrawsEverything() public {
        vm.prank(user);
        fundMe.fund{value: 2 ether}();

        uint256 ownerBefore = address(this).balance;
        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(address(this).balance, ownerBefore + 2 ether);
        assertEq(fundMe.amountFunded(user), 0);
    }

    receive() external payable {}
}
