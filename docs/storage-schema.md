# Storage Schema

This document defines the contract storage schema for the punters contract and captures the storage key format, storage TTL strategy, and cost estimates.

## Key schema

Storage keys are grouped into:

- global singleton keys stored as `Symbol`
- indexed records stored as tuple keys `(Symbol, Address)` or `(Symbol, Symbol)`

### Global singleton keys

- `ADMIN` — admin address
- `PLATFORM` — platform operator address
- `USDC_TOKEN` — USDC contract address
- `PAUSED` — circuit breaker flag

### Indexed record keys

- `bet:{bet_id}` — bet state per bet ID
- `user_balance:{address}` — user's available balance
- `user_locked:{address}` — user's locked (in-bet) balance
- `market:{market_id}` — market/event state
- `payout:{bet_id}` — payout record

In the Rust contract implementation, the keys are exposed through helper functions in `StorageSchema`:

- `StorageSchema::admin_key(env)`
- `StorageSchema::platform_key(env)`
- `StorageSchema::usdc_token_key(env)`
- `StorageSchema::paused_key(env)`
- `StorageSchema::bet_key(env, &bet_id)`
- `StorageSchema::user_balance_key(env, &address)`
- `StorageSchema::user_locked_key(env, &address)`
- `StorageSchema::market_key(env, &market_id)`
- `StorageSchema::payout_key(env, &bet_id)`

## Record types

The following contract types model stored records:

- `BetState` — stores bettor, market, amount, odds, settled flag
- `MarketState` — stores description, resolved flag, result
- `PayoutRecord` — stores bet ID, payout amount, claimed flag

## TTL / bump expiration strategy

The following TTL strategy is recommended for each key type. Actual ledger TTL values depend on Soroban host configuration and economic policy.

### Permanent / long-lived keys

- `ADMIN`, `PLATFORM`, `USDC_TOKEN`, `PAUSED`
  - TTL: no automatic expiration expected
  - Strategy: keep as singleton configuration state; do not expire under normal operation
  - Bump on every write to keep the value fresh if persistent storage is used

### Active user and event state

- `bet:{bet_id}`
  - TTL: moderate expiration after event resolution (e.g. 90 days)
  - Strategy: bump expiration on bet placement, settlement, payout, or cancellation
- `market:{market_id}`
  - TTL: long expiration after market resolution (e.g. 180 days)
  - Strategy: bump expiration on market updates, oracle resolution, or settlement
- `payout:{bet_id}`
  - TTL: moderate expiration after payout creation (e.g. 120 days)
  - Strategy: bump expiration when the payout record is created or claimed

### Per-user balances

- `user_balance:{address}`
  - TTL: long expiration after last balance activity (e.g. 365 days)
  - Strategy: bump expiration on deposit, withdrawal, or settlement activity
- `user_locked:{address}`
  - TTL: moderate expiration after last lock/unlock activity (e.g. 90 days)
  - Strategy: bump expiration on every lock and unlock update

## Cost estimates

The contract is designed so each logical record maps to a single storage entry with a compact key.

| Key type                                    | Approximate storage footprint | Notes                                                                                  |
| ------------------------------------------- | ----------------------------- | -------------------------------------------------------------------------------------- |
| `ADMIN`, `PLATFORM`, `USDC_TOKEN`, `PAUSED` | 1 small entry each            | Minimal cost; read-heavy singleton values                                              |
| `bet:{bet_id}`                              | 1 record entry                | Each bet record contains addresses, amounts, and flags; tuple key adds modest overhead |
| `user_balance:{address}`                    | 1 entry per user              | Simple integer balance; efficient and cheap                                            |
| `user_locked:{address}`                     | 1 entry per user              | Simple integer locked amount; efficient and cheap                                      |
| `market:{market_id}`                        | 1 record entry                | Contains event metadata and result state                                               |
| `payout:{bet_id}`                           | 1 record entry                | Stores payout amount and claim status                                                  |

> Note: Storage cost is influenced by Soroban ledger pricing, key length, value size, and the host environment. The design keeps keys compact and minimizes duplicate state.
