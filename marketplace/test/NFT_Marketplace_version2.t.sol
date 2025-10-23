// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import "../src/NFTMarketplaceVersion2.sol";
import {NFT} from "../src/NFT.sol";
import {ERC1967Proxy} from "../lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract NFTMarketplaceTest is Test {
    NFTMarketplaceVersion2 private _marketplace;
    NFT private _mockNFT;
    address private _owner;
    address private _user1;
    address private _user2;

    event dbug(address b);
    function setUp() public {
        _owner = address(0x123);
        _user1 = address(0x1);
        _user2 = address(0x2);

        vm.startPrank(_owner);

        // Deploy mock NFT contract
        // Note: You'll need to implement a mock NFT contract for testing
        // mockNFT = new MockNFT();
        _mockNFT = new NFT();
        // Deploy NFTMarketPlace contract
        NFTMarketplaceVersion2 _marketplace_mock = new NFTMarketplaceVersion2();
        ERC1967Proxy proxy = new ERC1967Proxy(address(_marketplace_mock), "");
        _marketplace = NFTMarketplaceVersion2(address(proxy));
        _marketplace.initialize();
        _marketplace.addNewToken(
            NFTMarketplaceEvents.TokenType.ERC721,
            address(_mockNFT)
        );
        _marketplace.addNewToken(
            NFTMarketplaceEvents.TokenType.NATIVE,
            address(0x0)
        );
        vm.stopPrank();

        vm.startPrank(_user2);

        multipleHelper(10);

        vm.stopPrank();
        // emit dbug(address(_mockNFT));
    }

    function mintNFTHelper(address user) public returns (uint256 index) {
        index = _mockNFT.totalSupply();
        _mockNFT.safeMint(user, 1);
        return index + 1;
    }

    function testInitialization() public view {
        assertTrue(
            _marketplace.hasRole(_marketplace.DEFAULT_ADMIN_ROLE(), _owner)
        );
        assertTrue(_marketplace.hasRole(_marketplace.PAUSER_ROLE(), _owner));
        assertTrue(_marketplace.hasRole(_marketplace.UPGRADER_ROLE(), _owner));
        // assertTrue(_marketplace.nftAddress(), )
    }

    function testAddNewToken() public {
        address tokenAddress = address(0x123);
        vm.startPrank(_owner);
        _marketplace.addNewToken(
            NFTMarketplaceEvents.TokenType.ERC20,
            tokenAddress
        );
        (
            // this is the return tuple from allowedCurrencies
            address addr,
            NFTMarketplaceEvents.TokenType tokenType,
            bool accepted
        ) = _marketplace.allowedCurrencies(tokenAddress);
        console2.log(addr);
        console2.log(tokenAddress);
        vm.stopPrank();
        assertEq(addr, tokenAddress, "Address should be equal");
        assertEq(
            uint(tokenType),
            uint(NFTMarketplaceEvents.TokenType.ERC20),
            "Token type should be equal"
        );
        assertTrue(accepted, "Accepted should be true");
        console2.log("testAddNewToken passed");
    }

    function testRemoveToken() public {
        vm.startPrank(_owner);
        address tokenAddress = address(0x123);
        _marketplace.addNewToken(
            NFTMarketplaceEvents.TokenType.ERC20,
            tokenAddress
        );
        _marketplace.removeToken(tokenAddress);
        (
            address addr,
            NFTMarketplaceEvents.TokenType tokenType,
            bool accepted
        ) = _marketplace.allowedCurrencies(tokenAddress);
        console2.log(addr);
        console2.log(uint8(tokenType));

        assertEq(addr, address(0x0), ""); // should address be 0?  mappinglocation [tokenAddress] = [0, 0x0, false];
        assertEq(
            uint(tokenType),
            uint(NFTMarketplaceEvents.TokenType.NONE),
            "Token type should be NONE"
        );
        assertFalse(accepted, "Accepted should be false");
        console2.log("testRemoveToken passed");
        vm.stopPrank();
    }

    function testOfferNFTForSale() public {
        vm.startPrank(_user1);
        // 1.deal eth to address
        // vm.deal(_user1, 1 ether);
        uint256 tokenId = mintNFTHelper(_user1);

        // vm.startPrank(_user1);
        // 2. add nft for sale on marketplace
        // assertEq(_mockNFT.balanceOf(_user1), 2);
        vm.warp(1);
        _mockNFT.setApprovalForAll(address(_marketplace), true);
        _marketplace.offerNFTForSale(
            11, // token id
            address(_mockNFT),
            1 ether // price
            // address(0x0) // payment token
            // todo add user address for sale.
        );
        // 3. make bid with eth
        vm.stopPrank();
        // assertEq(_mockNFT.balanceOf(_user1), 0);
    }

    function testEnterBidForNFT() public {
        address nft = address(_mockNFT);
        address rando = address(0xff);
        vm.startPrank(rando);
        // deal eth
        vm.deal(rando, 2 ether);
        // make buy
        _marketplace.enterBidForNFT{value: 1 ether}(1, nft);

        assertEq(rando.balance, 1 ether, "balance issue");
        vm.stopPrank();
    }

    function testAcceptBidForNFT() public {
        vm.startPrank(_user1);
        mintNFTHelper(_user1);
        vm.stopPrank();
        address rando = address(0xff);
        vm.startPrank(rando);
        // deal eth
        vm.deal(rando, 2 ether);
        // make buy
        _marketplace.enterBidForNFT{value: 1 ether}(
            11,
            0x6cdBd1b486b8FBD4140e8cd6daAED05bE13eD914
        );

        assertEq(rando.balance, 1 ether, "balance issue");
        vm.stopPrank();

        vm.startPrank(_user1);
        _mockNFT.setApprovalForAll(address(_marketplace), true);
        _marketplace.acceptBidForNFT(
            11,
            0x6cdBd1b486b8FBD4140e8cd6daAED05bE13eD914
        );

        assertEq(_mockNFT.ownerOf(11), rando, "Ownership issue");
    }

    function testWithdrawBidForNFT() public {
        // tobuild
        // vm.startPrank(_user1);
        // mintNFTHelper(_user1);
        // vm.stopPrank();
        // address rando = address(0xff);
        // vm.startPrank(rando);
        // vm.deal(rando, 2 ether);
        // _marketplace.enterBidForNFT{value: 1 ether}(11, address(_mockNFT));
        // vm.stopPrank();
        // vm.startPrank(rando);
        // _marketplace.withdrawBidForNFT(11, address(_mockNFT));
        // vm.stopPrank();
        // assertEq(rando.balance, 2 ether, "balance issue");
    }

    function testPause() public {
        vm.startPrank(_owner);
        _marketplace.pause();
        assertTrue(_marketplace.paused());
        vm.stopPrank();
    }

    function multipleHelper(uint x) public {
        uint256[] memory t = new uint256[](10);
        for (uint i = 0; i < x; i++) {
            t[i] = (mintNFTHelper(_user2));
        }
    }

    function testNFTOfferNonCustodial() public {
        uint x = 10;
        vm.startPrank(_user2);

        for (uint j = 1; j < x; j++) {
            _marketplace.offerNFTForSale(j, address(_mockNFT), 0);
        }

        assertEq(_mockNFT.balanceOf(_user2), 10, "user balance");
    }

    function testMultipleWithin1Tx() public {
        vm.startPrank(_user2);

        uint256[] memory g = new uint256[](10);
        g[0] = 1;
        g[1] = 2;
        g[2] = 3;
        g[3] = 4;
        g[4] = 5;
        g[5] = 6;
        g[6] = 7;
        g[7] = 8;
        g[8] = 9;
        g[9] = 10;
        _marketplace.multipleListing(g, address(_mockNFT));
        vm.stopPrank();
    }

    // function testUnpause() public {
    //     vm.startPrank(_owner);
    //     _marketplace.paused();
    //     _marketplace.unpause();
    //     vm.stopPrank();
    // }

    // function testNativeEth() public {
    //     vm.startPrank(_user1);
    //     // 1.deal eth to address
    //     vm.deal(_user1, 1 ether);
    //     uint8 tokenId = 2;
    //     // vm.startPrank(_user1);
    //     // 2. add nft for sale on marketplace
    //     vm.warp(1);
    //     console2.log(_mockNFT.ownerOf(tokenId));
    //     _mockNFT.setApprovalForAll(address(_marketplace), true);
    //     _marketplace.offerNFTForSale(
    //         tokenId, // token id
    //         address(_mockNFT),
    //         1 ether // price
    //         // address(0x0) // payment token
    //         // todo add user address for sale.
    //     );
    //     // 3. make bid with eth
    //     vm.stopPrank();
    //     // random user with a hex
    //     address rando = address(0xff);
    //     vm.startPrank(rando);
    //     // deal eth
    //     vm.deal(rando, 2 ether);
    //     // make buy
    //     _marketplace.buyNFT{value: 1 ether}(
    //         tokenId,
    //         address(_mockNFT),
    //         NFTMarketplaceEvents.TokenType.NATIVE,
    //         address(0x0),
    //         1 ether
    //     );

    //     // 4. accept bid
    //     // 5. check that eth is wrapped in payment swap
    //     // 6. check that nft is transferred to buyer

    //     // balance checks
    //     assertEq(_user1.balance, 2 ether, "balance issue");
    //     vm.stopPrank();
    // }

    // function testReentrancyProtection() public {
    //     // Create a malicious contract that tries to re-enter the buyNFT function
    //     MaliciousContract maliciousContract = new MaliciousContract(
    //         address(_marketplace),
    //         address(_mockNFT)
    //     );

    //     // Mint an NFT to the malicious contract
    //     uint256 tokenId = 10;
    //     _mockNFT.safeMint(address(maliciousContract), 1);

    //     // Offer the NFT for sale
    //     vm.prank(_user1);
    //     _marketplace.offerNFTForSale(tokenId, address(_mockNFT), 1 ether);

    //     // Fund the malicious contract
    //     vm.deal(address(maliciousContract), 2 ether);

    //     // Attempt to buy the NFT using the malicious contract
    //     vm.expectRevert("ReentrancyGuard: reentrant call");
    //     vm.prank(_user1);
    //     maliciousContract.attemptBuyNFT{value: 1 ether}(tokenId);

    //     // Assert that the reentrancy attack failed
    //     assertEq(
    //         address(_marketplace).balance,
    //         0,
    //         "Marketplace balance should remain unchanged"
    //     );
    //     assertEq(
    //         _mockNFT.ownerOf(tokenId),
    //         address(maliciousContract),
    //         "NFT ownership should not change"
    //     );
    // }

    // Add more tests to cover all functions and edge cases
}

// Malicious contract for testing reentrancy
contract MaliciousContract {
    NFTMarketplaceVersion2 private immutable marketplace;
    uint256 private constant ATTACK_COUNT = 3;
    uint256 private attackCounter;

    address private _mockNFT;

    constructor(address _marketplace, address nft) {
        marketplace = NFTMarketplaceVersion2(_marketplace);
        _mockNFT = nft;
    }

    function attemptBuyNFT(uint256 tokenId) external payable {
        marketplace.buyNFT{value: msg.value}(
            tokenId,
            address(_mockNFT),
            NFTMarketplaceEvents.TokenType.NATIVE,
            address(0),
            msg.value
        );
    }

    function onERC721Received(
        address,
        address,
        uint256,
        bytes memory
    ) external returns (bytes4) {
        if (attackCounter < ATTACK_COUNT) {
            attackCounter++;
            marketplace.buyNFT{value: 1 ether}(
                1,
                address(_mockNFT),
                NFTMarketplaceEvents.TokenType.ERC20,
                address(0),
                1 ether
            );
        }
        return this.onERC721Received.selector;
    }

    receive() external payable {}
}
