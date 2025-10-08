// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {FundMe} from "../src/FundMe.sol";
import {Script, console} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 0.01 ether;
    function fundFundMe(address mostRecentFundMe) public payable {
        vm.startBroadcast();

        FundMe(payable(mostRecentFundMe)).fund{value: SEND_VALUE}();
        console.log("Funded FundMe with %s", SEND_VALUE); 
        vm.stopBroadcast();
    }
    function run() external{
        address mostRecentFundMe = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        vm.startBroadcast();
        fundFundMe(mostRecentFundMe);
        vm.stopBroadcast();
    }
}

contract WithdrawFundMe is Script {
    uint256 constant SEND_VALUE = 0.01 ether;
    function withdrawFundMe(address mostRecentFundMe) public payable {
        vm.startBroadcast();
        FundMe(payable(mostRecentFundMe)).withdraw();
        vm.stopBroadcast();
    }
    function run() external{
        address mostRecentFundMe = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        vm.startBroadcast();
        withdrawFundMe(mostRecentFundMe);
        vm.stopBroadcast();
    }
}