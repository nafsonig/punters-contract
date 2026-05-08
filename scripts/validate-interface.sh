#!/usr/bin/env bash

# Contract Interface Validation Script
# Verifies that interface documentation is in sync with the Soroban contract implementation
# Usage: ./scripts/validate-interface.sh

# Don't exit on error; we handle errors explicitly
set +e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
CHECKS_PASSED=0
CHECKS_FAILED=0
WARNINGS=0

# Helper functions
log_success() {
    echo -e "${GREEN}✓${NC} $1"
    ((CHECKS_PASSED++))
}

log_error() {
    echo -e "${RED}✗${NC} $1"
    ((CHECKS_FAILED++))
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
    ((WARNINGS++))
}

log_info() {
    echo -e "${NC}ℹ${NC} $1"
}

# Validation checks
validate_files_exist() {
    echo ""
    echo "Checking required files..."
    
    if [ -f "$REPO_ROOT/docs/contract-interface.md" ]; then
        log_success "docs/contract-interface.md exists"
    else
        log_error "docs/contract-interface.md not found"
    fi
    
    if [ -f "$REPO_ROOT/artifacts/oddson-contract.json" ]; then
        log_success "artifacts/oddson-contract.json exists"
    else
        log_error "artifacts/oddson-contract.json not found"
    fi
    
    if [ -f "$REPO_ROOT/src/lib.rs" ]; then
        log_success "src/lib.rs exists"
    else
        log_error "src/lib.rs not found (source of truth)"
    fi
}

validate_json_syntax() {
    echo ""
    echo "Validating JSON syntax..."
    
    if command -v jq &> /dev/null; then
        if jq empty "$REPO_ROOT/artifacts/oddson-contract.json" 2>/dev/null; then
            log_success "artifacts/oddson-contract.json has valid JSON syntax"
        else
            log_error "artifacts/oddson-contract.json has invalid JSON syntax"
        fi
    else
        log_warning "jq not installed; skipping JSON syntax validation"
    fi
}

validate_function_count() {
    echo ""
    echo "Checking function documentation..."
    
    # Extract functions from Rust code
    RUST_FUNCTIONS=$(grep -E '^\s+fn ' "$REPO_ROOT/src/lib.rs" | grep -v '//' | wc -l)
    
    # Extract functions from JSON ABI
    if command -v jq &> /dev/null; then
        JSON_FUNCTIONS=$(jq '.functions | length' "$REPO_ROOT/artifacts/oddson-contract.json" 2>/dev/null || echo "0")
        
        if [ "$RUST_FUNCTIONS" -eq "$JSON_FUNCTIONS" ]; then
            log_success "Function count matches ($JSON_FUNCTIONS functions documented)"
        else
            log_warning "Function count mismatch: Rust has ~$RUST_FUNCTIONS, ABI documents $JSON_FUNCTIONS"
        fi
    fi
    
    # Check that all trait functions are documented
    EXPECTED_FUNCTIONS=("initialize" "get_admin" "get_platform" "get_usdc_token" "is_paused" "hello")
    
    for func in "${EXPECTED_FUNCTIONS[@]}"; do
        if grep -q "### $func" "$REPO_ROOT/docs/contract-interface.md"; then
            log_success "Function $func documented in contract-interface.md"
        else
            log_error "Function $func NOT documented in contract-interface.md"
        fi
    done
}

validate_data_types() {
    echo ""
    echo "Checking data type documentation..."
    
    EXPECTED_TYPES=("BetState" "MarketState" "PayoutRecord")
    
    for type_name in "${EXPECTED_TYPES[@]}"; do
        if grep -q "^### $type_name" "$REPO_ROOT/docs/contract-interface.md"; then
            log_success "Type $type_name documented"
        else
            log_error "Type $type_name NOT documented"
        fi
    done
}

