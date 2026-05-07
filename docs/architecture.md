# Contract Architecture Design

> Covers issue #3 acceptance criteria for the `punters-contract` Soroban smart contract on Stellar.

---

## 1. Single Contract vs. Multi-Contract Approach

**Decision: Multi-contract with a core hub + satellite contracts.**

| Contract | Responsibility |
|---|---|
| `PuntersCore` | Admin, registry, upgrade authority |
| `BettingPool` | Bet placement, settlement, payouts |
| `OracleAdapter` | Race/event result ingestion |
| `Treasury` | Fee collection, withdrawal |

**Rationale:**
- Soroban has a 64 KB Wasm size limit; splitting avoids hitting it as logic grows.
- Satellite contracts can be upgraded independently without touching the core.
- `PuntersCore` acts as the single source of truth for contract addresses, preventing stale references.
- Cross-contract calls use `invoke_contract` with explicit auth; each contract enforces its own access rules.

---

## 2. Data Storage Design

Soroban offers three storage tiers. Choices are made per data type:

| Data | Storage Type | Rationale |
|---|---|---|
| Admin / operator addresses | `instance` | Lives as long as the contract; small, frequently read |
| Contract registry (satellite addresses) | `instance` | Must always be available |
| Active bet records | `persistent` | Must survive ledger expiry; extended on write |
| Settled / historical bets | `temporary` | Can be pruned after settlement window |
| Race/event metadata | `persistent` | Required for settlement; extended on oracle update |
| User nonce / replay guard | `temporary` | Short-lived; expires naturally |

**Key conventions:**
- All `persistent` entries call `env.storage().persistent().extend_ttl(key, threshold, extend_to)` on every write.
- Storage keys are typed enums (`DataKey`) to avoid collisions and enable exhaustive matching.

```rust
#[derive(Clone)]
#[contracttype]
pub enum DataKey {
    Admin,
    Operator(Address),
    Bet(u64),          // bet_id
    Race(u64),         // race_id
    Treasury,
}
```

---

## 3. Function Interface

### `PuntersCore`

```rust
// Initialise once; panics if already initialised
fn init(env: Env, admin: Address, treasury: Address);

// Registry
fn set_contract(env: Env, name: Symbol, addr: Address);
fn get_contract(env: Env, name: Symbol) -> Address;

// Admin transfer
fn transfer_admin(env: Env, new_admin: Address);

// Upgrade (see §5)
fn upgrade(env: Env, new_wasm_hash: BytesN<32>);
```

### `BettingPool`

```rust
fn place_bet(env: Env, bettor: Address, race_id: u64, selection: u32, amount: i128) -> u64;
fn cancel_bet(env: Env, bettor: Address, bet_id: u64);
fn settle_race(env: Env, race_id: u64, winner: u32);   // operator only
fn claim_payout(env: Env, bettor: Address, bet_id: u64) -> i128;
```

### `OracleAdapter`

```rust
fn submit_result(env: Env, operator: Address, race_id: u64, winner: u32, proof: Bytes);
fn get_result(env: Env, race_id: u64) -> Option<u32>;
```

### `Treasury`

```rust
fn deposit(env: Env, from: Address, amount: i128);
fn withdraw(env: Env, admin: Address, to: Address, amount: i128);
fn balance(env: Env) -> i128;
```

All mutating functions require `caller.require_auth()` as the first statement.

---

## 4. Access Control Model

Three roles, stored as `Address` values:

| Role | Stored in | Capabilities |
|---|---|---|
| **Admin** | `PuntersCore` instance storage | Upgrade contracts, transfer admin, set operators, withdraw treasury |
| **Platform Operator** | `PuntersCore` instance storage (set) | Submit oracle results, settle races, pause/unpause pools |
| **User (Bettor)** | Implicit — any `Address` | Place bets, cancel own bets, claim own payouts |

**Enforcement pattern** (applied in every function):

```rust
fn settle_race(env: Env, operator: Address, race_id: u64, winner: u32) {
    operator.require_auth();
    let core = PuntersCoreClient::new(&env, &get_core_address(&env));
    assert!(core.is_operator(&operator), "not an operator");
    // ...
}
```

