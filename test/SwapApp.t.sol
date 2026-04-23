// SPDX-License-Identifier: MIT

pragma solidity 0.8.33 ;

import "forge-std/Test.sol";
import {SwapApp} from "../src/SwapApp.sol";

contract SwapAppTesting is Test{

    SwapApp swapApp;
    address Router02Address = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D;

    function setUp() public {
        swapApp = new SwapApp(Router02Address);
    }

    /**
     * tested using fork of the https://arb1.arbitrum.io/rpc
     */
    function testDeployRouter() external view {
        assert(swapApp.V2router02Address() == Router02Address);
    } 

    //TODO: implement swap tokens in fork
    function testSwapTokensProperly() external {
        
    }
}