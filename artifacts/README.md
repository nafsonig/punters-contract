# Contract Artifacts

This directory contains machine-readable contract interfaces and specifications.

## Contents

### `oddson-contract.json`

**Purpose:** Machine-readable ABI/interface specification for the Oddson contract

**Usage:**
- SDK integration (JavaScript/TypeScript)
- Contract deployment and verification
- Documentation generation
- Interface validation

**Structure:**
```json
{
  "name": "contract-name",
  "version": "semver",
  "contractTypes": [...],      // Data structures/types
  "functions": [...],           // Public function signatures
  "events": [...],              // Event definitions
  "storage": {...},             // Storage schema
  "metadata": {...}             // Build info and provenance
}
```

**Sections:**

#### contractTypes
Definitions of all `#[contracttype]` structs:
- BetState
- MarketState
- PayoutRecord

Use this to understand how to construct/read data structures when interacting with the contract.

#### functions
All public contract functions with:
- Name and description
- Parameter types and descriptions
- Return type
- Possible errors
- Emitted events
- Authentication requirements
- State changes

Example:
```json
{
  "name": "initialize",
  "type": "transaction",
  "parameters": [
    {
      "name": "admin",
      "type": "Address",
      "description": "..."
    }
  ],
  "returns": {
    "type": "void"
  },
  "errors": [
    {
      "code": "panic",
      "message": "already initialized"
    }
  ],
  "authentication": {
    "required": false
  }
}
```

#### events
Event definitions emitted by the contract (currently empty, will be populated when events are implemented).

#### storage
Contract storage schema:
- **instance**: Global singleton values (ADMIN, PLATFORM, USDC_TOKEN, PAUSED)
- **records**: Keyed records (bets, balances, markets, payouts)

#### metadata
Build information:
- Generated timestamp
- SDK version used
- Author and license
- Links to specification

## Using in NestJS Backend

### 1. Import the ABI

```typescript
import contractABI from './artifacts/oddson-contract.json';

// Access function definitions
const initFn = contractABI.functions.find(f => f.name === 'initialize');
console.log(initFn.parameters); // Get parameter info
```

### 2. Validate SDK Integration

Before integrating a new contract function, check:
- Function exists in `functions` array
- All parameters are documented
- Return type matches expectations
- Error codes are handled
- Authentication requirements are clear

```typescript
// Example: Validating place_bet integration
const placeBetFn = contractABI.functions.find(f => f.name === 'place_bet');

if (!placeBetFn) {
  throw new Error('place_bet function not yet implemented');
}

// Check parameters
const marketIdParam = placeBetFn.parameters.find(p => p.name === 'market_id');
console.log(`Parameter type: ${marketIdParam.type}, Max length: 32`);

// List errors to handle
placeBetFn.errors.forEach(error => {
  console.log(`Handle error: ${error.code} - ${error.message}`);
});
```

### 3. Auto-generate TypeScript Types (Future)

```bash
# When type generation is set up:
npm run generate-types

# Generates: src/types/oddson-contract.ts
```

## Using in JavaScript/TypeScript SDK

### Example: Type-Safe Invocation

```typescript
import { Contract, Address } from '@stellar/stellar-sdk';
import contractABI from './artifacts/oddson-contract.json';

// Find function definition
const funcDef = contractABI.functions.find(f => f.name === 'initialize');

// Validate parameters before calling
const admin = Address.fromString('GABC...');
const platform = Address.fromString('GXYZ...');
const usdc = Address.fromString('CUSDC...');

// Would call contract.call('initialize', admin, platform, usdc)
// Type information comes from contractABI.functions[...].parameters
```

## Building/Updating the ABI

### Current (Manual)

The ABI is maintained manually in sync with `src/lib.rs`:

```bash
# After modifying src/lib.rs:
1. Update artifacts/oddson-contract.json functions/types/storage
2. Update docs/contract-interface.md with same information
3. Run: make validate-interface
```

### Future (Automated)

When the development process matures:

```bash
# Generate ABI from compiled WASM
cargo run --bin extract-abi

# Generate from Rust doc comments
cargo doc --lib --open
```

## ABI Schema Reference

### Function Definition

```json
{
  "name": "string",              // Function name
  "type": "query|transaction",   // Query = readonly, Transaction = state-changing
  "description": "string",       // What the function does
  "parameters": [
    {
      "name": "string",          // Parameter name
      "type": "string",          // Soroban type (Address, Symbol, i128, bool, etc.)
      "description": "string"    // What this parameter represents
    }
  ],
  "returns": {
    "type": "string",            // Return type name
    "description": "string"      // What is returned
  },
  "errors": [
    {
      "code": "string",          // Error code (usually "panic" for Rust panics)
      "message": "string|null",  // Error message if known
      "description": "string"    // When/why this error occurs
    }
  ],
  "events": [
    {
      "name": "string",          // Event name
      "fields": [                // Event field definitions
        {
          "name": "string",
          "type": "string",
          "description": "string"
        }
      ]
    }
  ],
  "authentication": {
    "required": boolean,         // Does this require signatures?
    "description": "string"      // Auth details
  },
  "state_changes": [
    "string"                     // List of storage keys this modifies
  ]
}
```

### Contract Type Definition

```json
{
  "name": "string",              // Type name
  "type": "struct|enum",         // Kind of type
  "fields": [
    {
      "name": "string",          // Field name
      "type": "string",          // Field type
      "description": "string"    // Field purpose
    }
  ]
}
```

## Validation

### Manual Validation

```bash
# Verify JSON syntax
jq empty artifacts/oddson-contract.json && echo "✓ Valid JSON"

# Check all contract types are documented
jq '.contractTypes | length' artifacts/oddson-contract.json

# List all functions
jq '.functions[].name' artifacts/oddson-contract.json
```

### Automated Validation (Future)

```bash
make validate-abi
# Checks:
# - Valid JSON syntax
# - All required fields present
# - Function parameters match Soroban types
# - No undefined type references
```

## Integration Checklist

When integrating with the backend, verify:

- [ ] ABI file exists at `artifacts/oddson-contract.json`
- [ ] All function signatures match Rust implementation
- [ ] All parameter types are correctly specified
- [ ] Error handling is defined for each function
- [ ] Return types are clearly documented
- [ ] Authentication requirements are specified
- [ ] Examples exist in `docs/contract-interface.md`
- [ ] TypeScript types are available in SDK

## Updating the ABI

**Who:** Contract developers (with backend review)  
**When:** Every PR that modifies `src/lib.rs`  
**How:**
1. Modify `src/lib.rs` implementation
2. Update `artifacts/oddson-contract.json` to match
3. Update `docs/contract-interface.md` with same info
4. Run `make validate-interface`
5. Include both changed files in PR

**Validation in CI:**
```bash
# PR checks should run:
make test
make validate-interface
make build
```

## References

- **Interface Specification:** See [docs/contract-interface.md](../docs/contract-interface.md)
- **Maintenance Guide:** See [docs/interface-maintenance.md](../docs/interface-maintenance.md)
- **Soroban Documentation:** https://docs.stellar.org/learn/smart-contracts
- **SDK Documentation:** https://js.stellar.org/
- **Stellar CLI:** https://github.com/stellar/stellar-cli
