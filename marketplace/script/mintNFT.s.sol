//
// for (uint256 t = 0; t < 10; t++) {
//     col.mint(0x0C406Dc11a45F20E7c7f9DdF2840e2EE2ab1b431, t + 1);
// }
// col.mint(0xEA1B59f27e256433fcae1E82DBCF8b9f8f9f6C0C, 11);

// known fixes are: event emmission
// -> remove the extra functions that are redundandt now
// -> test with an erc20 purchase coin
// -> test adding payment token and paying with it
// -> Pass nft address with offer and bid functions so i dont need to look it up or get from var
//      -> update all occurrences of it

// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {NFTMarketplaceVersion2} from "../src/NFTMarketplaceVersion2.sol";

import {NFT} from "../src/NFT.sol";
import {ERC1967Proxy} from "../lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract HexicanMarketplaceVersionDeploy is Script {
    NFTMarketplaceVersion2 public mrkt;
    ERC1967Proxy proxy;
    NFT col;
    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        col = new NFT();

        col.safeMint(0x74B3a74b78946Fb126902c733Cf425Dd6c5aC91F, 10);

        col.safeMint(0x3458d5CBAC485bDda4B7439a18152195E93d134f, 5);

        col.safeMint(0xEA1B59f27e256433fcae1E82DBCF8b9f8f9f6C0C, 5);
        // col.mint(, 12);
    }
}
// forge script script/deploy --private-key 0x4da40454b7cc41ab7ab41d4080cb120be441f89deccc6cf65a1bc47390ad2d2b --rpc-url https://rpc.pulsechain.com  -- --dry-run
// forge script script/mintNFT.s.sol --private-key 16fdf920e2045dace96ef881d51d8b357ad64483ca9c560241b6e23d9b59476b --rpc-url wss://pulsechain-testnet-rpc.publicnode.com  --broadcast
//
