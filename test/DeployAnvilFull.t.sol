// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

import { Test } from "forge-std/Test.sol";
import { DeployAnvilFull } from "../script/DeployAnvilFull.s.sol";
import { WindmillExchange } from "../src/core/WindmillExchange.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";

contract DeployAnvilFullTest is Test {
    address private constant WETH_ADDR = 0x7b79995e5f793A07Bc00c21412e50Ecae098E7f9;
    address private constant USDC_ADDR = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;
    address private constant ACCOUNT0 = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
    address private constant ACCOUNT1 = 0x70997970C51812dc3A010C7d01b50e0d17dc79C8;
    uint256 private constant TEST_DEPLOYER_KEY =
        0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

    DeployAnvilFull private deployScript;

    function setUp() public {
        deployScript = new DeployAnvilFull();
    }

    function test_deploy_initializesTokenMetadataDecimalsAndBalances() public {
        WindmillExchange exchange = deployScript.deploy(TEST_DEPLOYER_KEY);

        assertEq(exchange.WETH(), WETH_ADDR);

        MockERC20 weth = MockERC20(WETH_ADDR);
        assertEq(weth.name(), "Wrapped Ether");
        assertEq(weth.symbol(), "WETH");
        assertEq(weth.decimals(), 18);
        assertEq(weth.balanceOf(ACCOUNT0), 1_000_000 * 1e18);
        assertEq(weth.balanceOf(ACCOUNT1), 1_000_000 * 1e18);

        MockERC20 usdc = MockERC20(USDC_ADDR);
        assertEq(usdc.name(), "USD Coin");
        assertEq(usdc.symbol(), "USDC");
        assertEq(usdc.decimals(), 6);
        assertEq(usdc.balanceOf(ACCOUNT0), 1_000_000 * 1e6);
        assertEq(usdc.balanceOf(ACCOUNT1), 1_000_000 * 1e6);
    }
}
