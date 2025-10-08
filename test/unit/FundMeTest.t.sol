// SPDX-Li cense-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    uint256 tnumber = 1;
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

    function testMin() public {
        assertEq(f.MINIMUM_USD(), 5e18);
    }

    function testOwner() public {
        //console.log(f.i_owner(), msg.sender);
        assertEq(f.i_owner(), msg.sender);
    
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        f.fund();
    }

    function testFundU7pdatesFundedDataStructure() public {
        vm.prank(USER); // The next TX will be sent by USER
        f.fund{value: SEND_VALUE}();
        assertEq(f.getAddressToAmountFunded(USER), SEND_VALUE);
    }

    function testAddsFunderToArrayOfFunders() public {
        vm.prank(USER);
        f.fund{value: SEND_VALUE}();
        assertEq(f.getFunder(0), USER);
    }

    modifier funded() {
        vm.prank(USER);
        f.fund{value: SEND_VALUE}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.expectRevert();
        vm.prank(USER);
        f.withdraw();
    }

    function testWithdrawWithASingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = f.i_owner().balance;
        uint256 startingFundMeBalance = address(f).balance;

        // Act
        uint256 gasStart = gasleft();
        vm.txGasPrice(GAS_PRICE); // Sets gas price to 1 wei
        vm.prank(f.getOwner());
        f.withdraw();

        uint256 gasEnd = gasleft();
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        console.log(gasUsed);
        // Assert
        uint256 endingOwnerBalance = f.i_owner().balance;
        uint256 endingFundMeBalance = address(f).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testWithdrawFromMultipleFunders() public funded {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // vm.prank(address(i)); // Doesn't work, need to use makeAddr()
            hoax(address(i), SEND_VALUE); // Gives address(i) STARTING_BALANCE, then pranks as address(i)
            f.fund{value: SEND_VALUE}();
        }
        uint256 startingOwnerBalance = f.i_owner().balance;
        uint256 startingFundMeBalance = address(f).balance;

        // Act
        vm.startPrank(f.getOwner());
        f.withdraw();
        vm.stopPrank();

        // Assert
        assertEq(address(f).balance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            f.getOwner().balance
        );  
    }

    function testCheaperWithdrawFromMultipleFunders() public funded {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // vm.prank(address(i)); // Doesn't work, need to use makeAddr()
            hoax(address(i), SEND_VALUE); // Gives address(i) STARTING_BALANCE, then pranks as address(i)
            f.fund{value: SEND_VALUE}();
        }
        uint256 startingOwnerBalance = f.i_owner().balance;
        uint256 startingFundMeBalance = address(f).balance;

        // Act
        uint256 gasStart = gasleft();
        vm.txGasPrice(GAS_PRICE); // Sets gas price to 1 wei
        vm.prank(f.getOwner());
        f.cheaperWithdraw();
        uint256 gasEnd = gasleft();
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        console.log(gasUsed);
        
        // Assert
        assertEq(address(f).balance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            f.getOwner().balance
        );  
    }
}