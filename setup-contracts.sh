#!/bin/bash
set -e
cd /workspaces/hookmarket/packages/contracts

rm -f src/Counter.sol test/Counter.t.sol script/Counter.s.sol

cat > foundry.toml << 'EOF'
[profile.default]
src = "src"
out = "out"
libs = ["lib"]
solc_version = "0.8.26"
optimizer = true
optimizer_runs = 200

[rpc_endpoints]
xlayer_testnet = "https://testrpc.xlayer.tech"
EOF

cat > src/AntiMEVHook.sol << 'EOF'
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract AntiMEVHook {
    address public immutable owner;
    uint256 public immutable deployBlock;
    uint256 public constant COOLDOWN_BLOCKS = 1;

    mapping(address => uint256) public lastSwapBlock;
    mapping(bytes32 => bool) public protectedPools;

    event PoolProtected(bytes32 indexed poolId, address indexed registrar);
    event SwapValidated(address indexed trader, bytes32 indexed poolId, uint256 blockNumber);
    event SwapRejected(address indexed trader, bytes32 indexed poolId, string reason);

    error FirstBlockTradeBlocked();
    error CooldownNotElapsed();

    constructor() {
        owner = msg.sender;
        deployBlock = block.number;
    }

    function protectPool(bytes32 poolId) external {
        protectedPools[poolId] = true;
        emit PoolProtected(poolId, msg.sender);
    }

    function beforeSwap(address trader, bytes32 poolId) external returns (bool) {
        if (!protectedPools[poolId]) return true;
        if (block.number == deployBlock) {
            emit SwapRejected(trader, poolId, "first-block");
            revert FirstBlockTradeBlocked();
        }
        uint256 last = lastSwapBlock[trader];
        if (last != 0 && block.number < last + COOLDOWN_BLOCKS) {
            emit SwapRejected(trader, poolId, "cooldown");
            revert CooldownNotElapsed();
        }
        lastSwapBlock[trader] = block.number;
        emit SwapValidated(trader, poolId, block.number);
        return true;
    }

    function hookMetadata() external pure returns (string memory, string memory, string memory) {
        return ("AntiMEVHook", "Blocks first-block trades and enforces swap cooldown.", "0.1.0");
    }
}
EOF

cat > script/Deploy.s.sol << 'EOF'
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Script, console} from "forge-std/Script.sol";
import {AntiMEVHook} from "../src/AntiMEVHook.sol";

contract DeployAntiMEVHook is Script {
    function run() external returns (AntiMEVHook hook) {
        uint256 pk = vm.envUint("DEPLOYER_PRIVATE_KEY");
        vm.startBroadcast(pk);
        hook = new AntiMEVHook();
        vm.stopBroadcast();
        console.log("AntiMEVHook deployed at:", address(hook));
        console.log("Deploy block:", hook.deployBlock());
    }
}
EOF

cat > test/AntiMEVHook.t.sol << 'EOF'
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test} from "forge-std/Test.sol";
import {AntiMEVHook} from "../src/AntiMEVHook.sol";

contract AntiMEVHookTest is Test {
    AntiMEVHook hook;
    bytes32 constant POOL = keccak256("USDC/ETH");

    function setUp() public {
        hook = new AntiMEVHook();
        vm.roll(block.number + 10);
    }

    function testProtectPool() public {
        hook.protectPool(POOL);
        assertTrue(hook.protectedPools(POOL));
    }

    function testBeforeSwapSucceeds() public {
        hook.protectPool(POOL);
        assertTrue(hook.beforeSwap(address(0xBEEF), POOL));
    }

    function testCooldownBlocks() public {
        hook.protectPool(POOL);
        hook.beforeSwap(address(0xBEEF), POOL);
        vm.expectRevert(AntiMEVHook.CooldownNotElapsed.selector);
        hook.beforeSwap(address(0xBEEF), POOL);
    }
}
EOF

echo "✅ 合约文件生成完毕"
ls -la src/ script/ test/
