// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;
import {Script, console} from "forge-std/Script.sol";
import {AntiMEVHook} from "../src/AntiMEVHook.sol";
contract DeployAntiMEVHook is Script {
    function run() external returns (AntiMEVHook hook) {
        vm.startBroadcast();
        hook = new AntiMEVHook();
        vm.stopBroadcast();
        console.log("AntiMEVHook deployed at:", address(hook));
    }
}
