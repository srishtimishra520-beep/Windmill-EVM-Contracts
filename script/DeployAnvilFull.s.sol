// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

import { Script, console } from "forge-std/Script.sol";
import { VmSafe } from "forge-std/Vm.sol";
import { WindmillExchange } from "../src/core/WindmillExchange.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";

contract DeployAnvilFull is Script {
    address constant WETH_ADDR = 0x7b79995e5f793A07Bc00c21412e50Ecae098E7f9;
    address constant USDC_ADDR = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;

    address constant ACCOUNT0 = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
    address constant ACCOUNT1 = 0x70997970C51812dc3A010C7d01b50e0d17dc79C8;

    function _anvilRpc(string memory method, string memory params) private {
        // `anvil_setCode` returns JSON `null` and `anvil_setStorageAt` returns JSON `bool`,
        // neither of which is ABI-encoded as `bytes`, so ignore the raw return payload.
        (bool ok,) = address(vm).call(abi.encodeWithSignature("rpc(string,string)", method, params));
        require(ok, string.concat("RPC failed: ", method));
    }

    function _deployMockAt(
        address target,
        string memory name,
        string memory symbol,
        uint8 decimals,
        uint256 mintAmount
    ) private {
        vm.record();
        MockERC20 template = new MockERC20(name, symbol, decimals);
        template.mint(ACCOUNT0, mintAmount);
        template.mint(ACCOUNT1, mintAmount);
        (, bytes32[] memory writeSlots) = vm.accesses(address(template));

        bytes memory code = address(template).code;
        vm.etch(target, code);
        vm.copyStorage(address(template), target);

        if (vm.isContext(VmSafe.ForgeContext.ScriptBroadcast)) {
            _anvilRpc(
                "anvil_setCode",
                string.concat('["', vm.toString(target), '","', vm.toString(code), '"]')
            );
            for (uint256 i = 0; i < writeSlots.length; i++) {
                bytes32 slot = writeSlots[i];
                bytes32 value = vm.load(address(template), slot);
                _anvilRpc(
                    "anvil_setStorageAt",
                    string.concat(
                        '["',
                        vm.toString(target),
                        '","',
                        vm.toString(slot),
                        '","',
                        vm.toString(value),
                        '"]'
                    )
                );
            }
        }
    }

    function deploy(uint256 deployerKey) public returns (WindmillExchange exchange) {
        // Deploy template Mock tokens and copy bytecode + initialized storage to target addresses
        _deployMockAt(WETH_ADDR, "Wrapped Ether", "WETH", 18, 1_000_000 * 1e18);
        _deployMockAt(USDC_ADDR, "USD Coin", "USDC", 6, 1_000_000 * 1e6);

        vm.startBroadcast(deployerKey);

        // Deploy WindmillExchange
        exchange = new WindmillExchange(WETH_ADDR);

        vm.stopBroadcast();

        console.log("Deployed WETH Mock at:", WETH_ADDR);
        console.log("Deployed USDC Mock at:", USDC_ADDR);
        console.log("WindmillExchange deployed at:", address(exchange));
    }

    function run() external returns (WindmillExchange exchange) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        exchange = deploy(deployerKey);
    }
}
