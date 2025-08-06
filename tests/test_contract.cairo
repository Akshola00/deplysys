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
    instance.deploy_child_contract(1, 1);
    let group_contract_address = instance.get_group_contract_address(1);
    println!("group_contract_address: {:?}", group_contract_address);
    instance.deploy_child_contract(2, 2);
    let group_contract_address_2 = instance.get_group_contract_address(2);
    println!("group_contract_address_2: {:?}", group_contract_address_2);
    instance.deploy_child_contract(3, 3);
    let group_contract_address_3 = instance.get_group_contract_address(3);
    println!("group_contract_address_3: {:?}", group_contract_address_3);
    instance.deploy_child_contract(4, 4);
    let group_contract_address_4 = instance.get_group_contract_address(4);
    println!("group_contract_address_4: {:?}", group_contract_address_4);
    instance.deploy_child_contract(5, 5);
    let group_contract_address_5 = instance.get_group_contract_address(5);
    println!("group_contract_address_5: {:?}", group_contract_address_5);

    let instance_counter_1 = ICounterDispatcher{contract_address: group_contract_address};
    
    assert_eq!(instance_counter_1.get_count(), 1);
    instance_counter_1.increase();
    assert_eq!(instance_counter_1.get_count(), 2);
    instance_counter_1.decrease();
    assert_eq!(instance_counter_1.get_count(), 1);

    let instance_counter_2 = ICounterDispatcher{contract_address: group_contract_address_2};
    assert_eq!(instance_counter_2.get_count(), 2);
    instance_counter_2.increase();
    assert_eq!(instance_counter_2.get_count(), 3);
    instance_counter_2.decrease();
    assert_eq!(instance_counter_2.get_count(), 2);
}