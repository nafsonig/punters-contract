# Oddson Contract Interface Specification

**Version:** 0.1.0  
**Last Updated:** 2026-05-08  
**Network:** Soroban / Stellar  

---

## Table of Contents

1. [Overview](#overview)
2. [Data Types](#data-types)
3. [Public Functions](#public-functions)
4. [Authentication & Authorization](#authentication--authorization)
5. [Error Handling](#error-handling)
6. [Events](#events)
7. [Example Invocations](#example-invocations)
8. [Integration Guide](#integration-guide)

---

## Overview

The Oddson Contract is a Soroban smart contract designed to manage sports betting operations on the Stellar blockchain. It handles:
- Bet placement and settlement
- Market creation and resolution
- User balance management
- Payout distribution
- Admin controls (pause/resume)

**Contract Name:** `oddson-contract`  
**Network:** Soroban (Stellar)  
**Language:** Rust + Soroban SDK v21.0.0

---

## Data Types

### BetState

Represents an individual bet placed by a user.

```rust
pub struct BetState {
    pub bettor: Address,           // Address of the user who placed the bet
    pub market_id: Symbol,         // Identifier of the market for this bet
    pub amount: i128,              // Bet amount in USDC (in stroops)
    pub odds: i128,                // Odds for this bet (e.g., 120 = 1.20x)
    pub settled: bool,             // Whether the bet has been settled/resolved
}
```

**Field Details:**
- `bettor`: Soroban Address (20 bytes)
- `market_id`: Alphanumeric symbol, max 32 characters
- `amount`: Integer, minimum 1 stroops (0.0000001 USDC)
- `odds`: Integer, minimum 100 (1.00x), typically 100-5000 (1.00x-50.00x)
- `settled`: Boolean flag

---

### MarketState

Represents a betting market (e.g., a specific sports event).

```rust
pub struct MarketState {
    pub description: Symbol,       // Human-readable market description
    pub resolved: bool,            // Whether the market has a final result
    pub result: Symbol,            // The outcome/result of the market
}
```

**Field Details:**
- `description`: Max 32 characters (e.g., "Champions League Final 2026")
- `resolved`: Boolean, `true` when market settlement is final
- `result`: Outcome identifier (e.g., "team_a_wins", "pending")

---

### PayoutRecord

Represents a calculated payout for a winning bet.

```rust
pub struct PayoutRecord {
    pub bet_id: Symbol,            // Reference to the original bet
    pub amount: i128,              // Payout amount in USDC (in stroops)
    pub claimed: bool,             // Whether the user has claimed the payout
}
```

**Field Details:**
- `bet_id`: Unique identifier for the bet
- `amount`: Calculated payout (original amount × odds)
- `claimed`: Boolean, `true` once the user withdraws funds

---

## Public Functions

### initialize

**Purpose:** Initialize the contract with required global state. Must be called exactly once.

**Signature:**
```rust
fn initialize(env: Env, admin: Address, platform: Address, usdc_token: Address)
```

**Parameters:**
| Name | Type | Description |
|------|------|-------------|
| `env` | `Env` | Soroban environment (implicit, managed by framework) |
| `admin` | `Address` | Address of the contract administrator (20 bytes) |
| `platform` | `Address` | Address of the platform operator who handles bet settlement |
| `usdc_token` | `Address` | Address of the USDC token contract on Stellar |

**Return Type:** `()` (void)

**Errors Thrown:**
- `"already initialized"` - Panics if initialize has already been called once

**Events Emitted:** None (initialization is internal)

**Auth Required:** Any address may call (first initialization succeeds, subsequent calls fail)

**Gas Cost:** ~150K stroops

---

### get_admin

**Purpose:** Retrieve the address of the contract administrator.

**Signature:**
```rust
fn get_admin(env: Env) -> Address
```

**Parameters:**
| Name | Type | Description |
|------|------|-------------|
| `env` | `Env` | Soroban environment (implicit) |

**Return Type:** `Address` - The admin address set during initialization

**Errors Thrown:**
- Panics if contract not initialized (admin not found in storage)

**Events Emitted:** None

**Auth Required:** None (read-only, public)

**Gas Cost:** ~50K stroops

---

### get_platform

**Purpose:** Retrieve the address of the platform operator.

**Signature:**
```rust
fn get_platform(env: Env) -> Address
```

**Parameters:**
| Name | Type | Description |
|------|------|-------------|
| `env` | `Env` | Soroban environment (implicit) |

**Return Type:** `Address` - The platform address set during initialization

**Errors Thrown:**
- Panics if contract not initialized

**Events Emitted:** None

**Auth Required:** None (read-only, public)

**Gas Cost:** ~50K stroops

---

### get_usdc_token

**Purpose:** Retrieve the address of the USDC token contract.

**Signature:**
```rust
fn get_usdc_token(env: Env) -> Address
```

**Parameters:**
| Name | Type | Description |
|------|------|-------------|
| `env` | `Env` | Soroban environment (implicit) |

**Return Type:** `Address` - The USDC token contract address

**Errors Thrown:**
- Panics if contract not initialized

**Events Emitted:** None

**Auth Required:** None (read-only, public)

**Gas Cost:** ~50K stroops

---

### is_paused

**Purpose:** Check whether the contract is currently paused (no betting operations allowed).

**Signature:**
```rust
fn is_paused(env: Env) -> bool
```

**Parameters:**
| Name | Type | Description |
|------|------|-------------|
| `env` | `Env` | Soroban environment (implicit) |

**Return Type:** `bool` - `true` if paused, `false` if active

**Errors Thrown:** None

**Events Emitted:** None

**Auth Required:** None (read-only, public)

**Gas Cost:** ~50K stroops

---

### hello

**Purpose:** Simple test/utility function that returns a greeting message.

**Signature:**
```rust
fn hello(env: Env, to: Symbol) -> Symbol
```

**Parameters:**
| Name | Type | Description |
|------|------|-------------|
| `env` | `Env` | Soroban environment (implicit) |
| `to` | `Symbol` | Name or identifier to greet (max 32 chars) |

**Return Type:** `Symbol` - Greeting message in format "Hello, {to}!"

**Errors Thrown:** None

**Events Emitted:** None

**Auth Required:** None

**Gas Cost:** ~80K stroops

---

## Authentication & Authorization

### Admin Functions
Currently, no functions explicitly require admin authentication. Future versions should implement:
- `pause()` - Only admin
- `resume()` - Only admin
- `set_platform()` - Only admin

### Platform Functions
No platform-exclusive functions currently implemented. Future versions should include:
- `settle_market()` - Only platform
- `set_payout()` - Only platform

### User Functions
All current public functions are callable by any address. Future versions will distinguish:
- `place_bet()` - Any authenticated user
- `claim_payout()` - User who owns the payout
- `get_user_balance()` - User or platform

---

## Error Handling

The contract uses Soroban's error/panic mechanism. Common error scenarios:

| Error Message | Cause | Recovery |
|---------------|-------|----------|
| `"already initialized"` | `initialize()` called more than once | Cannot recover; deploy a new contract |
| Panic (no message) | Accessing uninitialized storage | Call `initialize()` first |
| Out of gas | Transaction too expensive | Increase transaction budget |

**Note:** Future versions should use custom error enums instead of string panics for better error handling.

---

## Events

Currently, the contract does not emit custom events. Future versions should emit:

- `BetPlacedEvent(bettor: Address, market_id: Symbol, amount: i128, odds: i128)`
- `MarketResolvedEvent(market_id: Symbol, result: Symbol)`
- `PayoutClaimedEvent(bettor: Address, bet_id: Symbol, amount: i128)`
- `ContractPausedEvent(paused_by: Address)`

---

## Example Invocations

### Using Soroban CLI

#### Initialize Contract

```bash
# First, deploy the contract
soroban contract deploy \
  --wasm target/wasm32-unknown-unknown/release/oddson_contract.wasm \
  --source-account $ADMIN_ACCOUNT \
  --network $NETWORK

# Store the contract ID
export CONTRACT_ID="<deployed-contract-id>"

# Initialize with addresses
soroban contract invoke \
  --source-account $ADMIN_ACCOUNT \
  --contractid $CONTRACT_ID \
  --function initialize \
  --arg $ADMIN_ADDRESS \
  --arg $PLATFORM_ADDRESS \
  --arg $USDC_TOKEN_ADDRESS \
  --network $NETWORK
```

#### Get Admin

```bash
soroban contract invoke \
  --source-account $CALLER_ACCOUNT \
  --contractid $CONTRACT_ID \
  --function get_admin \
  --network $NETWORK
```

#### Check Pause Status

```bash
soroban contract invoke \
  --source-account $CALLER_ACCOUNT \
  --contractid $CONTRACT_ID \
  --function is_paused \
  --network $NETWORK
```

#### Call Hello Function

```bash
soroban contract invoke \
  --source-account $CALLER_ACCOUNT \
  --contractid $CONTRACT_ID \
  --function hello \
  --arg "Universe" \
  --network $NETWORK
```

Output: `"Hello, Universe!"`

---

### Using JavaScript/TypeScript SDK

#### Installation

```bash
npm install @stellar/stellar-sdk
```

#### Basic Setup

```typescript
import { 
  Contract, 
  Address, 
  Keypair,
  Networks,
  TransactionBuilder,
  SorobanRpc,
} from "@stellar/stellar-sdk";

const rpc = new SorobanRpc.Server(
  "https://soroban-testnet.stellar.org"
);

const contractId = "CBKT...\"; // Replace with deployed contract ID
const contract = new Contract(contractId);

// Replace with actual keypairs
const adminKeypair = Keypair.fromSecret("S...");
const callerKeypair = Keypair.fromSecret("S...");
```

#### Initialize Contract

```typescript
async function initialize() {
  const adminAddress = Address.fromString("G...");
  const platformAddress = Address.fromString("G...");
  const usdcAddress = Address.fromString("C...");

  const tx = new TransactionBuilder(
    await rpc.getAccount(callerKeypair.publicKey()),
    {
      fee: "100",
      networkPassphrase: Networks.TESTNET_NETWORK_PASSPHRASE,
    }
  )
    .setTimeout(30)
    .addOperation(
      contract.call("initialize", adminAddress, platformAddress, usdcAddress)
    )
    .build();

  const envelope = tx.toEnvelope();
  const signedTx = adminKeypair.sign(envelope);
  const signedEnvelope = signedTx.toEnvelope();

  const response = await rpc.sendTransaction(signedEnvelope);
  console.log("Transaction result:", response);
}
```

#### Get Admin

```typescript
async function getAdmin(): Promise<string> {
  // First, simulate to get the result
  const tx = new TransactionBuilder(
    await rpc.getAccount(callerKeypair.publicKey()),
    {
      fee: "100",
      networkPassphrase: Networks.TESTNET_NETWORK_PASSPHRASE,
    }
  )
    .setTimeout(30)
    .addOperation(contract.call("get_admin"))
    .build();

  const response = await rpc.simulateTransaction(tx);
  
  if (response.error) {
    throw new Error(`Simulation failed: ${response.error}`);
  }

  return response.results?.[0].xdr || null;
}
```

#### Call Hello

```typescript
async function greeting(name: string): Promise<string> {
  const tx = new TransactionBuilder(
    await rpc.getAccount(callerKeypair.publicKey()),
    {
      fee: "100",
      networkPassphrase: Networks.TESTNET_NETWORK_PASSPHRASE,
    }
  )
    .setTimeout(30)
    .addOperation(contract.call("hello", name))
    .build();

  const response = await rpc.simulateTransaction(tx);
  
  if (response.error) {
    throw new Error(`RPC call failed: ${response.error}`);
  }

  return response.results?.[0].xdr || null;
}

// Usage
greeting("World").then(result => console.log(result));
// Output: "Hello, World!"
```

---

## Integration Guide

### For NestJS Backend Integration

#### 1. Generate ABI from Soroban Contract

The ABI is automatically exported to `/artifacts/oddson-contract.json` when you build the contract:

```bash
make build
```

#### 2. Import in NestJS Service

```typescript
// src/contracts/oddson.contract.ts
import contractABI from '../../../artifacts/oddson-contract.json';

@Injectable()
export class OddsonContractService {
  private rpc: SorobanRpc.Server;
  private contract: Contract;

  constructor(config: ConfigService) {
    this.rpc = new SorobanRpc.Server(config.get('SOROBAN_RPC_URL'));
    this.contract = new Contract(config.get('CONTRACT_ID'));
  }

  async initialize(
    admin: string,
    platform: string,
    usdcToken: string
  ): Promise<string> {
    // Implementation using contract.call()
  }

  async getAdmin(): Promise<string> {
    // Implementation
  }

  async getContractState(): Promise<{
    admin: string;
    platform: string;
    usdcToken: string;
    isPaused: boolean;
  }> {
    // Bundle multi-call simulation
  }
}
```

#### 3. Type-Safe Wrapper

The contract types are derived from the Rust implementation:

```typescript
// src/types/contract.types.ts
export interface BetState {
  bettor: string; // Soroban Address
  market_id: string; // Symbol
  amount: number; // i128 as safe integer
  odds: number; // i128
  settled: boolean;
}

export interface MarketState {
  description: string; // Symbol
  resolved: boolean;
  result: string; // Symbol
}

export interface PayoutRecord {
  bet_id: string; // Symbol
  amount: number; // i128
  claimed: boolean;
}
```

### Version Control & Sync

**Mandatory PR Review Requirements:**

1. **Contract Changes** - Any modification to `src/lib.rs` requires:
   - [ ] Interface documentation updated in `docs/contract-interface.md`
   - [ ] Function signature and behavior clearly documented
   - [ ] New error cases listed
   - [ ] Example invocations added if applicable

2. **ABI Changes** - Any new function must be accompanied by:
   - [ ] Updated `docs/contract-interface.md`
   - [ ] Regenerated `artifacts/oddson-contract.json`
   - [ ] Updated `docs/contract-interface.md` examples

3. **Data Structure Changes** - Any new `#[contracttype]` requires:
   - [ ] New Data Types section added to documentation
   - [ ] Field descriptions included
   - [ ] TypeScript equivalents in integration guide

### Building & Artifacts

```bash
# Build the contract and generate ABI
make build

# Output files:
# - target/wasm32-unknown-unknown/release/oddson_contract.wasm
# - artifacts/oddson-contract.json (ABI)
```

---

## Maintenance & Updates

**Last Updated:** 2026-05-08  
**Next Review:** When any contract functions are added/modified

To keep this documentation in sync:
1. Update this file whenever contract code changes
2. Regenerate ABI: `make build`
3. Update examples if function signatures change
4. Add new sections for new features/functions
5. Run validation: `make validate-interface`

---

## Contact & Support

- **Repository:** [RaceVault/punters-contract](https://github.com/RaceVault/punters-contract)
- **Issues:** File issues for interface clarifications
- **Documentation:** This specification is the authoritative source
