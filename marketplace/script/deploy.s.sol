// known fixes are: event emmission
// -> remove the extra functions that are redundandt now
// -> test with an erc20 purchase coin
// -> test adding payment token and paying with it
// -> Pass nft address with offer and bid functions so i dont need to look it up or get from var
//      -> update all occurrences of it

// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {NFTMarketplaceVersion2, NFTMarketplaceEvents} from "../src/NFTMarketplaceVersion2.sol";

import {NFT} from "../src/NFT.sol";
import {ERC1967Proxy} from "../lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract HexicanMarketplaceVersionDeploy is Script {
    NFTMarketplaceVersion2 public _marketplace;
    NFT col;
    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        col = NFT(0x248dFf2039D4746c3c8dA0E90A6B773524D43B0f);

        _marketplace = new NFTMarketplaceVersion2();
        
        
        vm.stopBroadcast();

    }
}
// forge script script/deploy.s.sol --private-key 16fdf920e2045dace96ef881d51d8b357ad64483ca9c560241b6e23d9b59476b --rpc-url wss://pulsechain-testnet-rpc.publicnode.com --broadcast
// forge script script/deploy.s.sol --private-key 16fdf920e2045dace96ef881d51d8b357ad64483ca9c560241b6e23d9b59476b --rpc-url wss://pulsechain-testnet-rpc.publicnode.com --broadcast
