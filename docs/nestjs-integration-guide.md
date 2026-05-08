# NestJS Backend Integration Guide

Quick start guide for integrating the Oddson Contract with your NestJS backend.

## Start Here

### 1. Read the Interface Specification (5 minutes)
```bash
# Open in your editor or browser
open docs/contract-interface.md
```

This document is the **single source of truth** for all contract functions.

### 2. Understand the Available Functions (2 minutes)

Your contract has 6 public functions:

| Function | Purpose | Type |
|----------|---------|------|
| `initialize()` | Set up contract with admin, platform, and USDC addresses | Transaction |
| `get_admin()` | Get the admin address | Query |
| `get_platform()` | Get the platform address | Query |
| `get_usdc_token()` | Get the USDC token address | Query |
| `is_paused()` | Check if contract is paused | Query |
| `hello()` | Simple test/greeting function | Transaction |

**For details:** See `docs/contract-interface.md` → Public Functions section

### 3. Access the Machine-Readable ABI (1 minute)

```typescript
// In your NestJS service
import contractABI from 'path/to/artifacts/oddson-contract.json';

// Get function definition programmatically
const adminFn = contractABI.functions.find(f => f.name === 'get_admin');
console.log(adminFn.returns); // { type: "Address", description: "..." }
```

**File Location:** `artifacts/oddson-contract.json`  
**Format:** JSON with complete function signatures and metadata

---

## Integration Checklist

- [ ] Read `docs/contract-interface.md` (focus on "Public Functions" section)
- [ ] Review example invocations (Soroban CLI + JavaScript SDK)
- [ ] Create `OddsonContractService` (see template below)
- [ ] Implement function wrappers for each public function
- [ ] Set up error handling for documented errors
- [ ] Add environment variables for contract ID and RPC URL
- [ ] Write unit tests with contract calls

---

## Create Your Service

### Step 1: Create `oddson-contract.service.ts`