validate_examples() {
    echo ""
    echo "Checking example invocations..."
    
    if grep -q "Using Soroban CLI" "$REPO_ROOT/docs/contract-interface.md"; then
        log_success "Soroban CLI examples present"
    else
        log_warning "Soroban CLI examples section missing"
    fi
    
    if grep -q "Using JavaScript/TypeScript SDK" "$REPO_ROOT/docs/contract-interface.md"; then
        log_success "JavaScript/TypeScript examples present"
    else
        log_warning "JavaScript/TypeScript examples section missing"
    fi
}

validate_metadata() {
    echo ""
    echo "Checking documentation metadata..."
    
    if grep -q "^**Version:**" "$REPO_ROOT/docs/contract-interface.md"; then
        log_success "Version specified"
    else
        log_warning "Version specification missing"
    fi
    
    if grep -q "^**Last Updated:**" "$REPO_ROOT/docs/contract-interface.md"; then
        log_success "Last updated date specified"
    else
        log_warning "Last updated date missing"
    fi
}

validate_pr_template() {
    echo ""
    echo "Checking PR template..."
    
    if [ -f "$REPO_ROOT/.github/pull_request_template.md" ]; then
        if grep -q "Contract Interface Changes" "$REPO_ROOT/.github/pull_request_template.md"; then
            log_success "PR template includes interface checklist"
        else
            log_warning "PR template missing interface checklist"
        fi
    else
        log_warning ".github/pull_request_template.md not found"
    fi
}

validate_json_structure() {
    echo ""
    echo "Validating JSON structure..."
    
    if command -v jq &> /dev/null; then
        # Check required top-level keys
        REQUIRED_KEYS=("name" "version" "functions" "contractTypes")
        
        for key in "${REQUIRED_KEYS[@]}"; do
            if jq -e ".$key" "$REPO_ROOT/artifacts/oddson-contract.json" &>/dev/null; then
                log_success "ABI has required key: $key"
            else
                log_error "ABI missing required key: $key"
            fi
        done
        
        # Spot-check function structure
        if jq -e '.functions[0].name and .functions[0].description and .functions[0].parameters and .functions[0].returns' "$REPO_ROOT/artifacts/oddson-contract.json" &>/dev/null; then
            log_success "Function definitions have required structure"
        else
            log_error "Function definitions missing required fields"
        fi
    fi
}

# Main execution
main() {
    echo "════════════════════════════════════════════════════════"
    echo "  Contract Interface Validation"
    echo "════════════════════════════════════════════════════════"
    
    validate_files_exist
    validate_json_syntax
    validate_json_structure
    validate_function_count
    validate_data_types
    validate_examples
    validate_metadata
    validate_pr_template
    
    echo ""
    echo "════════════════════════════════════════════════════════"
    echo "  Validation Results"
    echo "════════════════════════════════════════════════════════"
    
    echo -e "Checks passed:  ${GREEN}$CHECKS_PASSED${NC}"
    echo -e "Checks failed:  ${RED}$CHECKS_FAILED${NC}"
    echo -e "Warnings:       ${YELLOW}$WARNINGS${NC}"
    
    if [ $CHECKS_FAILED -eq 0 ]; then
        echo ""
        echo -e "${GREEN}✓ All critical checks passed!${NC}"
        
        if [ $WARNINGS -gt 0 ]; then
            echo -e "${YELLOW}Note: $WARNINGS warning(s) to review${NC}"
        fi
        
        exit 0
    else
        echo ""
        echo -e "${RED}✗ $CHECKS_FAILED check(s) failed${NC}"
        echo "Please review the errors above and update the interface documentation."
        echo ""
        echo "Reference:"
        echo "  - Contract code:  src/lib.rs"
        echo "  - Markdown docs:  docs/contract-interface.md"
        echo "  - JSON ABI:       artifacts/oddson-contract.json"
        echo "  - Maintenance:    docs/interface-maintenance.md"
        exit 1
    fi
}

# Run main function
main
