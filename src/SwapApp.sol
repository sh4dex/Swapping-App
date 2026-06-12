// SPDX-License-Identifier: MIT

pragma solidity 0.8.33;

import {IV2Router02} from "./interfaces/IV2Router02.sol";
import {IERC20} from "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "../lib/openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol";

contract SwapApp {

    using SafeERC20 for IERC20;
    address public V2router02Address;

    /**
     * 
     * @param tokenIn Token that is given for the swap (needs to have balance in the account)
     * @param tokenOut Token provided as swap result
     * @param amountIn Amount of token token provided to execute the swap
     * @param amountOut Minimun amount that is gonna be accepted of the out token as swap result
     * @param to Address that is gonna have the result of tokens as result 
     */
    event SwapTokens(
        address indexed tokenIn, address indexed tokenOut, uint256 indexed amountIn, uint256 amountOut, address to
    );

    /**
     * @param v2Router02Address_ UniswapV2router02 address deployed on network
     */
    constructor(address v2Router02Address_) {
        V2router02Address = v2Router02Address_;
    }

    /**
     * 
     * @param amountIn_ Amount of token token provided to execute the swap
     * @param amountOutMin_ Minimun amount that is gonna be accepted of the out token as swap result
     * @param path_ Array of token addresses from every single pool to achive the ´in´ / ´out´ token
     * @param deadline_ Time limit for swap execution
     */
    function swapTokens(uint256 amountIn_, uint256 amountOutMin_, address[] memory path_, uint256 deadline_)
        external
        payable
    {
        IERC20(path_[0]).safeTransferFrom(msg.sender, address(this), amountIn_);
        IERC20(path_[0]).approve(V2router02Address, amountIn_);
        uint256[] memory amountOuts = IV2Router02(V2router02Address)
            .swapExactTokensForTokens(amountIn_, amountOutMin_, path_, msg.sender, deadline_);

        emit SwapTokens(path_[0], path_[path_.length - 1], amountIn_, amountOuts[amountOuts.length - 1], msg.sender);
    }
}
