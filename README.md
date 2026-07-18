# goat-erc8004-foundry

A Foundry template for **ERC-8004 agent identity + reputation on GOAT Network**. Register an agent, give and read feedback, on mainnet or testnet3 — with the addresses resolved per network so the same scripts work on both. Because GOAT is a Type-1 zkEVM, this is ordinary Foundry: no custom flags, no patched tooling.

Every address and function signature here was verified live against the deployed contracts on 2026-07-18. Both testnet registries are upgradeable proxies, so re-verify before relying on any value.

## Why this exists

Giving an agent an on-chain identity on GOAT means calling two registries — Identity (`register`) and Reputation (`giveFeedback` / `readFeedback`) — with the right addresses and the right ABI. This template gives you both, verified. The addresses are resolved per network from values checked live on-chain (`GoatRegistries.forChain(block.chainid)`), and the interfaces are transcribed from the deployed contracts' ABIs rather than from prose, so the details that are easy to miss are already right — `giveFeedback`'s `value` is `int128` and its tags are `string`. The result is a `register → giveFeedback → readFeedback` lifecycle that runs unchanged on mainnet (2345) and testnet3 (48816). Because GOAT is a Type-1 zkEVM, `foundry.toml` needs no custom flags or patched tooling — standard Solidity workflows deploy as-is, and this repo demonstrates that end to end.

## Verify it yourself — no wallet, no funds, one command

Every claim here is falsifiable in seconds. The fork tests are **read-only**: they fork the live chain and assert that the registries this template targets are real and correctly paired, so anyone can confirm the premise without a key or faucet funds.

```bash
forge test --fork-url goat_testnet3 -vv
forge test --fork-url goat_mainnet  -vv
```

The tests run against the actual deployed contracts — not mocks — so if the registries ever change they go red and double as a live tripwire on the addresses below. Scope: the fork tests prove the registries are live and correctly paired; the `register → giveFeedback → readFeedback` **write** path lives in `script/Lifecycle.s.sol` and needs a faucet-funded throwaway key, so it is not exercised in the fork tests.

## What ERC-8004 gives you on GOAT

- **Identity registry** — an ERC-721 contract. `register(agentURI)` mints a token; the token *is* the agent's on-chain identity.
- **Reputation registry** — `giveFeedback(...)` records attestations about an agent, keyed by its identity token; `readFeedback(...)` / `getSummary(...)` read them back.

A validation role exists in the ERC-8004 standard; this template does not touch it, and makes no claim about whether a validation registry is deployed on GOAT — check on-chain before assuming either way.

## Addresses (verified 2026-07-18)

| Network | Identity registry | Reputation registry |
|---|---|---|
| Mainnet (2345) | `0x8004A169FB4a3325136EB29fA0ceB6D2e539a432` | `0x8004BAa17C55a88189AE136b182e5fdA19dE9b63` |
| Testnet3 (48816) | `0x54B8d8E2455946f2A5B8982283f2359812e815ce` | `0xd9140951d8aE6E5F625a02F5908535e16e3af964` |

Verified live on-chain on 2026-07-18. `GoatRegistries.forChain(...)` resolves the identity registry that the Reputation registry is paired with on each network, so `giveFeedback` and `readFeedback` resolve against the right contract. Both testnet registries are upgradeable proxies, so re-verify before relying on any value.

## Quick start

```bash
forge install
forge build

# read-only: verify the registries are live and correctly paired (no wallet needed)
forge test --fork-url goat_testnet3 -vv
forge test --fork-url goat_mainnet  -vv

# full lifecycle: register -> giveFeedback -> readFeedback (needs a funded wallet)
cp .env.example .env      # then put a THROWAWAY key in it, or export PRIVATE_KEY in your shell
# fund it: https://bridge.testnet3.goat.network/faucet   (gas on GOAT is BTC)
forge script script/Lifecycle.s.sol --rpc-url goat_testnet3 --broadcast -vvvv
```

## Layout
- `src/IERC8004.sol` — verified registry interfaces. Note `giveFeedback`'s `value` is `int128` and its tags are `string` (a common thing to get wrong from the prose docs).
- `src/GoatRegistries.sol` — per-chain addresses, keyed by `block.chainid`; picks the paired identity registry.
- `script/Lifecycle.s.sol` — register → giveFeedback → readFeedback, chain-agnostic.
- `test/Registries.t.sol` — read-only fork tests: the registries are live and correctly paired on each network.

## Safety
Use a throwaway wallet funded only from the faucet. Never commit a key — `.env` is gitignored.
