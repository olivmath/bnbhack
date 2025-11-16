// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script} from "lib/forge-std/src/Script.sol";
import {AirdropToken} from "../src/AirdropToken.sol";
import {TokenDistributor} from "../src/TokenDistributor.sol";
import {IERC20} from "lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

/// @title DeployAndAirdrop
/// @notice Deploy AirdropToken and distribute to 10 recipient wallets
/// @dev Usage: forge script script/DeployAndAirdrop.s.sol:DeployAndAirdrop --rpc-url <RPC_URL> --broadcast
contract DeployAndAirdrop is Script {
    // Configuration
    address constant DISTRIBUTOR_ADDRESS = address(0); // Set to your TokenDistributor address or deploy one

    // 10 recipient wallets (hardcoded - modify as needed)
    address[] private recipients = [
        0x0000000000000000000000000000000000000001,
        0x0000000000000000000000000000000000000002,
        0x0000000000000000000000000000000000000003,
        0x0000000000000000000000000000000000000004,
        0x0000000000000000000000000000000000000005,
        0x0000000000000000000000000000000000000006,
        0x0000000000000000000000000000000000000007,
        0x0000000000000000000000000000000000000008,
        0x0000000000000000000000000000000000000009,
        0x000000000000000000000000000000000000000a
    ];

    // Amount per wallet: 100 DROPit (with 18 decimals)
    uint256 constant AMOUNT_PER_WALLET = 100 * 10 ** 18;

    function run() public {
        vm.startBroadcast();

        // 1. Deploy AirdropToken (1,000,000 DROPit minted to msg.sender)
        AirdropToken token = new AirdropToken();

        // 2. Deploy TokenDistributor if not already deployed
        TokenDistributor distributor = new TokenDistributor();

        // 3. Calculate total amount needed
        uint256 totalAmount = AMOUNT_PER_WALLET * recipients.length; // 1000 DROPit total

        // 4. Approve TokenDistributor to spend tokens
        token.approve(address(distributor), totalAmount);

        // 5. Distribute tokens to 10 wallets
        distributor.distribute(address(token), recipients, AMOUNT_PER_WALLET);

        vm.stopBroadcast();
    }
}

/// @title DeployAndAirdropWithExistingDistributor
/// @notice Deploy AirdropToken and distribute using existing TokenDistributor
/// @dev Set DISTRIBUTOR_ADDRESS first, then run script
contract DeployAndAirdropWithExistingDistributor is Script {
    // MODIFY THIS TO YOUR DISTRIBUTOR ADDRESS
    address constant DISTRIBUTOR_ADDRESS = address(0);

    // 10 recipient wallets
    address[] private recipients = [
        0x0000000000000000000000000000000000000001,
        0x0000000000000000000000000000000000000002,
        0x0000000000000000000000000000000000000003,
        0x0000000000000000000000000000000000000004,
        0x0000000000000000000000000000000000000005,
        0x0000000000000000000000000000000000000006,
        0x0000000000000000000000000000000000000007,
        0x0000000000000000000000000000000000000008,
        0x0000000000000000000000000000000000000009,
        0x000000000000000000000000000000000000000a
    ];

    uint256 constant AMOUNT_PER_WALLET = 100 * 10 ** 18;

    function run() public {
        require(
            DISTRIBUTOR_ADDRESS != address(0),
            "DISTRIBUTOR_ADDRESS not set"
        );

        vm.startBroadcast();

        // 1. Deploy AirdropToken
        AirdropToken token = new AirdropToken();

        // 2. Calculate total amount
        uint256 totalAmount = AMOUNT_PER_WALLET * recipients.length;

        // 3. Approve existing distributor
        token.approve(DISTRIBUTOR_ADDRESS, totalAmount);

        // 4. Use existing distributor
        TokenDistributor distributor = TokenDistributor(DISTRIBUTOR_ADDRESS);
        distributor.distribute(address(token), recipients, AMOUNT_PER_WALLET);

        vm.stopBroadcast();
    }
}

/// @title CustomAirdrop
/// @notice Deploy token and distribute custom amounts to custom recipients
contract CustomAirdrop is Script {
    // MODIFY THESE VALUES FOR YOUR CUSTOM AIRDROP

    // Recipient addresses
    address[] private recipients = [
        0x0000000000000000000000000000000000000001,
        0x0000000000000000000000000000000000000002,
        0x0000000000000000000000000000000000000003,
        0x0000000000000000000000000000000000000004,
        0x0000000000000000000000000000000000000005
    ];

    // Custom amounts per recipient
    uint256[] private amounts = [
        100 * 10 ** 18,  // Recipient 1: 100 DROPit
        200 * 10 ** 18,  // Recipient 2: 200 DROPit
        150 * 10 ** 18,  // Recipient 3: 150 DROPit
        300 * 10 ** 18,  // Recipient 4: 300 DROPit
        250 * 10 ** 18   // Recipient 5: 250 DROPit
    ];

    // Distributor address (set this to your existing distributor or will deploy new one)
    address constant DISTRIBUTOR_ADDRESS = address(0);

    function run() public {
        vm.startBroadcast();

        // Deploy AirdropToken
        AirdropToken token = new AirdropToken();

        // Deploy or get existing distributor
        TokenDistributor distributor;
        if (DISTRIBUTOR_ADDRESS == address(0)) {
            distributor = new TokenDistributor();
        } else {
            distributor = TokenDistributor(DISTRIBUTOR_ADDRESS);
        }

        // Calculate total
        uint256 totalAmount = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            totalAmount += amounts[i];
        }

        // Approve and distribute
        token.approve(address(distributor), totalAmount);
        distributor.distributeBatch(address(token), recipients, amounts);

        vm.stopBroadcast();
    }
}