```typescript
import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  Contract,
  Address,
  SorobanRpc,
  Networks,
  Keypair,
  TransactionBuilder,
} from '@stellar/stellar-sdk';

interface ContractConfig {
  contractId: string;
  rpcUrl: string;
  networkPassphrase: string;
}

@Injectable()
export class OddsonContractService {
  private contract: Contract;
  private rpc: SorobanRpc.Server;
  private config: ContractConfig;

  constructor(private configService: ConfigService) {
    this.config = {
      contractId: this.configService.get<string>('CONTRACT_ID'),
      rpcUrl: this.configService.get<string>('SOROBAN_RPC_URL'),
      networkPassphrase: Networks.TESTNET_NETWORK_PASSPHRASE,
    };

    this.rpc = new SorobanRpc.Server(this.config.rpcUrl);
    this.contract = new Contract(this.config.contractId);
  }

  /**
   * Initialize the contract with admin, platform, and USDC addresses
   * 
   * @param adminAddress Admin address (20 bytes)
   * @param platformAddress Platform operator address
   * @param usdcTokenAddress USDC token contract address
   * @throws Will panic if already initialized
   */
  async initialize(
    adminAddress: string,
    platformAddress: string,
    usdcTokenAddress: string
  ): Promise<string> {
    const tx = await this.buildTransaction(
      this.contract.call(
        'initialize',
        Address.fromString(adminAddress),
        Address.fromString(platformAddress),
        Address.fromString(usdcTokenAddress)
      ),
      adminAddress // Must be signed by admin
    );

    const response = await this.rpc.sendTransaction(tx);
    return response.hash;
  }

  /**
   * Get the contract administrator address
   * 
   * @returns Address of the admin
   * @throws Panics if contract not initialized
   */
  async getAdmin(): Promise<string> {
    const tx = new TransactionBuilder(
      await this.getAccount('GABC...'), // Use service account
      {
        fee: '100',
        networkPassphrase: this.config.networkPassphrase,
      }
    )
      .setTimeout(30)
      .addOperation(this.contract.call('get_admin'))
      .build();

    const response = await this.rpc.simulateTransaction(tx);
    
    if (response.error) {
      throw new Error(`RPC error: ${response.error}`);
    }

    // Parse the response to get Address
    return this.parseAddressFromResponse(response.results?.[0].xdr);
  }

  /**
   * Get the platform operator address
   * 
   * @returns Address of the platform
   * @throws Panics if contract not initialized
   */
  async getPlatform(): Promise<string> {
    const tx = new TransactionBuilder(
      await this.getAccount('GABC...'),
      {
        fee: '100',
        networkPassphrase: this.config.networkPassphrase,
      }
    )
      .setTimeout(30)
      .addOperation(this.contract.call('get_platform'))
      .build();

    const response = await this.rpc.simulateTransaction(tx);
    
    if (response.error) {
      throw new Error(`RPC error: ${response.error}`);
    }

    return this.parseAddressFromResponse(response.results?.[0].xdr);
  }

  /**
   * Get the USDC token contract address
   * 
   * @returns Address of the USDC token contract
   * @throws Panics if contract not initialized
   */
  async getUsdcToken(): Promise<string> {
    const tx = new TransactionBuilder(
      await this.getAccount('GABC...'),
      {
        fee: '100',
        networkPassphrase: this.config.networkPassphrase,
      }
    )
      .setTimeout(30)
      .addOperation(this.contract.call('get_usdc_token'))
      .build();

    const response = await this.rpc.simulateTransaction(tx);
    
    if (response.error) {
      throw new Error(`RPC error: ${response.error}`);
    }

    return this.parseAddressFromResponse(response.results?.[0].xdr);
  }

  /**
   * Check if the contract is paused
   * 
   * @returns true if paused, false if active
   */
  async isPaused(): Promise<boolean> {
    const tx = new TransactionBuilder(
      await this.getAccount('GABC...'),
      {
        fee: '100',
        networkPassphrase: this.config.networkPassphrase,
      }
    )
      .setTimeout(30)
      .addOperation(this.contract.call('is_paused'))
      .build();

    const response = await this.rpc.simulateTransaction(tx);
    
    if (response.error) {
      throw new Error(`RPC error: ${response.error}`);
    }

    // Parse boolean from response
    return this.parseBoolFromResponse(response.results?.[0].xdr);
  }

  /**
   * Send a greeting message
   * 
   * @param name Name to greet (max 32 characters)
   * @returns Greeting message "Hello, {name}!"
   */
  async hello(name: string): Promise<string> {
    if (name.length > 32) {
      throw new Error('Name must be max 32 characters');
    }

    const tx = new TransactionBuilder(
      await this.getAccount('GABC...'),
      {
        fee: '100',
        networkPassphrase: this.config.networkPassphrase,
      }
    )
      .setTimeout(30)
      .addOperation(this.contract.call('hello', name))
      .build();

    const response = await this.rpc.simulateTransaction(tx);
    
    if (response.error) {
      throw new Error(`RPC error: ${response.error}`);
    }

    return this.parseSymbolFromResponse(response.results?.[0].xdr);
  }

  /**
   * Get contract state (convenience method)
   * 
   * @returns Object with admin, platform, usdc, and paused status
   */
  async getContractState(): Promise<{
    admin: string;
    platform: string;
    usdc: string;
    paused: boolean;
  }> {
    const [admin, platform, usdc, paused] = await Promise.all([
      this.getAdmin(),
      this.getPlatform(),
      this.getUsdcToken(),
      this.isPaused(),
    ]);

    return { admin, platform, usdc, paused };
  }

  // Helper methods

  private async getAccount(publicKey: string) {
    return this.rpc.getAccount(publicKey);
  }

  private async buildTransaction(
    operation: any,
    signerPublicKey: string
  ): Promise<TransactionEnvelope> {
    const account = await this.getAccount(signerPublicKey);
    
    const tx = new TransactionBuilder(account, {
      fee: '100',
      networkPassphrase: this.config.networkPassphrase,
    })
      .setTimeout(30)
      .addOperation(operation)
      .build();

    // Sign with keypair (get from secure storage)
    const keypair = Keypair.fromSecret(
      this.configService.get('SIGNER_SECRET_KEY')
    );
    
    const envelope = tx.toEnvelope();
    const signedTx = keypair.sign(envelope);
    
    return signedTx.toEnvelope();
  }

  private parseAddressFromResponse(xdr: string): string {
    // Parse XDR response to extract Address
    // Implementation depends on SDK version
    // See: https://js.stellar.org/
    return xdr;
  }

  private parseBoolFromResponse(xdr: string): boolean {
    // Parse XDR response to extract boolean
    return xdr.includes('true');
  }

  private parseSymbolFromResponse(xdr: string): string {
    // Parse XDR response to extract Symbol/string
    return xdr;
  }
}
```

