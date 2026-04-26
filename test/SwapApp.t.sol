// SPDX-License-Identifier: MIT

pragma solidity 0.8.33 ;

import "forge-std/Test.sol";
import {SwapApp} from "../src/SwapApp.sol";
import {IERC20} from  "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract SwapAppTesting is Test{

    SwapApp swapApp;
    address Router02Address = 0xeE567Fe1712Faf6149d80dA1E6934E354124CfE3; //sepolia
    //arbitrum: 0x4752ba5dbc23f44d87826276bf6fd6b1c372ad24
    address USDT = 0x93C5d30a7509E60871B77A3548a5BD913334cd35; //USDT addresss on sepolia testnet
    address user = 0x3FCA0FB0550a7569abA547e5769538EC3f223741; //Addres with WETH on sepolia testnet
    address WETH = 0xfFf9976782d46CC05630D1f6eBAb18b2324d6B14;

    function setUp() public {
        swapApp = new SwapApp(Router02Address);
    }

    /**
     * tested using fork of the https://arb1.arbitrum.io/rpc
     */
    function testDeployRouter() external view {
        assert(swapApp.V2router02Address() == Router02Address);
    } 


    /**
     * @notice WETH amount depends on real liquidity on sepolia network at time of
     *  testing is 0.021 WETH (there's not pool for DAI that's why Weth was used).
     */
    function testSwapTokensProperly() external {
        vm.startPrank(user);
        deal(USDT, user, 100_000 * 1e6); // 100,000 USDT
        uint256 amountIn = 100_000 * 1e6;
        uint256 amountOutMin = 2.1e16; // 0.021 WETH - 5% slippage
        IERC20(USDT).approve(address(swapApp), amountIn);
        uint256 deadline = block.timestamp + 1800; 
        address[] memory path = new address[](2);
        path[0] = USDT;
        path[1] = WETH;

        uint256 usdtBefore = IERC20(USDT).balanceOf(user);
        uint256 wethBefore = IERC20(WETH).balanceOf(user);
        swapApp.swapTokens(amountIn,amountOutMin,path,deadline);
        uint256 usdtAfter = IERC20(USDT).balanceOf(user);
        uint256 wethAfter = IERC20(WETH).balanceOf(user);

        assert(usdtBefore - usdtAfter == amountIn );
        assert(wethAfter - wethBefore >= amountOutMin);
        vm.stopPrank();
    }

    //TODO: Testing with multiple jumps
}