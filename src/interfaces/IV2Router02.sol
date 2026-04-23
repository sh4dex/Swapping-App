// SPDX-License-Identifier: MIT

pragma solidity 0.8.33;

/**
     * Using uniswap v2 Router02 
     * @notice implementation available in: 
     * https://developers.uniswap.org/docs/protocols/v2/guides/swapping#swapexacttokensforeth
     */

interface IV2Router02 {

    /**
     * 
     * @param amountIn The amount of input tokens to send.
     * @param amountOutMin The minimum amount of output tokens that must be received 
     * for the transaction not to revert.
     * @param path An array of token addresses. path.length must be >= 2.
     *  Pools for each consecutive pair of addresses must exist and have liquidity.
     * @param to Recipient of the output tokens.
     * @param deadline Unix timestamp after which the transaction will revert.
     * Technical reference available in:
     * @notice https://docs.quickswap.exchange/technical-reference/smart-contracts/v2/router02#swapexacttokensfortokens
     */
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline)
    external returns (uint[] memory amounts);


    function removeLiquidity(
        address tokenA,
        address tokenB,
        uint liquidity,
        uint amountAMin,
        uint amountBMin,
        address to,
        uint deadline
    ) external returns (uint amountA, uint amountB);
    
}