# Punters Contract

Bet on the moments that matter — horse racing, motorsport, and sports — powered by the Stellar blockchain

## Project Structure

```
punters-contract/
├── oddson-contract/          # Main contract crate
│   ├── src/
│   │   └── lib.rs           # Contract implementation
│   └── Cargo.toml           # Contract dependencies
├── contracts/                # Additional contracts (if needed)
├── shared/                   # Shared utilities and libraries
├── .cargo/
│   └── config.toml          # Wasm build configuration
└── README.md                 # This file
```

## Prerequisites

- Rust 1.70+ with `wasm32-unknown-unknown` target
- Soroban CLI
- Node.js (for deployment scripts, optional)

### Install Rust and Wasm Target

```bash
# Install Rust (if not already installed)
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Add Wasm target
rustup target add wasm32-unknown-unknown
```

### Install Soroban CLI

```bash
# Install Soroban CLI
cargo install soroban-cli

# Or download from GitHub releases
# https://github.com/stellar/soroban-cli/releases
```

## Build

### Build the Contract

```bash
# Navigate to contract directory
cd oddson-contract

# Build for Wasm target
cargo build --target wasm32-unknown-unknown --release

# The compiled contract will be at:
# target/wasm32-unknown-unknown/release/oddson_contract.wasm
```

### Build with Soroban CLI

```bash
# Using Soroban CLI (recommended)
soroban contract build

# This will create a .wasm file in the target directory
```

## Test

### Run Unit Tests

```bash
cd oddson-contract

# Run tests
cargo test

# Run tests with output
cargo test -- --nocapture
```

### Run Integration Tests with Soroban

```bash
# Install soroban-rpc for testing
cargo install soroban-rpc

# Run contract tests
soroban contract test
```

## Deployment

### Local Network Deployment

```bash
# Start local network
soroban network standalone

# Deploy contract
soroban contract deploy \
  --wasm target/wasm32-unknown-unknown/release/oddson_contract.wasm \
  --network standalone

# Note the contract ID for future interactions
```

### Testnet Deployment

```bash
# Configure testnet
soroban config network testnet

# Deploy to testnet
soroban contract deploy \
  --wasm target/wasm32-unknown-unknown/release/oddson_contract.wasm \
  --network testnet \
  --source YOUR_SECRET_KEY

# Fund contract (if needed)
soroban contract fund \
  --id CONTRACT_ID \
  --network testnet \
  --source YOUR_SECRET_KEY
```

### Mainnet Deployment

```bash
# Configure mainnet
soroban config network mainnet

# Deploy to mainnet (CAUTION: This costs real lumens)
soroban contract deploy \
  --wasm target/wasm32-unknown-unknown/release/oddson_contract.wasm \
  --network mainnet \
  --source YOUR_SECRET_KEY
```

## Contract Interaction

### Invoke Contract Methods

```bash
# Initialize contract
soroban contract invoke \
  --id CONTRACT_ID \
  --network standalone \
  --source YOUR_SECRET_KEY \
  initialize \
  --admin YOUR_ADDRESS

# Call hello function
soroban contract invoke \
  --id CONTRACT_ID \
  --network standalone \
  hello \
  --to "World"

# Get admin
soroban contract invoke \
  --id CONTRACT_ID \
  --network standalone \
  get_admin
```

### Using Contract Client in Rust

```rust
use soroban_sdk::{Address, Env, Symbol};

// In your tests or other contracts
let env = Env::default();
let contract_id = env.register_contract(None, OddsonContract);
let client = OddsonContractClient::new(&env, &contract_id);

// Initialize
let admin = Address::generate(&env);
client.initialize(&admin);

// Call methods
let result = client.hello(&Symbol::new(&env, "World"));
```

## Development Workflow

1. **Make Changes**: Edit contract code in `oddson-contract/src/lib.rs`
2. **Build**: `soroban contract build`
3. **Test**: `cargo test`
4. **Deploy**: `soroban contract deploy --wasm target/wasm32-unknown-unknown/release/oddson_contract.wasm`
5. **Test on Network**: Use `soroban contract invoke` to test functionality

## Troubleshooting

### Common Issues

- **Build fails**: Ensure you have the correct Rust toolchain and Wasm target
- **Memory errors**: Check `.cargo/config.toml` for proper memory configuration
- **Deployment fails**: Verify network configuration and account balance

### Useful Commands

```bash
# Check contract size
ls -lh target/wasm32-unknown-unknown/release/oddson_contract.wasm

# Optimize build size
cargo build --target wasm32-unknown-unknown --release

# Check contract interface
soroban contract inspect \
  --wasm target/wasm32-unknown-unknown/release/oddson_contract.wasm
```

## Resources

- [Soroban Documentation](https://soroban.stellar.org/)
- [Stellar SDK for Rust](https://github.com/stellar/rs-soroban-sdk)
- [Soroban Examples](https://github.com/stellar/soroban-examples)
- [Stellar Testnet Faucet](https://faucet.stellar.org/)

## License

This project is licensed under the MIT License - see the LICENSE file for details.
