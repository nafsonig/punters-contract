# Punters Contract

Bet on the moments that matter — horse racing, motorsport, and sports — powered by the Stellar blockchain.

## Project Structure

```
punters-contract/
├── oddson-contract/          # Main contract crate
│   ├── src/lib.rs            # Contract implementation
│   └── Cargo.toml
├── .cargo/config.toml        # Wasm build configuration
├── docs/                     # Architecture and storage documentation
│   ├── architecture.md
│   └── storage-schema.md
├── Makefile                  # Build, test, and deploy targets
└── README.md
```

## Prerequisites

- Rust 1.70+ with `wasm32-unknown-unknown` target
- Stellar CLI (`stellar`) — the current name for the Soroban CLI

### Install Rust and Wasm Target

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup target add wasm32-unknown-unknown
```

### Install Stellar CLI

```bash
cargo install stellar-cli --features opt
```

Verify:

```bash
stellar --version
```

> The Stellar CLI was previously called `soroban-cli`. All commands use `stellar` going forward.

## Build

```bash
make build          # compile to WASM
make optimize       # compile + optimize WASM size
```

The compiled artifact is at:
`target/wasm32-unknown-unknown/release/oddson_contract.wasm`

## Test

### Unit tests (local sandbox — no network required)

Soroban's `soroban-sdk` ships a built-in test environment (`Env::default()`) that simulates the ledger locally. No running node is needed.

```bash
make test
# or directly:
cd oddson-contract && cargo test
```

### Inspect contract interface

```bash
stellar contract inspect --wasm target/wasm32-unknown-unknown/release/oddson_contract.wasm
```

## Testnet Setup

### 1. Add testnet network config

```bash
stellar network add \
  --rpc-url https://soroban-testnet.stellar.org \
  --network-passphrase "Test SDF Network ; September 2015" \
  testnet
```

Or use the Makefile shortcut (also creates and funds a `default` identity):

```bash
make setup-testnet
```

### 2. Create a test identity

```bash
stellar keys generate --network testnet my-account
stellar keys address my-account   # prints the public key
```

### 3. Fund via Friendbot

Friendbot is the Stellar testnet faucet — it sends 10,000 test XLM to any new account.

```bash
# Using the Makefile:
make fund-account ADDRESS=<YOUR_PUBLIC_KEY>

# Or directly:
curl "https://friendbot.stellar.org?addr=<YOUR_PUBLIC_KEY>"

# Or via Stellar CLI:
stellar keys fund my-account --network testnet
```

## Deployment

### Deploy to Testnet

```bash
make deploy-testnet SOURCE=my-account
```

Note the contract ID printed on success — you'll need it for `invoke`.

### Deploy to Mainnet

```bash
make deploy-mainnet SOURCE=my-account
```

> **Caution:** mainnet deployment costs real XLM. The Makefile adds a 3-second warning pause.

## Contract Interaction

```bash
# Initialize the contract
make invoke CONTRACT_ID=<id> ARGS="initialize --admin <ADDRESS>"

# Call hello
make invoke CONTRACT_ID=<id> ARGS="hello --to World"

# Get admin
make invoke CONTRACT_ID=<id> ARGS="get_admin"
```

Override network or source as needed:

```bash
make invoke CONTRACT_ID=<id> NETWORK=mainnet SOURCE=my-account ARGS="get_admin"
```

## Makefile Targets

| Target           | Description                                                   |
| ---------------- | ------------------------------------------------------------- |
| `build`          | Compile contract to WASM                                      |
| `optimize`       | Compile + optimize WASM                                       |
| `test`           | Run unit tests                                                |
| `setup-testnet`  | Add testnet config, create & fund `default` identity          |
| `fund-account`   | Fund an address via Friendbot (`ADDRESS=` required)           |
| `deploy-testnet` | Deploy optimized WASM to testnet                              |
| `deploy-mainnet` | Deploy optimized WASM to mainnet                              |
| `invoke`         | Invoke a contract function (`CONTRACT_ID=`, `ARGS=` required) |

## Using the Contract Client in Rust Tests

```rust
use soroban_sdk::{Address, Env, symbol_short};

let env = Env::default();
let contract_id = env.register_contract(None, OddsonContract);
let client = OddsonContractClient::new(&env, &contract_id);

let admin = Address::generate(&env);
client.initialize(&admin);
assert_eq!(client.get_admin(), admin);
```

## Troubleshooting

- **Build fails**: confirm `wasm32-unknown-unknown` target is installed (`rustup target list --installed`)
- **Deployment fails**: check account balance (`stellar account show --network testnet my-account`) and re-run `make fund-account`
- **`stellar` not found**: install with `cargo install stellar-cli --features opt`

## Resources

- [Stellar CLI docs](https://developers.stellar.org/docs/tools/developer-tools/cli/stellar-cli)
- [Soroban / Smart Contracts docs](https://developers.stellar.org/docs/build/smart-contracts/overview)
- [Stellar Testnet Faucet (Friendbot)](https://friendbot.stellar.org)
- [rs-soroban-sdk](https://github.com/stellar/rs-soroban-sdk)

## License

MIT — see [LICENSE](LICENSE).
