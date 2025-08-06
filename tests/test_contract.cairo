use starknet::ClassHash;
use snforge_std::{
    ContractClassTrait, DeclareResultTrait, declare, start_cheat_caller_address,
    stop_cheat_caller_address,
};
use deplysys::contract_one::{ISimpleContractDispatcher, ISimpleContractDispatcherTrait};
use deplysys::contract_two::{ICounterDispatcher, ICounterDispatcherTrait};
use starknet::ContractAddress;

fn get_class_hash_of_child_contract() -> ClassHash {
    // declare the child contract
    *declare("Counter").unwrap().contract_class().class_hash
}

fn deploy_main_contract() -> ContractAddress {
    let class_hash = get_class_hash_of_child_contract();
    let mut constructor_calldata: Array::<felt252> = array![];
    (class_hash).serialize(ref constructor_calldata);

    let contract = declare("SimpleContract").unwrap().contract_class();
    let (main_contract_address, _) = contract.deploy(@constructor_calldata).unwrap();
    main_contract_address
}

#[test]
fn test_deploy_main_contract() {
    let main_contract_address = deploy_main_contract();
    println!("main_contract_address: {:?}", main_contract_address);
    let instance = ISimpleContractDispatcher{contract_address: main_contract_address};
    instance.deploy_child_contract(1);
    let group_contract_address = instance.get_group_contract_address(1);
    println!("group_contract_address: {:?}", group_contract_address);
    let instance_counter = ICounterDispatcher{contract_address: group_contract_address};
    let mut counter = instance_counter.get_count();
    instance_counter.increase();
    counter = instance_counter.get_count();
    println!("counter: {:?}", counter);
    instance_counter.decrease();
    counter = instance_counter.get_count();
    println!("counter: {:?}", counter);
}