### Step 2: Create `oddson-contract.controller.ts`

```typescript
import { Controller, Get, Post, Body } from '@nestjs/common';
import { OddsonContractService } from './oddson-contract.service';

@Controller('contract')
export class OddsonContractController {
  constructor(private contractService: OddsonContractService) {}

  @Get('state')
  async getContractState() {
    return this.contractService.getContractState();
  }

  @Get('admin')
  async getAdmin() {
    return { admin: await this.contractService.getAdmin() };
  }

  @Get('platform')
  async getPlatform() {
    return { platform: await this.contractService.getPlatform() };
  }

  @Get('usdc-token')
  async getUsdcToken() {
    return { usdc: await this.contractService.getUsdcToken() };
  }

  @Get('paused')
  async isPaused() {
    return { paused: await this.contractService.isPaused() };
  }

  @Post('hello')
  async hello(@Body() { name }: { name: string }) {
    return { message: await this.contractService.hello(name) };
  }

  @Post('initialize')
  async initialize(
    @Body() { admin, platform, usdc }: 
    { admin: string; platform: string; usdc: string }
  ) {
    const hash = await this.contractService.initialize(admin, platform, usdc);
    return { transactionHash: hash };
  }
}
```

### Step 3: Register in your Module

```typescript
import { Module } from '@nestjs/common';
import { OddsonContractService } from './oddson-contract.service';
import { OddsonContractController } from './oddson-contract.controller';

@Module({
  controllers: [OddsonContractController],
  providers: [OddsonContractService],
  exports: [OddsonContractService], // Export for use in other modules
})
export class OddsonContractModule {}
```

### Step 4: Add Environment Variables

Create/update `.env`:
```bash
# Soroban Contract Configuration
CONTRACT_ID=CBKT3Z7MQGG3FQOQLJP7LTDX7HZ7PHKFJZWX2JXVQG4GQVQ2KQMZPFX
SOROBAN_RPC_URL=https://soroban-testnet.stellar.org
SIGNER_SECRET_KEY=SB... # Admin/signer private key (secure storage)
```

---

## Example Usage

### In a Service
```typescript
@Injectable()
export class BettingService {
  constructor(private contract: OddsonContractService) {}

  async placeBet(userId: string, marketId: string, amount: number) {
    // Check contract isn't paused
    const isPaused = await this.contract.isPaused();
    if (isPaused) {
      throw new Error('Betting is currently paused');
    }

    // Call contract (when place_bet is implemented)
    // const betId = await this.contract.placeBet(marketId, amount);
    
    // Save to database
    // Save transaction hash for verification
  }
}
```

### In a Controller
```typescript
@Get('is-paused')
async getContractStatus() {
  try {
    const isPaused = await this.contractService.isPaused();
    return { status: isPaused ? 'paused' : 'active' };
  } catch (error) {
    return { error: error.message, status: 'unknown' };
  }
}
```

---

## Error Handling

Each function documents its possible errors. Handle them:

```typescript
async getAdmin() {
  try {
    return await this.contractService.getAdmin();
  } catch (error) {
    if (error.message.includes('not initialized')) {
      // Contract setup incomplete
      throw new Error('Contract not yet initialized');
    } else if (error.message.includes('RPC')) {
      // Network error
      throw new Error('Network connection failed');
    } else {
      // Unknown error
      throw error;
    }
  }
}
```

