// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {IIdentityRegistry, IReputationRegistry} from "../src/IERC8004.sol";
import {GoatRegistries} from "../src/GoatRegistries.sol";

/// @title  Full ERC-8004 agent lifecycle on GOAT: register -> giveFeedback -> readFeedback
/// @notice Runs against whichever GOAT network your --rpc-url points at (mainnet 2345 or testnet3 48816).
///         Addresses are resolved per chain by GoatRegistries, so the same script works on both.
///
/// Setup (never commit a key):
///   export PRIVATE_KEY=0x...   # a throwaway wallet, funded at https://bridge.testnet3.goat.network/faucet
///   forge script script/Lifecycle.s.sol --rpc-url goat_testnet3 --broadcast -vvvv
contract Lifecycle is Script {
    function run() external {
        GoatRegistries.Set memory reg = GoatRegistries.forChain(block.chainid);
        IIdentityRegistry identity = IIdentityRegistry(reg.identity);
        IReputationRegistry reputation = IReputationRegistry(reg.reputation);

        // Sanity: the reputation registry must be paired with the identity we register against,
        // otherwise giveFeedback reverts. GoatRegistries picks the paired one; assert it here.
        require(
            reputation.getIdentityRegistry() == reg.identity,
            "reputation not paired with identity - check GoatRegistries for this chain"
        );

        uint256 pk = vm.envUint("PRIVATE_KEY");
        address me = vm.addr(pk);
        vm.startBroadcast(pk);

        // 1. Register
        uint256 agentId = identity.register("ipfs://your-agent-card.json");
        console2.log("registered agentId:", agentId);
        console2.log("owner:", identity.ownerOf(agentId));

        // 2. Give feedback (value is int128; tags are strings)
        reputation.giveFeedback(
            agentId,
            int128(100),        // value
            0,                  // valueDecimals
            "quality",          // tag1
            "",                 // tag2
            "https://example/feedback",
            "",                 // feedbackURI
            bytes32(0)          // feedbackHash
        );
        console2.log("feedback recorded");

        // 3. Read it back
        uint64 idx = reputation.getLastIndex(agentId, me);
        (int128 value,, string memory tag1,, bool revoked) = reputation.readFeedback(agentId, me, idx);
        console2.log("read feedback value:", vm.toString(value));
        console2.log("tag1:", tag1, "revoked:", revoked);

        vm.stopBroadcast();
    }
}
