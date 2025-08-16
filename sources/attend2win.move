module 0xb6a0a0f4323d0ade1a74bc08455bffc0672963e81001e7fa12c9903164b7c2e0::AttendanceLottery {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use std::vector;

    /// Struct representing the attendance lottery system
    struct AttendanceLottery has store, key {
        prize_pool: u64,                // Total funds from sponsors
        participants: vector<address>,  // Perfect attendance participants
        is_active: bool,               // Whether lottery is accepting entries
    }

    /// Error codes
    const E_LOTTERY_NOT_ACTIVE: u64 = 1;
    const E_ALREADY_PARTICIPATED: u64 = 2;

    /// Function to create the lottery system with initial sponsor funding
    public entry fun create_lottery(organizer: &signer, initial_funding: u64) {
        // Create lottery with sponsor's initial contribution
        let lottery = AttendanceLottery {
            prize_pool: initial_funding,
            participants: vector::empty<address>(),
            is_active: true,
        };
        
        // Transfer initial funding from organizer
        if (initial_funding > 0) {
            let contribution = coin::withdraw<AptosCoin>(organizer, initial_funding);
            coin::deposit<AptosCoin>(signer::address_of(organizer), contribution);
        };
        
        move_to(organizer, lottery);
    }

    /// Function for sponsors to fund lottery or participants to enter
    public entry fun sponsor_or_participate(
        user: &signer, 
        lottery_owner: address, 
        funding_amount: u64,
        has_perfect_attendance: bool
    ) acquires AttendanceLottery {
        let lottery = borrow_global_mut<AttendanceLottery>(lottery_owner);
        assert!(lottery.is_active, E_LOTTERY_NOT_ACTIVE);
        
        // Handle sponsor funding
        if (funding_amount > 0) {
            let contribution = coin::withdraw<AptosCoin>(user, funding_amount);
            coin::deposit<AptosCoin>(lottery_owner, contribution);
            lottery.prize_pool = lottery.prize_pool + funding_amount;
        };
        
        // Handle perfect attendance entry
        if (has_perfect_attendance) {
            let user_addr = signer::address_of(user);
            assert!(!vector::contains(&lottery.participants, &user_addr), E_ALREADY_PARTICIPATED);
            vector::push_back(&mut lottery.participants, user_addr);
        };
    }
}