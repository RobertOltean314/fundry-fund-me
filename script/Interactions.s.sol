// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 0.01 ether;

    /// @notice This function is used as a helper in the run() function, so we can interact with our contract without giving its address as a param
    /// @param mostRecentDeployed The address of the most recently deployed FundMe contract
    function fundFundMe(address mostRecentDeployed) public {
        vm.broadcast();
        FundMe(payable(mostRecentDeployed)).fund{value: SEND_VALUE}();
        console.log("Funded FundMe with a value of %s Ether", SEND_VALUE);
    }

    function run() external {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        fundFundMe(mostRecentDeployed);
    }
}

contract WithdrawFundMe is Script {
    uint256 constant SEND_VALUE = 0.01 ether;

    /// @notice This function is used as a helper in the run() function, so we can interact with our contract without giving its address as a param
    /// @param mostRecentDeployed The address of the most recently deployed FundMe contract
    function withdrawFundMe(address mostRecentDeployed) public {
        vm.broadcast();
        FundMe(payable(mostRecentDeployed)).withdraw();
    }

    function run() external {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        withdrawFundMe(mostRecentDeployed);
    }
}
