// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title  GOAT ERC-8004 registry addresses, per network
/// @notice All addresses verified live on-chain on 2026-07-18. Both testnet registries are
///         upgradeable proxies, so re-verify before relying on any value.
library GoatRegistries {
    uint256 internal constant MAINNET  = 2345;
    uint256 internal constant TESTNET3 = 48816;

    struct Set {
        address identity;   // the identity registry the reputation registry is paired with
        address reputation;
    }

    function forChain(uint256 chainId) internal pure returns (Set memory s) {
        if (chainId == MAINNET) {
            s.identity   = 0x8004A169FB4a3325136EB29fA0ceB6D2e539a432;
            s.reputation = 0x8004BAa17C55a88189AE136b182e5fdA19dE9b63;
        } else if (chainId == TESTNET3) {
            // identity resolved on-chain via reputation.getIdentityRegistry() (verified 2026-07-18);
            // the fork tests assert this pairing still holds.
            s.identity   = 0x54B8d8E2455946f2A5B8982283f2359812e815ce;
            s.reputation = 0xd9140951d8aE6E5F625a02F5908535e16e3af964;
        } else {
            revert("GoatRegistries: unsupported chainId (use 2345 or 48816)");
        }
    }
}
