#![no_std]
use soroban_sdk::{contract, contractimpl, contracttype, Address, Env, Symbol};

#[contract]
pub struct OddsonContract;

#[derive(Clone)]
#[contracttype]
pub struct BetState {
    pub bettor: Address,
    pub market_id: Symbol,
    pub amount: i128,
    pub odds: i128,
    pub settled: bool,
}

#[derive(Clone)]
#[contracttype]
pub struct MarketState {
    pub description: Symbol,
    pub resolved: bool,
    pub result: Symbol,
}

#[derive(Clone)]
#[contracttype]
pub struct PayoutRecord {
    pub bet_id: Symbol,
    pub amount: i128,
    pub claimed: bool,
}

pub struct StorageSchema;

impl StorageSchema {
    // Global singleton keys.
    pub fn admin_key(env: &Env) -> Symbol {
        Symbol::new(env, "ADMIN")
    }

    pub fn platform_key(env: &Env) -> Symbol {
        Symbol::new(env, "PLATFORM")
    }

    pub fn usdc_token_key(env: &Env) -> Symbol {
        Symbol::new(env, "USDC_TOKEN")
    }

    pub fn paused_key(env: &Env) -> Symbol {
        Symbol::new(env, "PAUSED")
    }

    // Record keys.
    pub fn bet_key(env: &Env, bet_id: &Symbol) -> (Symbol, Symbol) {
        (Symbol::new(env, "bet"), bet_id.clone())
    }

    pub fn user_balance_key(env: &Env, user: &Address) -> (Symbol, Address) {
        (Symbol::new(env, "user_balance"), user.clone())
    }

    pub fn user_locked_key(env: &Env, user: &Address) -> (Symbol, Address) {
        (Symbol::new(env, "user_locked"), user.clone())
    }

    pub fn market_key(env: &Env, market_id: &Symbol) -> (Symbol, Symbol) {
        (Symbol::new(env, "market"), market_id.clone())
    }

    pub fn payout_key(env: &Env, bet_id: &Symbol) -> (Symbol, Symbol) {
        (Symbol::new(env, "payout"), bet_id.clone())
    }

    // Global singleton storage helpers.
    pub fn set_admin(env: &Env, admin: &Address) {
        env.storage().instance().set(&Self::admin_key(env), admin);
    }

    pub fn get_admin(env: &Env) -> Address {
        env.storage()
            .instance()
            .get::<_, Address>(&Self::admin_key(env))
            .unwrap()
    }

    pub fn set_platform(env: &Env, platform: &Address) {
        env.storage().instance().set(&Self::platform_key(env), platform);
    }

    pub fn get_platform(env: &Env) -> Address {
        env.storage()
            .instance()
            .get::<_, Address>(&Self::platform_key(env))
            .unwrap()
    }

    pub fn set_usdc_token(env: &Env, token: &Address) {
        env.storage().instance().set(&Self::usdc_token_key(env), token);
    }

    pub fn get_usdc_token(env: &Env) -> Address {
        env.storage()
            .instance()
            .get::<_, Address>(&Self::usdc_token_key(env))
            .unwrap()
    }

    pub fn set_paused(env: &Env, paused: bool) {
        env.storage().instance().set(&Self::paused_key(env), &paused);
    }

    pub fn is_paused(env: &Env) -> bool {
        env.storage()
            .instance()
            .get::<_, bool>(&Self::paused_key(env))
            .unwrap()
    }

    // Record storage helpers.
    pub fn set_bet(env: &Env, bet_id: Symbol, state: BetState) {
        env.storage()
            .instance()
            .set(&Self::bet_key(env, &bet_id), &state);
    }

    pub fn get_bet(env: &Env, bet_id: Symbol) -> Option<BetState> {
        env.storage()
            .instance()
            .get(&Self::bet_key(env, &bet_id))
    }

    pub fn set_user_balance(env: &Env, user: &Address, amount: i128) {
        env.storage()
            .instance()
            .set(&Self::user_balance_key(env, user), &amount);
    }

    pub fn get_user_balance(env: &Env, user: &Address) -> i128 {
        env.storage()
            .instance()
            .get::<_, i128>(&Self::user_balance_key(env, user))
            .unwrap_or(0)
    }

    pub fn set_user_locked(env: &Env, user: &Address, amount: i128) {
        env.storage()
            .instance()
            .set(&Self::user_locked_key(env, user), &amount);
    }

    pub fn get_user_locked(env: &Env, user: &Address) -> i128 {
        env.storage()
            .instance()
            .get::<_, i128>(&Self::user_locked_key(env, user))
            .unwrap_or(0)
    }

    pub fn set_market(env: &Env, market_id: Symbol, market: MarketState) {
        env.storage()
            .instance()
            .set(&Self::market_key(env, &market_id), &market);
    }

