// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title  Minimal ERC-8004 registry interfaces for GOAT Network
/// @notice Transcribed from the VERIFIED implementation ABIs on GOAT testnet3 (2026-07-18).
///         Identity impl 0xac9fcba5…, Reputation impl 0x38a70c04….
///         Re-verify against docs.goat.network/builders/erc-8004 before production use.
interface IIdentityRegistry {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);

    /// @notice Register a new agent; mints an ERC-721 identity token, returns its agentId.
    /// @param  agentURI URI of the agent card / metadata document.
    function register(string calldata agentURI) external returns (uint256 agentId);

    function ownerOf(uint256 tokenId) external view returns (address);
    function tokenURI(uint256 tokenId) external view returns (string memory);
    function getAgentWallet(uint256 agentId) external view returns (address);
    function setAgentURI(uint256 agentId, string calldata newURI) external;
}

interface IReputationRegistry {
    /// @notice The identity registry this reputation contract is paired with.
    ///         Feedback for an agentId only works if that id was minted here.
    function getIdentityRegistry() external view returns (address);

    /// @notice Record feedback for an agent.
    /// @dev    value is int128 and tags are string — verified against the live ABI.
    ///         Reverts ERC721NonexistentToken if agentId is not minted in the paired identity registry.
    function giveFeedback(
        uint256 agentId,
        int128 value,
        uint8 valueDecimals,
        string calldata tag1,
        string calldata tag2,
        string calldata endpoint,
        string calldata feedbackURI,
        bytes32 feedbackHash
    ) external;

    function readFeedback(uint256 agentId, address clientAddress, uint64 feedbackIndex)
        external
        view
        returns (int128 value, uint8 valueDecimals, string memory tag1, string memory tag2, bool revoked);

    function getLastIndex(uint256 agentId, address clientAddress) external view returns (uint64);

    function getSummary(uint256 agentId, address[] calldata clientAddresses, string calldata tag1, string calldata tag2)
        external
        view
        returns (uint64 count, int128 aggregate, uint8 valueDecimals);
}
