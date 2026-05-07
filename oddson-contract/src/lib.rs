#![no_std]
use soroban_sdk::{contract, contractimpl, Address, Env, Symbol};

#[contract]
pub struct OddsonContract;

pub trait OddsonContractTrait {
    /// Initialize the contract with the given admin
    fn initialize(env: Env, admin: Address);
    
    /// Get the contract admin
    fn get_admin(env: Env) -> Address;
    
    /// Example function that can be called by users
    fn hello(env: Env, to: Symbol) -> Symbol;
}

#[contractimpl]
impl OddsonContractTrait for OddsonContract {
    fn initialize(env: Env, admin: Address) {
        if env.storage().instance().has(&Symbol::new(&env, "admin")) {
            panic!("already initialized");
        }
        env.storage().instance().set(&Symbol::new(&env, "admin"), &admin);
    }

    fn get_admin(env: Env) -> Address {
        env.storage()
            .instance()
            .get(&Symbol::new(&env, "admin"))
            .unwrap()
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
    fn test_initialize() {
        let env = Env::default();
        let contract_id = env.register_contract(None, OddsonContract);
        let client = OddsonContractClient::new(&env, &contract_id);
        
        let admin = Address::generate(&env);
        client.initialize(&admin);
        
        assert_eq!(client.get_admin(), admin);
    }

    #[test]
    fn test_hello() {
        let env = Env::default();
        let contract_id = env.register_contract(None, OddsonContract);
        let client = OddsonContractClient::new(&env, &contract_id);
        
        let admin = Address::generate(&env);
        client.initialize(&admin);
        
        let result = client.hello(&symbol!("World"));
        assert_eq!(result, symbol!("Hello, World!"));
    }
}