No role can escalate itself. Only the current admin can grant/revoke operator status or transfer admin.

---

## 5. Upgrade Strategy

Soroban supports in-place Wasm replacement via `env.deployer().update_current_contract_wasm(new_hash)`.

```rust
fn upgrade(env: Env, new_wasm_hash: BytesN<32>) {
    let admin: Address = env.storage().instance().get(&DataKey::Admin).unwrap();
    admin.require_auth();
    env.deployer().update_current_contract_wasm(new_wasm_hash);
    // Storage layout is preserved; only bytecode changes
}
```

**Rules:**
- Only `Admin` may call `upgrade` on any contract.
- New Wasm must be uploaded to the ledger (`stellar contract upload`) before calling `upgrade`.
- Storage keys and types must remain backward-compatible across upgrades (additive changes only; never remove or retype a key).
- A migration function `migrate(env: Env)` may be added to the new Wasm and called once post-upgrade to transform storage if needed.
- Satellite contracts expose their own `upgrade` function gated by a cross-contract call to `PuntersCore.is_admin()`.

---

## 6. Event Emission Strategy

Events are emitted via `env.events().publish(topics, data)` for all state-changing operations.

| Event | Topics | Data |
|---|---|---|
| `bet_placed` | `["bet", "placed"]` | `{bet_id, bettor, race_id, selection, amount}` |
| `bet_cancelled` | `["bet", "cancelled"]` | `{bet_id, bettor}` |
| `race_settled` | `["race", "settled"]` | `{race_id, winner}` |
| `payout_claimed` | `["bet", "claimed"]` | `{bet_id, bettor, amount}` |
| `oracle_result` | `["oracle", "result"]` | `{race_id, winner, operator}` |
| `contract_upgraded` | `["admin", "upgrade"]` | `{contract, new_wasm_hash}` |
| `admin_transferred` | `["admin", "transfer"]` | `{old_admin, new_admin}` |

**Conventions:**
- First topic is always the domain (`"bet"`, `"race"`, `"oracle"`, `"admin"`).
- Events are the primary integration surface for off-chain indexers and the RaceVault frontend.
- No sensitive data (private keys, internal nonces) is ever emitted.

---

## 7. Security Threat Model

### Threat Matrix

| Threat | Vector | Mitigation |
|---|---|---|
| Unauthorised bet settlement | Attacker calls `settle_race` | `require_auth` + operator role check |
| Replay attack on bet placement | Resubmit signed transaction | Soroban transaction sequence numbers prevent replay at protocol level |
| Oracle manipulation | Rogue operator submits false result | Multi-operator threshold (≥2 of N operators must agree) in `OracleAdapter`; results are immutable once set |
| Reentrancy | Malicious token callback re-enters `claim_payout` | Soroban's single-threaded execution model prevents reentrancy; state is written before token transfer |
| Admin key compromise | Attacker gains admin `Address` | Admin should be a multisig account (Stellar multi-sig or a Soroban auth policy contract) |
| Storage exhaustion / TTL expiry | Attacker lets persistent entries expire | `extend_ttl` called on every write; off-chain keeper monitors low-TTL entries |
| Upgrade to malicious Wasm | Attacker uploads backdoored Wasm | Only admin can call `upgrade`; Wasm hash should be verified off-chain before admin signs |
| Integer overflow in payouts | Large bet amounts overflow `i128` | Use checked arithmetic (`i128::checked_add`, `checked_mul`); panic on overflow |
| Front-running bet placement | MEV-style ordering attack | Bets reference a specific `race_id` with a deadline ledger; late bets are rejected |
| Denial of service via large inputs | Oversized `proof` bytes in oracle | Enforce max byte length on all `Bytes` inputs |

### Assumptions
- The Stellar network and Soroban host are trusted execution environments.
- Admin key management (hardware wallet / multisig) is an operational concern outside contract scope.
- Off-chain oracle data sources are vetted by the platform; the contract only enforces on-chain submission rules.
