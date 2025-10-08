// SPDX-Li cense-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe} from "../../script/Interactions.s.sol";
import {WithdrawFundMe} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe f;

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        //f = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        DeployFundMe deployer = new DeployFundMe();
        f = deployer.run();
        vm.deal(USER, STARTING_BALANCE); // Gives fake ETH to USER
    }

    function testUserCanFundInteractions() public {
        FundFundMe funder = new FundFundMe();
        funder.fundFundMe(address(f));
        
        WithdrawFundMe withdrawer = new WithdrawFundMe();
        withdrawer.withdrawFundMe(address(f));

        assertEq(address(funder).balance, 0);
    }
}