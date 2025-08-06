use starknet::ContractAddress;

// Define the contract interface
#[starknet::interface]
pub trait ICounter<TContractState> {
    fn increase(ref self: TContractState);
    fn decrease(ref self: TContractState);
    fn get_count(self: @TContractState) -> u32;
    fn get_initial_count(self: @TContractState) -> u32;
}

// Define the contract module
#[starknet::contract]
pub mod Counter {
    // Always use full paths for core library imports
    use starknet::ContractAddress;
    // Always add all storage imports
    use starknet::storage::*;

    // Define storage variables
    #[storage]
    pub struct Storage {
        count: u32,           // Current count value
        initial_count: u32,   // Store the initial count from constructor
    }

    // Define events
    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        CountIncreased: CountIncreased,
        CountDecreased: CountDecreased,
    }

    #[derive(Drop, starknet::Event)]
    pub struct CountIncreased {
        pub previous_count: u32,
        pub new_count: u32,
    }

    #[derive(Drop, starknet::Event)]
    pub struct CountDecreased {
        pub previous_count: u32,
        pub new_count: u32,
    }

    // Constructor that sets the initial count
    #[constructor]
    fn constructor(ref self: ContractState, initial_count: u32) {
        self.count.write(initial_count);
        self.initial_count.write(initial_count);
    }

    // Implement the contract interface
    #[abi(embed_v0)]
    pub impl CounterImpl of super::ICounter<ContractState> {
        // Increase the counter by 1
        fn increase(ref self: ContractState) {
            let current_count = self.count.read();
            let new_count = current_count + 1;
            self.count.write(new_count);
            
            self.emit(Event::CountIncreased(CountIncreased {
                previous_count: current_count,
                new_count: new_count,
            }));
        }

        // Decrease the counter by 1
        fn decrease(ref self: ContractState) {
            let current_count = self.count.read();
            let new_count = current_count - 1;
            self.count.write(new_count);
            
            self.emit(Event::CountDecreased(CountDecreased {
                previous_count: current_count,
                new_count: new_count,
            }));
        }

        // Getter function to retrieve current count
        fn get_count(self: @ContractState) -> u32 {
            self.count.read()
        }

        // Getter function to retrieve initial count
        fn get_initial_count(self: @ContractState) -> u32 {
            self.initial_count.read()
        }
    }
}
