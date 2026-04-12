#!/bin/bash
set -e

cat > /workspaces/hookmarket/packages/contracts/script/Deploy.s.sol << 'EOF'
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
EOF

PK=$(grep DEPLOYER_PRIVATE_KEY /workspaces/hookmarket/.env | cut -d= -f2)

cd /workspaces/hookmarket/packages/contracts

forge script script/Deploy.s.sol:DeployAntiMEVHook \
  --rpc-url https://testrpc.xlayer.tech \
  --broadcast \
  --private-key $PK
