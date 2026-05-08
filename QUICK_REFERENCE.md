# Contract Interface - Quick Reference

**Status:** ✅ Complete  
**Last Updated:** 2026-05-08  
**Maintained:** Via PR template and validation script

---

## 📋 What You Get

- ✅ **Interface Spec** - `docs/contract-interface.md` (800+ lines)
- ✅ **Machine-Readable ABI** - `artifacts/oddson-contract.json`
- ✅ **Maintenance Guide** - `docs/interface-maintenance.md`
- ✅ **NestJS Integration** - `docs/nestjs-integration-guide.md`
- ✅ **PR Template** - `.github/pull_request_template.md`
- ✅ **Validation Script** - `scripts/validate-interface.sh`

---

## 🎯 Current Functions (6)

| # | Function | Purpose | Type | Parameters |
|---|----------|---------|------|------------|
| 1 | `initialize()` | Set up contract | TX | admin, platform, usdc_token |
| 2 | `get_admin()` | Get admin address | QRY | - |
| 3 | `get_platform()` | Get platform address | QRY | - |
| 4 | `get_usdc_token()` | Get USDC token address | QRY | - |
| 5 | `is_paused()` | Check pause status | QRY | - |
| 6 | `hello()` | Greeting (test function) | TX | name (Symbol) |

**TX** = Transaction (costs XLM)  
**QRY** = Query (free, read-only)

---

## 📦 Data Types (3)

```
BetState
├── bettor: Address
├── market_id: Symbol
├── amount: i128
├── odds: i128
└── settled: bool

MarketState
├── description: Symbol
├── resolved: bool
└── result: Symbol

PayoutRecord
├── bet_id: Symbol
├── amount: i128
└── claimed: bool
```

---

## 🚀 For Backend Developers

### 1. Quick Start (5 minutes)
```bash
# 1. Read interface spec
cat docs/contract-interface.md

# 2. Check current functions
grep "^### " docs/contract-interface.md

# 3. See NestJS examples
cat docs/nestjs-integration-guide.md
```

### 2. Integration (30 minutes)
1. Copy service template from `docs/nestjs-integration-guide.md`
2. Add environment variables
3. Create controller endpoints
4. Add to your NestJS module

### 3. Example Usage
```typescript
// Import service
constructor(private contract: OddsonContractService) {}

// Call function (fully type-safe)
const admin = await this.contract.getAdmin();
const paused = await this.contract.isPaused();
const message = await this.contract.hello("World");
```

---

## ⚙️ For Smart Contract Developers

### Adding a New Function

**1. Code** - Add to `src/lib.rs`
```rust
fn my_new_function(env: Env, param1: Type1) -> ReturnType {
    // Implementation
}
```

**2. Docs** - Update `docs/contract-interface.md`
```markdown
### my_new_function

**Purpose:** ...
**Parameters:** ...
**Returns:** ...
**Errors:** ...
```

**3. ABI** - Update `artifacts/oddson-contract.json`
```json
{
  "name": "my_new_function",
  "parameters": [...],
  "returns": {...}
}
```

**4. Validate**
```bash
make validate-interface
```

**5. PR**
- ✅ PR template will guide you through checklist
- ✅ GitHub will run validation
- ✅ All changes in one PR

---

## ✅ PR Checklist

**Required for every PR that touches `src/lib.rs`:**

```markdown
- [ ] Function documented in docs/contract-interface.md
- [ ] JSON ABI updated (artifacts/oddson-contract.json)
- [ ] Examples added (Soroban CLI + JS SDK)
- [ ] Errors documented
- [ ] Auth requirements specified
- [ ] Passes: make build
- [ ] Passes: make test
- [ ] Passes: make validate-interface
```

---

## 🔍 Validation

### Manual Check
```bash
# Validate interface sync
./scripts/validate-interface.sh

# Output: ✓ All checks passed!
```

### Automated
- Runs on every PR push
- Validates JSON syntax
- Checks function count
- Verifies examples exist

### Common Issues

| Issue | Fix |
|-------|-----|
| "Function not documented" | Add to `docs/contract-interface.md` |
| "JSON invalid" | Run `jq empty artifacts/oddson-contract.json` |
| "Function count mismatch" | Count functions in both places |