    pub fn get_market(env: &Env, market_id: Symbol) -> Option<MarketState> {
        env.storage()
            .instance()
            .get(&Self::market_key(env, &market_id))
    }

    pub fn set_payout(env: &Env, bet_id: Symbol, payout: PayoutRecord) {
        env.storage()
            .instance()
            .set(&Self::payout_key(env, &bet_id), &payout);
    }

    pub fn get_payout(env: &Env, bet_id: Symbol) -> Option<PayoutRecord> {
        env.storage()
            .instance()
            .get(&Self::payout_key(env, &bet_id))
    }
}

pub trait OddsonContractTrait {
    /// Initialize the contract with the required global state.
    fn initialize(env: Env, admin: Address, platform: Address, usdc_token: Address);

    /// Get the contract admin.
    fn get_admin(env: Env) -> Address;

    /// Get the platform operator address.
    fn get_platform(env: Env) -> Address;

    /// Get the stored USDC token address.
    fn get_usdc_token(env: Env) -> Address;

    /// Return the current pause state.
    fn is_paused(env: Env) -> bool;

    /// Example function that can be called by users.
    fn hello(env: Env, to: Symbol) -> Symbol;
}

#[contractimpl]
impl OddsonContractTrait for OddsonContract {
    fn initialize(env: Env, admin: Address, platform: Address, usdc_token: Address) {
        if env.storage().instance().has(&StorageSchema::admin_key(&env)) {
            panic!("already initialized");
        }
        StorageSchema::set_admin(&env, &admin);
        StorageSchema::set_platform(&env, &platform);
        StorageSchema::set_usdc_token(&env, &usdc_token);
        StorageSchema::set_paused(&env, false);
    }

    fn get_admin(env: Env) -> Address {
        StorageSchema::get_admin(&env)
    }

    fn get_platform(env: Env) -> Address {
        StorageSchema::get_platform(&env)
    }

    fn get_usdc_token(env: Env) -> Address {
        StorageSchema::get_usdc_token(&env)
    }

    fn is_paused(env: Env) -> bool {
        StorageSchema::is_paused(&env)
    }

    fn hello(env: Env, to: Symbol) -> Symbol {
        Symbol::new(&env, &format!("Hello, {}!", to))
    }
}

#[cfg(test)]
mod test {
    use super::*;
    use soroban_sdk::symbol;

    #[test]
    fn test_initialize_and_global_state() {
        let env = Env::default();
        let contract_id = env.register_contract(None, OddsonContract);
        let client = OddsonContractClient::new(&env, &contract_id);

        let admin = Address::generate(&env);
        let platform = Address::generate(&env);
        let usdc = Address::generate(&env);

        client.initialize(&admin, &platform, &usdc);

        assert_eq!(client.get_admin(), admin);
        assert_eq!(client.get_platform(), platform);
        assert_eq!(client.get_usdc_token(), usdc);
        assert!(!client.is_paused());
    }

    #[test]
    fn test_storage_keys_and_record_types() {
        let env = Env::default();
        let user = Address::generate(&env);
        let bet_id = symbol!("bet-001");
        let market_id = symbol!("market-2026");

        let bet_state = BetState {
            bettor: user.clone(),
            market_id: market_id.clone(),
            amount: 1500,
            odds: 120,
            settled: false,
        };
        StorageSchema::set_bet(&env, bet_id.clone(), bet_state.clone());
        assert_eq!(StorageSchema::get_bet(&env, bet_id.clone()), Some(bet_state));

        StorageSchema::set_user_balance(&env, &user, 5000);
        assert_eq!(StorageSchema::get_user_balance(&env, &user), 5000);

        StorageSchema::set_user_locked(&env, &user, 300);
        assert_eq!(StorageSchema::get_user_locked(&env, &user), 300);

        let market = MarketState {
            description: symbol!("Grand Prix"),
            resolved: false,
            result: symbol!("pending"),
        };
        StorageSchema::set_market(&env, market_id.clone(), market.clone());
        assert_eq!(StorageSchema::get_market(&env, market_id.clone()), Some(market));

        let payout = PayoutRecord {
            bet_id: bet_id.clone(),
            amount: 1800,
            claimed: false,
        };
        StorageSchema::set_payout(&env, bet_id.clone(), payout.clone());
        assert_eq!(StorageSchema::get_payout(&env, bet_id), Some(payout));
    }

    #[test]
    fn test_hello() {
        let env = Env::default();
        let contract_id = env.register_contract(None, OddsonContract);
        let client = OddsonContractClient::new(&env, &contract_id);

        let admin = Address::generate(&env);
        let platform = Address::generate(&env);
        let usdc = Address::generate(&env);
        client.initialize(&admin, &platform, &usdc);

        let result = client.hello(&symbol!("World"));
        assert_eq!(result, symbol!("Hello, World!"));
    }
}
