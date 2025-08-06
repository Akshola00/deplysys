use starknet::ClassHash;
use starknet::ContractAddress;

#[starknet::interface]
pub trait ISimpleContract<TContractState> {
    fn get_child_contract_class_hash(self: @TContractState) -> ClassHash;
    fn deploy_child_contract(ref self: TContractState, group_id: felt252, number: felt252);
    fn get_group_contract_address(self: @TContractState, group_id: u256) -> ContractAddress;
}

#[starknet::contract]
pub mod SimpleContract {
    use starknet::storage::{
        Map, MutableVecTrait, StorageMapReadAccess, StorageMapWriteAccess, StoragePathEntry,
        StoragePointerReadAccess, StoragePointerWriteAccess, Vec, VecTrait,
    };use starknet::syscalls::deploy_syscall;
use starknet::ClassHash;
    use starknet::ContractAddress;  
    use starknet::storage::*;

    #[storage]
    pub struct Storage {
        child_contract_class_hash: ClassHash,
        group: Map<u256, ContractAddress>, // group id -> contract address
    }

    
    #[constructor]
    fn constructor(ref self: ContractState, child_contract_class_hash: ClassHash) {
        self.child_contract_class_hash.write(child_contract_class_hash);
    }

    
    #[abi(embed_v0)]
    pub impl SimpleContractImpl of super::ISimpleContract<ContractState> {
        fn get_child_contract_class_hash(self: @ContractState) -> ClassHash {
            self.child_contract_class_hash.read()
        }

        fn deploy_child_contract(ref self: ContractState, group_id: felt252, number: felt252) {
            let mut constructor_calldata: Array::<felt252> = array![];
            (number).serialize(ref constructor_calldata);

            let (counter_address_for_group, _): (ContractAddress, Span<felt252>) = deploy_syscall(self.child_contract_class_hash.read(), 0, constructor_calldata.span(), false).unwrap();
            self.group.write(group_id.try_into().unwrap(), counter_address_for_group);   
        }

        fn get_group_contract_address(self: @ContractState, group_id: u256) -> ContractAddress {
            self.group.read(group_id)
        }
    }
}