---

## 📂 File Structure

```
docs/
├── contract-interface.md          ← Main spec (READ THIS FIRST)
├── interface-maintenance.md       ← Maintenance guide
├── nestjs-integration-guide.md    ← NestJS how-to
└── ...

artifacts/
├── oddson-contract.json          ← Machine-readable ABI
└── README.md                      ← How to use ABI

scripts/
└── validate-interface.sh          ← Validation script

.github/
└── pull_request_template.md       ← Auto-fills PR form
```

---

## 🔗 Links

| Document | Purpose | Audience |
|----------|---------|----------|
| `docs/contract-interface.md` | Complete interface spec | Everyone |
| `docs/nestjs-integration-guide.md` | How to integrate | Backend devs |
| `docs/interface-maintenance.md` | How to keep in sync | Contract devs |
| `artifacts/oddson-contract.json` | Machine-readable format | Tools/SDK |
| `.github/pull_request_template.md` | PR enforcement | Everyone |

---

## 📊 Stats

| Metric | Value |
|--------|-------|
| Functions Documented | 6 |
| Data Types Defined | 3 |
| Files Created | 6 |
| Markdown Lines | 800+ |
| JSON Size | ~10KB |
| Examples | 12+ |

---

## 💡 Pro Tips

### 1. Always Use the Interface Doc
```
❌ Don't:  Guess function signatures
✅ Do:    Check docs/contract-interface.md first
```

### 2. Before Modifying Contract
```bash
# Follow this workflow:
1. Edit src/lib.rs
2. Update docs/contract-interface.md
3. Update artifacts/oddson-contract.json
4. Run: make validate-interface
5. Commit all three files
```

### 3. Generate TypeScript Types
```typescript
// From ABI JSON
import contractABI from 'artifacts/oddson-contract.json';

// Type-safe calls
if (!contractABI.functions.find(f => f.name === 'my_func')) {
  throw new Error('Function not implemented yet');
}
```

### 4. Error Handling
```typescript
try {
  await contract.someFunction();
} catch (error) {
  // Check error message against docs error list
  if (error.includes('paused')) {
    // Handle pause error
  } else if (error.includes('auth')) {
    // Handle auth error
  }
}
```

---

## 🎓 Learning Resources

1. **Start Here** → `docs/contract-interface.md`
2. **For Backend** → `docs/nestjs-integration-guide.md`
3. **For Maintenance** → `docs/interface-maintenance.md`
4. **Stellar Docs** → https://docs.stellar.org/learn/smart-contracts
5. **SDK Docs** → https://js.stellar.org/

---

## ❓ FAQ

**Q: I want to add a new function, where do I start?**
A: Edit `src/lib.rs`, then follow the "Adding a New Function" section above.

**Q: Documentation is out of date, what do I do?**
A: File an issue or PR. The maintenance guide explains the sync process.

**Q: What functions can I call without signing?**
A: Query functions (QRY) - they're free and read-only. See the table above.

**Q: What if I call a function wrong?**
A: The contract will panic with an error message. Check `docs/contract-interface.md` Error Handling section.

**Q: Can I deploy without updating docs?**
A: No - the PR template will block you. Always update docs in same PR.

**Q: How do I know what errors each function throws?**
A: Read `docs/contract-interface.md` → "Public Functions" → each function's "Errors Thrown" section.

---

## 🚦 Status

✅ **Contract Interface Complete**
- All 6 current functions documented
- Machine-readable ABI provided
- Examples for every function
- Maintenance process defined
- Automated validation ready

🟡 **In Progress** 
- Waiting for new functions (place_bet, settle_bet, etc.)

🟢 **Ready for Integration**
- NestJS backend can start integrating
- All type information available
- Error handling documented

---

## 📞 Support

**How to use?** → `docs/nestjs-integration-guide.md`  
**Interface unclear?** → Create issue in GitHub  
**Need to modify?** → Follow `docs/interface-maintenance.md`  
**Validation failing?** → Run `./scripts/validate-interface.sh`

---

**Last Updated:** May 8, 2026  
**Version:** 0.1.0  
**Maintained:** Yes - See interface-maintenance.md
