# Contract Interface Maintenance Guide

This document outlines the process for maintaining synchronization between the Soroban contract implementation and its interface documentation.

## Overview

The contract interface specification consists of:
- **docs/contract-interface.md** - Markdown documentation of all public functions, data types, and examples
- **artifacts/oddson-contract.json** - Machine-readable ABI/interface in JSON format
- **src/lib.rs** - The Rust implementation (single source of truth)

## PR Process & Checklist

### ✅ Contract Implementation Changes

When modifying `src/lib.rs`, ensure the following are updated:

#### 1. **New/Modified Function**
   - [ ] Function signature matches documentation
   - [ ] Update function description in docs/contract-interface.md
   - [ ] List all parameters with types and descriptions
   - [ ] Document return type
   - [ ] List all possible errors/panics
   - [ ] List any events emitted
   - [ ] Specify authentication requirements
   - [ ] Add example invocations (Soroban CLI + JavaScript SDK)
   - [ ] Update artifacts/oddson-contract.json functions array

#### 2. **New Data Structure** (`#[contracttype]`)
   - [ ] Add to Data Types section in docs/contract-interface.md
   - [ ] Document each field with type and description
   - [ ] Add to contractTypes array in artifacts/oddson-contract.json
   - [ ] Add TypeScript equivalent to Integration Guide section

#### 3. **Storage Schema Changes**
   - [ ] Add/update storage documentation in artifacts/oddson-contract.json
   - [ ] Document keys and value types
   - [ ] Explain the purpose of new storage entries

#### 4. **Error Handling Changes**
   - [ ] Add new error scenarios to Error Handling section
   - [ ] Update artifacts/oddson-contract.json errors array
   - [ ] If implementing custom error types, update error documentation

#### 5. **Event Implementation**
   - [ ] Add event definition to Events section
   - [ ] Update artifacts/oddson-contract.json events array
   - [ ] Add example event payloads

### 📋 PR Review Template

Reviewers should use this checklist when reviewing contract PRs:

```markdown
## Contract Interface Review Checklist

- [ ] **Code Changes**: Implementation is correct and well-tested
- [ ] **Documentation**: docs/contract-interface.md updated
  - [ ] Function signatures documented
  - [ ] New parameters documented
  - [ ] Return types specified
  - [ ] Errors/panics listed
  - [ ] Auth requirements noted
  - [ ] Examples added/updated
- [ ] **ABI**: artifacts/oddson-contract.json updated
- [ ] **Compilation**: `make build` passes
- [ ] **Tests**: `make test` passes
- [ ] **Validation**: `make validate-interface` passes

## Checklist for non-breaking PRs:
- Function signatures unchanged
- Data structures unchanged
- No new auth requirements
- Backward compatible with existing clients

## Checklist for breaking PRs:
- Clearly marked as BREAKING CHANGE in PR title
- Migration guide provided in PR description
- Documentation clearly indicates version impact
- Deprecation warnings added if applicable
```

## Maintaining Sync

### Build Process

The contract build process should verify interface consistency:

```bash
# 1. Build the contract
make build

# 2. Validate documentation
make validate-interface

# 3. Run tests
make test
```

### Manual Verification

**Weekly** (or when contract changes are made):

1. Review `src/lib.rs` for any undocumented functions
   ```bash
   # Check for public functions (fn) in contractimpl blocks
   grep -n "fn " src/lib.rs | grep -v "^//"
   ```

2. Verify all functions are in the docs
   ```bash
   # List all function names from documentation
   grep "^### " docs/contract-interface.md
   ```

3. Compare parameter types between code and docs
   - Code: `src/lib.rs` trait and impl
   - Docs: docs/contract-interface.md function signatures

### Automated Validation (Future)

When the contract mature, consider:
1. **Doc comment extraction** - Parse Rust doc comments and auto-generate core sections
2. **ABI generation** - Auto-generate JSON ABI from compiled WASM
3. **CI/CD validation** - Fail PR if interface docs don't match code

Example future workflow:
```rust
/// Place a bet on a market.
///
/// # Arguments
/// * `market_id` - The market to bet on (Symbol, max 32 chars)
/// * `amount` - Amount to wager in USDC stroops (i128)
/// * `odds` - Odds for this bet, expressed as i128 (e.g., 120 = 1.20x)
///
/// # Returns
/// A Symbol representing the created bet ID
///
/// # Errors
/// * "paused" - Contract is paused
/// * "insufficient_balance" - User has insufficient balance
///
/// # Events
/// Emits `BetPlacedEvent` with bet details
#[contractimpl]
fn place_bet(env: Env, market_id: Symbol, amount: i128, odds: i128) -> Symbol {
    // Implementation
}
```

