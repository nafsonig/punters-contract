WASM := target/wasm32-unknown-unknown/release/oddson_contract.wasm
OPTIMIZED_WASM := target/wasm32-unknown-unknown/release/oddson_contract.optimized.wasm
NETWORK ?= testnet
SOURCE ?= default
CONTRACT_ID ?=

.PHONY: build test optimize deploy-testnet deploy-mainnet invoke setup-testnet fund-account validate-interface docs help

## Build the contract WASM and generate ABI
build:
	stellar contract build
	@echo "✓ Contract built successfully"
	@echo "Next: Review docs/contract-interface.md for current API"

## Validate that interface documentation is in sync with implementation
validate-interface:
	@echo "Checking interface documentation..."
	@test -f docs/contract-interface.md || (echo "❌ docs/contract-interface.md not found" && exit 1)
	@test -f artifacts/oddson-contract.json || (echo "❌ artifacts/oddson-contract.json not found" && exit 1)
	@echo "✓ Interface documentation files exist"
	@echo "⚠ Manual review required: Ensure docs match current src/lib.rs"

## Generate/update interface documentation
docs:
	@echo "Interface documentation maintained in docs/contract-interface.md"
	@echo "ABI exported to artifacts/oddson-contract.json"
	@echo "Run 'make validate-interface' to verify sync with code"

## Show available commands
help:
	@echo "Oddson Contract - Available Commands"
	@echo "===================================="
	@echo ""
	@echo "Development:"
	@echo "  make build              Build contract WASM binary"
	@echo "  make test               Run unit tests"
	@echo "  make optimize           Optimize compiled WASM"
	@echo "  make validate-interface Verify docs match implementation"
	@echo "  make docs               Show documentation info"
	@echo ""
	@echo "Deployment:"
	@echo "  make setup-testnet      Configure testnet and create default identity"
	@echo "  make deploy-testnet     Deploy to Soroban testnet"
	@echo "  make deploy-mainnet     Deploy to Soroban mainnet (⚠ costs real lumens)"
	@echo "  make fund-account       Fund a Soroban testnet account (ADDRESS= required)"
	@echo ""
	@echo "Documentation:"
	@echo "  docs/contract-interface.md  Complete interface specification"
	@echo "  artifacts/oddson-contract.json  ABI for SDK integration"

## Optimize the compiled WASM
optimize: build
	stellar contract optimize --wasm $(WASM)

## Run unit tests
test:
	cd oddson-contract && cargo test

## Add testnet network config and create/fund a default identity via Friendbot
setup-testnet:
	stellar network add \
		--rpc-url https://soroban-testnet.stellar.org \
		--network-passphrase "Test SDF Network ; September 2015" \
		testnet || true
	stellar keys generate --network testnet default || true
	stellar keys fund default --network testnet

## Fund an existing account via Friendbot (ADDRESS= required)
fund-account:
	@test -n "$(ADDRESS)" || (echo "Usage: make fund-account ADDRESS=<public_key>" && exit 1)
	curl -s "https://friendbot.stellar.org?addr=$(ADDRESS)" | jq .

## Deploy to testnet (SOURCE and NETWORK can be overridden)
deploy-testnet: optimize
	stellar contract deploy \
		--wasm $(OPTIMIZED_WASM) \
		--source $(SOURCE) \
		--network testnet

## Deploy to mainnet (SOURCE required, costs real lumens)
deploy-mainnet: optimize
	@echo "WARNING: Deploying to mainnet costs real lumens. Press Ctrl+C to cancel."
	@sleep 3
	stellar contract deploy \
		--wasm $(OPTIMIZED_WASM) \
		--source $(SOURCE) \
		--network mainnet

## Invoke a contract function (CONTRACT_ID, NETWORK, SOURCE, and ARGS required)
## Example: make invoke CONTRACT_ID=C... ARGS="hello --to World"
invoke:
	@test -n "$(CONTRACT_ID)" || (echo "Usage: make invoke CONTRACT_ID=<id> ARGS='<fn> [--arg val]'" && exit 1)
	stellar contract invoke \
		--id $(CONTRACT_ID) \
		--source $(SOURCE) \
		--network $(NETWORK) \
		-- $(ARGS)