---

## Type Safety

### TypeScript Interfaces
```typescript
// Define based on contract documentation
interface BetState {
  bettor: string;      // Address
  market_id: string;   // Symbol
  amount: number;      // i128 (safe integer)
  odds: number;        // i128
  settled: boolean;
}

interface MarketState {
  description: string; // Symbol
  resolved: boolean;
  result: string;      // Symbol
}

interface PayoutRecord {
  bet_id: string;      // Symbol
  amount: number;      // i128
  claimed: boolean;
}
```

### Use in Service
```typescript
async getBetState(betId: string): Promise<BetState> {
  // Implementation to fetch bet state
}

async getMarket(marketId: string): Promise<MarketState> {
  // Implementation to fetch market
}
```

---

## Testing

### Unit Test Example
```typescript
describe('OddsonContractService', () => {
  let service: OddsonContractService;
  let configService: ConfigService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        OddsonContractService,
        {
          provide: ConfigService,
          useValue: {
            get: jest.fn((key: string) => {
              const config = {
                CONTRACT_ID: 'test-contract-id',
                SOROBAN_RPC_URL: 'https://soroban-testnet.stellar.org',
                SIGNER_SECRET_KEY: 'test-key',
              };
              return config[key];
            }),
          },
        },
      ],
    }).compile();

    service = module.get<OddsonContractService>(OddsonContractService);
    configService = module.get<ConfigService>(ConfigService);
  });

  it('should call getAdmin successfully', async () => {
    const mockAdmin = 'GABC123...';
    jest.spyOn(service, 'getAdmin').mockResolvedValue(mockAdmin);
    
    const result = await service.getAdmin();
    expect(result).toBe(mockAdmin);
  });

  it('should handle initialization error', async () => {
    jest.spyOn(service, 'getAdmin').mockRejectedValue(
      new Error('not initialized')
    );
    
    await expect(service.getAdmin()).rejects.toThrow('not initialized');
  });
});
```

---

## Next Steps

1. **Immediate**
   - [ ] Review `docs/contract-interface.md` section: "Public Functions"
   - [ ] Copy the service template above
   - [ ] Set up environment variables

2. **Short-term**
   - [ ] Implement full service with all functions
   - [ ] Add comprehensive error handling
   - [ ] Write unit tests
   - [ ] Add to your API endpoints

3. **Medium-term**
   - [ ] Implement bet placement (when `place_bet` is added to contract)
   - [ ] Add settlement logic (when `settle_bet` is added)
   - [ ] Set up event listening (when events are emitted)
   - [ ] Add transaction monitoring

4. **Long-term**
   - [ ] Auto-generate TypeScript types from ABI
   - [ ] Set up contract upgrade strategy
   - [ ] Monitor contract state changes
   - [ ] Build analytics on-chain

---

## Resources

- **Interface Specification:** `docs/contract-interface.md`
- **JSON ABI:** `artifacts/oddson-contract.json`
- **Maintenance Guide:** `docs/interface-maintenance.md`
- **Stellar Docs:** https://docs.stellar.org/learn/smart-contracts
- **SDK Docs:** https://js.stellar.org/
- **Soroban CLI:** https://github.com/stellar/stellar-cli

---

## FAQ

**Q: The contract hasn't been deployed yet, how do I test?**
A: Use the testnet RPC. See "Add Environment Variables" section.

**Q: What's the difference between Query and Transaction functions?**
A: Query functions just read state (free). Transaction functions change state (cost XLM).

**Q: How do I handle authentication?**
A: Many functions will require signing. The contract will panic if auth fails.

**Q: What if a function throws an error?**
A: See "Error Handling" section. The contract panics, check `error` field in response.

**Q: When will the contract have place_bet/settle_bet?**
A: Check PR history or contact the contract developers.

---

## Support

For integration issues:
1. Check `docs/contract-interface.md` for function details
2. Review example invocations in the interface spec
3. Check error codes in Error Handling section
4. Ask contract developers for clarification

