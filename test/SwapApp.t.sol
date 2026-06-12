// SPDX-License-Identifier: MIT

pragma solidity 0.8.33;

import "forge-std/Test.sol";
import {SwapApp} from "../src/SwapApp.sol";
import {IERC20} from "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract SwapAppTesting is Test {


    SwapApp swapApp;
    address Router02Address = 0xeE567Fe1712Faf6149d80dA1E6934E354124CfE3; //sepolia
    /**
     * @dev Fork-tested contract, ensure that the user address that you are going to use to perform
     * the test at the moment of forking have ´tokenIn´ balance, otherwise transaction will revert
     * In this case: for sepolia: wss://ethereum-sepolia-rpc.publicnode.com
     */
    //arbitrum: 0x4752ba5dbc23f44d87826276bf6fd6b1c372ad24
    //USDT do not officially exist on sepolia because they do not deploy opn testnets (that's why we are using USDC)
    address USDC = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238; //USDT address on sepolia testnet  
    address user = 0x3FCA0FB0550a7569abA547e5769538EC3f223741; //Addres with USDC on sepolia testnet (replace your user with balance)
    address WETH = 0xfFf9976782d46CC05630D1f6eBAb18b2324d6B14; //WETH addresss on sepolia testnet

    function setUp() public {
        swapApp = new SwapApp(Router02Address);
    }

    /**
     * tested using fork of the https://arb1.arbitrum.io/rpc
     * using forge test --fork-url [RPC_URL] --match-test [Test] -vvv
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
        uint256 amountIn = 5 * 1e6;
        uint256 amountOutMin = 0.0001 * 1e18;
        IERC20(USDC).approve(address(swapApp), amountIn);
        //using block.timestamp just jor testing: it should be the unix timestamp for real cases. Eg: 1781226652
        uint256 deadline = block.timestamp + 1800;
        address[] memory path = new address[](2);
        path[0] = USDC;
        path[1] = WETH;

        uint256 usdtBefore = IERC20(USDC).balanceOf(user);
        uint256 wethBefore = IERC20(WETH).balanceOf(user);
        swapApp.swapTokens(amountIn, amountOutMin, path, deadline);
        uint256 usdtAfter = IERC20(USDC).balanceOf(user);
        uint256 wethAfter = IERC20(WETH).balanceOf(user);

        assert(usdtBefore - usdtAfter == amountIn);
        assert(wethAfter - wethBefore >= amountOutMin);
        vm.stopPrank();
    }

    //TODO: Testing with multiple jumps
}