## Documentation Structure

### docs/contract-interface.md

**Sections (in order):**
1. Title and metadata
2. Table of Contents
3. Overview
4. Data Types (structures)
5. Public Functions
6. Authentication & Authorization
7. Error Handling
8. Events
9. Example Invocations
10. Integration Guide
11. Maintenance & Updates

**Function Documentation Template:**

```markdown
### function_name

**Purpose:** One-line description of what it does.

**Signature:**
\`\`\`rust
fn function_name(env: Env, param1: Type1, param2: Type2) -> ReturnType
\`\`\`

**Parameters:**
| Name | Type | Description |
|------|------|-------------|
| `param1` | `Type1` | Description of param1 |
| `param2` | `Type2` | Description of param2 |

**Return Type:** `ReturnType` - Description of return value

**Errors Thrown:**
- `"error_code"` - Description of when this error occurs

**Events Emitted:**
- `EventName(field1: Type1, field2: Type2)` - Description

**Auth Required:** [Yes/No] - Details about who can call this

**Gas Cost:** Approximate stroops cost

**Example:**
[Example invocation details]
```

### artifacts/oddson-contract.json

**Structure:**
```json
{
  "name": "contract-name",
  "version": "semver",
  "functions": [
    {
      "name": "function_name",
      "type": "query|transaction",
      "description": "...",
      "parameters": [...],
      "returns": {...},
      "errors": [...],
      "authentication": {...}
    }
  ],
  "contractTypes": [...],
  "storage": {...}
}
```

## Version Control

### Branching Strategy

```
feature/new-function-X
  └─ Update docs/contract-interface.md (in same PR)
  └─ Update artifacts/oddson-contract.json (in same PR)
  └─ Implementation in src/lib.rs (in same PR)
```

### Git Commit Messages

```
feat: add place_bet function to contract

- Implements bet placement with validation
- Updates interface docs with new function signature
- Adds example invocations for Soroban CLI and SDK
- Emits BetPlacedEvent on successful bet creation

Breaking: No
Interface: Updated
Docs: docs/contract-interface.md, artifacts/oddson-contract.json
```

## Releasing Versions

When releasing a new contract version:

1. **Update version** in Cargo.toml
2. **Update version** in docs/contract-interface.md header
3. **Update version** in artifacts/oddson-contract.json
4. **Create CHANGELOG entry** with interface changes
5. **Tag release** with `v{semver}`

Example CHANGELOG entry:
```markdown
## [0.2.0] - 2026-06-15

### Added
- `place_bet()` function - Place wagers on markets
- `settle_bet()` function - Resolve bets after market outcome
- `BetPlacedEvent` emitted on bet creation
- `BetSettledEvent` emitted on settlement

### Changed
- `initialize()` now requires platform address (breaking)

### Documentation
- Complete interface specification in docs/contract-interface.md
- JSON ABI in artifacts/oddson-contract.json
```

## Quick Reference

### Check for undocumented functions
```bash
# Find all public functions
cargo expand --lib | grep "pub fn"

# Compare with documentation
grep "### " docs/contract-interface.md
```

### Update timestamp
```bash
# In docs/contract-interface.md
sed -i "s/Last Updated.*/Last Updated: $(date +%Y-%m-%d)/" docs/contract-interface.md
```

### Validate JSON ABI
```bash
# Check JSON syntax
jq empty artifacts/oddson-contract.json && echo "✓ Valid JSON"
```

### Generate documentation snapshot
```bash
# Create a snapshot for comparison
cp docs/contract-interface.md docs/contract-interface.md.snapshot
```

## FAQ

**Q: What if I add a function but forget to document it?**
A: The PR should be marked as "needs documentation" and blocked until the interface docs are updated.

**Q: Can I modify function signatures without updating docs?**
A: No - interface docs must be updated in the same PR as code changes.

**Q: Who reviews the interface documentation?**
A: Backend team lead (checking SDK integration) + Contract developer (checking accuracy).

**Q: How do we handle deprecated functions?**
A: Mark as `@deprecated` in docs, provide migration path, maintain for one major version if possible.

**Q: What about internal helper functions and private functions?**
A: Do not document `pub(crate)` functions unless they're part of the public API contract.
