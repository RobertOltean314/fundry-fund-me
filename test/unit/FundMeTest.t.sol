// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";

/*
    STORAGE (a.k.a the contract STACK)
    - basically the contract storage acts ast the stack for the contract
    very similar with how the real stack works for microcontrollers
    - variables are saved in the storage on a 32 bits addresses
    - dinamic variables (lists) are hashed and only the hash is saved in the storage
    (Myrckle tree ???)
    - constants are saved in the cotractrat's bytecode
*/

contract FundMeTest is Test {
    FundMe fundMe;

    HelperConfig helperConfig;
    address NEW_USER = makeAddr("new_user");
    uint256 constant MINIMUM_USD = 5e18;
    uint256 constant SEND_VALUE = 10 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
    }

    function testMinimumValueIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), MINIMUM_USD);
    }

    function testOwnerIsSender() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testIfSenderIsAddedInsideFounders() public {
        vm.deal(address(this), SEND_VALUE);
        fundMe.fund{value: MINIMUM_USD}();
        assertEq(fundMe.getFunderByIndex(0), address(this));
    }

    function testIfPriceFeedVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();

        if (block.chainid == 1) {
            assertEq(version, 6);
        } else {
            assertEq(version, 4);
        }
    }

    function testIfFundMeFailsWithoutEnoguhEth() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testIfOnlyOwnerCanWithdraw() public funded {
        vm.prank(NEW_USER);
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testWithdrawWithSingleFunder() public funded {
        // Arrage
        uint256 starterFunderBalance = fundMe.getOwner().balance;
        uint256 starterFundMeBalance = address(fundMe).balance; // balance can be used only on address types

        // Act
        //uint256 gasStart = gasleft();
        //vm.txGasPrice(GAS_PRICE);
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //uint256 gasEnd = gasleft();
        //uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        //console.log(gasUsed);

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            endingOwnerBalance,
            starterFunderBalance + starterFundMeBalance
        );
    }

    function testWithdrawWithMultipleFunders() public funded {
        // Arrange
        uint256 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 starterFunderBalance = fundMe.getOwner().balance;
        uint256 starterFundMeBalance = address(fundMe).balance;

        // Act
        vm.prank((fundMe.getOwner()));
        fundMe.withdraw();

        // Assert

        assertEq(address(fundMe).balance, 0);
        assertEq(
            starterFunderBalance + starterFundMeBalance,
            fundMe.getOwner().balance
        );
    }

    function testIfFundMeReceive() public {
        vm.deal(NEW_USER, SEND_VALUE);
        vm.prank(NEW_USER);

        (bool success, ) = address(fundMe).call{value: MINIMUM_USD}("");
        require(success, "Transaction failed");

        assertEq(fundMe.getFunderByIndex(0), NEW_USER);
        assertEq(fundMe.getAddressToAmountFunded(NEW_USER), MINIMUM_USD);
    }

    function testIfFundMeFallbacks() public {
        vm.deal(NEW_USER, SEND_VALUE);
        vm.prank(NEW_USER);

        (bool success, ) = address(fundMe).call{value: MINIMUM_USD}(
            "Some message to prock fallback"
        );
        require(success, "Transaction failed");

        assertEq(fundMe.getFunderByIndex(0), NEW_USER);
        assertEq(fundMe.getAddressToAmountFunded(NEW_USER), MINIMUM_USD);
    }

    modifier funded() {
        vm.deal(NEW_USER, SEND_VALUE);
        vm.prank(NEW_USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }
}
