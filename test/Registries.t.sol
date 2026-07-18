// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IReputationRegistry} from "../src/IERC8004.sol";
import {GoatRegistries} from "../src/GoatRegistries.sol";

/// @notice Read-only fork tests — no wallet, no funds. They assert the registries this
///         template targets are live and correctly paired on each GOAT network, so
///         register -> giveFeedback -> readFeedback resolves against the right contracts.
///         Run: forge test --fork-url goat_testnet3 -vv   (and/or goat_mainnet)
contract RegistriesTest is Test {
    function _assertPaired(uint256 chainId) internal {
        GoatRegistries.Set memory reg = GoatRegistries.forChain(chainId);
        // The template's identity address is the one the reputation registry is paired with.
        assertEq(
            IReputationRegistry(reg.reputation).getIdentityRegistry(),
            reg.identity,
            "template identity must be the reputation registry's paired identity"
        );
        // Both are real, deployed contracts.
        assertGt(reg.identity.code.length, 0, "identity has code");
        assertGt(reg.reputation.code.length, 0, "reputation has code");
    }

    function test_Testnet3_Paired() public {
        vm.createSelectFork("goat_testnet3");
        _assertPaired(GoatRegistries.TESTNET3);
    }

    function test_Mainnet_Paired() public {
        vm.createSelectFork("goat_mainnet");
        _assertPaired(GoatRegistries.MAINNET);
    }
}
