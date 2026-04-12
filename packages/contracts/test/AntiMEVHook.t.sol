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
