## Description

<!-- Describe your changes here -->

## Type of Change

- [ ] Bug fix (non-breaking change that fixes an issue)
- [ ] New feature (non-breaking change that adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to change)
- [ ] Documentation update
- [ ] Refactoring (no functional changes)

## Contract Interface Changes

<!-- Only required if you modified src/lib.rs -->

- [ ] No changes to src/lib.rs (skip interface checklist)

- [ ] **New or modified functions** - Complete these if you changed any `pub fn` in the contract:
  - [ ] Updated function description in `docs/contract-interface.md`
  - [ ] Documented all parameters with types and descriptions
  - [ ] Specified return type clearly
  - [ ] Listed all possible errors/panics
  - [ ] Listed any events emitted
  - [ ] Specified authentication requirements
  - [ ] Added example invocations (Soroban CLI + JavaScript SDK)
  - [ ] Updated `artifacts/oddson-contract.json` functions array

- [ ] **New data structures** (`#[contracttype]`) - Complete these if you added any new contract types:
  - [ ] Added to Data Types section in `docs/contract-interface.md`
  - [ ] Documented each field with type and description
  - [ ] Added to `contractTypes` in `artifacts/oddson-contract.json`
  - [ ] Added TypeScript equivalent to Integration Guide section

- [ ] **Storage schema changes** - Complete these if you modified how data is stored:
  - [ ] Updated storage documentation in `artifacts/oddson-contract.json`
  - [ ] Documented all new storage keys and value types
  - [ ] Explained the purpose of new storage entries

- [ ] **Error handling changes** - Complete these if you added new error scenarios:
  - [ ] Added to Error Handling section in `docs/contract-interface.md`
  - [ ] Updated `artifacts/oddson-contract.json` errors array
  - [ ] Provided migration guidance if breaking change

## Build & Test Verification

- [ ] Code compiles: `make build` passes
- [ ] Tests pass: `make test` passes
- [ ] Interface validation: `make validate-interface` passes
- [ ] No breaking changes to existing public functions (or clearly marked "BREAKING CHANGE")

## Backward Compatibility

- [ ] Change is backward compatible with existing clients
- [ ] If breaking change, migration guide is provided in this PR description
- [ ] NestJS backend integration will not break (or timeline for update provided)

## Breaking Changes

<!-- If this is a breaking change, explain -->
<!-- - What changed -->
<!-- - Why it was necessary -->
<!-- - How clients should migrate -->
<!-- - Timeline for deprecation (if applicable) -->

---

## Checklist

- [ ] My code follows the project's style guidelines
- [ ] I have performed a self-review of my own code
- [ ] I have commented my code, particularly in hard-to-understand areas
- [ ] I have made corresponding changes to the documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests that prove my fix is effective or that my feature works
- [ ] New and existing unit tests passed locally with my changes

## Related Issues

<!-- Link related issues here using: Closes #(issue number) -->

Closes #

## Additional Context

<!-- Add any other context about the PR here -->
