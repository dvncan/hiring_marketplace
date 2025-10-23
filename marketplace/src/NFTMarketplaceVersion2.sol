// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../lib/openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";
import "../lib/ERC721A/contracts/IERC721A.sol";

import "../lib/openzeppelin-contracts/contracts/access/AccessControl.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol";
import {NFTMarketplaceEvents} from "./NFTMarketplaceEvents.sol";



contract NFTMarketplaceVersion2 is
    ReentrancyGuard,
    AccessControl,
    NFTMarketplaceEvents
{
    using SafeERC20 for IERC20;

    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");

    mapping(address => NFTMarketplaceEvents.MarketplaceCurrency)
        public allowedCurrencies;

    // mapping(uint => Offer) public _nftOfferedForSale;
    // mapping(uint => Bid) public _nftBids;

    mapping(address => mapping(uint => Offer)) public _nftOfferedForSale;
    mapping(address => mapping(uint => Bid)) public _nftBids;

    // can be moved into struct mapping address => bidTokeStruct
    mapping(address => uint256[]) public _tokenIdsForUserBids;
    mapping(address => uint256) public _pendingWithdrawals;
    constructor() {
        initialize();
    }

    function initialize() internal {
        // hardcoded users hex, dvnc, jman
        _grantRole(
            DEFAULT_ADMIN_ROLE,
            0x3458d5CBAC485bDda4B7439a18152195E93d134f
        );
        _grantRole(
            DEFAULT_ADMIN_ROLE,
            0x74B3a74b78946Fb126902c733Cf425Dd6c5aC91F
        );
        _grantRole(
            DEFAULT_ADMIN_ROLE,
            0xEA1B59f27e256433fcae1E82DBCF8b9f8f9f6C0C
        );

        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }


    function validateNFTOwnership(
        uint256 _tokenID,
        address _nftAddress,
        address _owner
    ) internal view {
        address currentOwner = IERC721A(_nftAddress).ownerOf(_tokenID);
        if (currentOwner != _owner) revert NotOwnerError();
    }

    // TODO: Consider adding a max length for the array
    // Offers multiple NFTs for sale. @params:
    // - tokenIds: The token ids of the NFTs to offer for sale.
    // - nft: The address of the NFT.
    function multipleListing(uint256[] memory tokenIds, address nft) public {
        require(
            tokenIds.length > 0 && tokenIds.length <= 100,
            "Invalid array length"
        );
        // loops through token ids.
        for (uint y = 0; y < tokenIds.length; y++) {
            // Checks token id is within bounds.
            validateTokenID(tokenIds[y], nft);
            // Checks NFT is owned by the user.
            validateNFTOwnership(tokenIds[y], nft, msg.sender);
            // Offers NFT for sale.
            offerNFTForSale(tokenIds[y], nft, 0);
        }
    }


    // Makes a payment. @params:
    // - _nftAddress: The address of the NFT.
    // - _tokenID: The token id of the NFT.
    // - _amount: The amount of the payment.
    function _makePayment(
        address _nftAddress, // this will need to be looked up
        uint256 _tokenID,
        uint256 _amount,
        address _payee,
        address _payer
    ) internal {
            // native tokens are paid from the contract's balance

            //send nft to buyer
            IERC721A(_nftAddress).safeTransferFrom(_payee, _payer, _tokenID);
            // send payment to seller
            (bool s, ) = payable(_payee).call{value: _amount}("");
            if (s == false) revert("payment error");

        emit PaymentComplete();
    }

    // Validates a token id. @params:
    // - tokenIndex: The token id to validate.
    // - _nftAddress: The address of the NFT.
    function validateTokenID(
        uint tokenIndex,
        address _nftAddress
    ) internal view {
        uint256 totalSupply = IERC721A(_nftAddress).totalSupply();
        if (tokenIndex >= totalSupply) revert("Token out of bounds");
    }


    // Removes an NFT from the marketplace. @params:
    // - _nftIndex: The token id of the NFT.
    // - _nftAddress: The address of the NFT.
    function NFTNoLongerForSale(
        uint _nftIndex,
        address _nftAddress
    ) public nonReentrant {
        validateTokenID(_nftIndex, _nftAddress);
        validateNFTOwnership(_nftIndex, _nftAddress, msg.sender);
        _nftOfferedForSale[_nftAddress][_nftIndex] = Offer(
            false,
            _nftIndex,
            msg.sender,
            0,
            address(0x0)
        );
        // remove bids
        emit NFTOfferRemoved(_nftIndex);
    }

    // Zeros out bids. @params:
    // - _nftIndex: The token id of the NFT.
    // - _nftAddress: The address of the NFT.
    function zeroBids(uint _nftIndex, address _nftAddress) internal {
        _nftBids[_nftAddress][_nftIndex] = Bid(
            false,
            _nftIndex,
            address(0x0),
            0
        );
    }

    // Offers an NFT for sale. @params:
    // - _nftIndex: The token id of the NFT.
    // - _nftAddress: The address of the NFT.
    // - minSalePriceInWei: The minimum sale price of the NFT.
    function offerNFTForSale(
        uint _nftIndex,
        address _nftAddress,
        uint minSalePriceInWei
    ) public nonReentrant {
        offerNFTForSaleToAddress(
            _nftIndex,
            _nftAddress,
            minSalePriceInWei,
            address(0x0)
        );
    }

    // Offers an NFT for sale to an address. @params:
    // - _nftIndex: The token id of the NFT.
    // - _nftAddress: The address of the NFT.
    // - minSalePriceInWei: The minimum sale price of the NFT.
    // - toAddress: The address of the buyer.
    function offerNFTForSaleToAddress(
        uint _nftIndex,
        address _nftAddress,
        uint minSalePriceInWei,
        address toAddress
    ) public nonReentrant {
        validateNFTOwnership(_nftIndex, _nftAddress, msg.sender);
        validateTokenID(_nftIndex, _nftAddress);
        _nftOfferedForSale[_nftAddress][_nftIndex] = Offer(
            true,
            _nftIndex,
            msg.sender,
            minSalePriceInWei,
            toAddress
        );
        emit NFTOfferCreated(_nftIndex, minSalePriceInWei, toAddress);
    }

    // Buys an NFT. @params:
    // - _nftIndex: The token id of the NFT.
    // - _nftAddress: The address of the NFT.
    // - _paymentToken: The address of the payment token.
    // - _amount: The amount of the payment.
    function buyNFT(
        uint _nftIndex,
        address _nftAddress,
        uint256 _amount
    ) public payable nonReentrant {
        validateTokenID(_nftIndex, _nftAddress);

        Offer memory offer = _nftOfferedForSale[_nftAddress][_nftIndex];
        if (!offer.isForSale) revert("nft is not for sale");
        if (offer.onlySellTo != address(0x0) && offer.onlySellTo != msg.sender)
            revert();
        if (msg.value != offer.minValue) revert("not enough ether");
        address seller = offer.seller;
        if (seller == msg.sender) revert("seller == msg.sender");
        validateNFTOwnership(_nftIndex, _nftAddress, seller);

        // zero out offers on nft
        _nftOfferedForSale[_nftAddress][_nftIndex] = Offer(
            false,
            _nftIndex,
            msg.sender,
            0,
            address(0x0)
        );

        // make payment
        _makePayment(
            address(_nftAddress),
            _nftIndex,
            _amount,
            seller,
            msg.sender
        );

        emit NFTBought(_nftIndex, msg.value, seller, msg.sender);
    }

    // Bids for an NFT. @params:
    // - _nftIndex: The token id of the NFT.
    // - _nftAddress: The address of the NFT.
    function enterBidForNFT(
        uint _nftIndex,
        address _nftAddress
    ) public payable nonReentrant {
        validateTokenID(_nftIndex, _nftAddress);

        if (msg.value == 0) revert("cannot enter bid of zero");
        Bid memory existing = _nftBids[_nftAddress][_nftIndex];
        //validate bid is greater than any previous bids
        if (msg.value <= existing.value) revert("your bid is too low");
        // now i need to send the old bid back to user

        // if old bid
        if (existing.value != 0) {
            //remove the old bid amount from the map value withdrawal
            sendAndZero(existing.bidder, existing.value);
        }

        // add bid to withdrawal total to user
        _pendingWithdrawals[msg.sender] += msg.value;

        // replace old bid amounts
        _nftBids[_nftAddress][_nftIndex] = Bid(
            true,
            _nftIndex,
            msg.sender,
            msg.value
        );
        // add bid value to list of user bids
        _tokenIdsForUserBids[msg.sender].push(_nftIndex);

        emit NFTBidEntered(_nftIndex, msg.value, msg.sender);
    }
    // Accepts a bid for an NFT. @params:
    // - _nftIndex: The token id of the NFT.
    // - _nftAddress: The address of the NFT.
    function acceptBidForNFT(
        uint _nftIndex,
        address _nftAddress
    ) public nonReentrant {
        validateNFTOwnership(_nftIndex, _nftAddress, msg.sender);
        // validate token id is correct
        validateTokenID(_nftIndex, _nftAddress);
        // seller
        address seller = msg.sender;
        //validate nft is held by the person writing function
        // validateNFTOwnership(_nftIndex, _nftAddress, seller);
        // get bid being accepted
        Bid memory bid = _nftBids[_nftAddress][_nftIndex];
        // check if zero
        if (bid.value == 0) revert("cannot enter bid of zero");
        // If i am accepting a bid then the price is ok
        // if (bid.value < minPrice) revert("your bid is too low");

        address bidder = bid.bidder;
        uint amount = bid.value;

        if (seller == bidder) revert("you already own this token");
        // zero out any offers for the nft
        zeroOffers(_nftIndex, _nftAddress, bidder);

        // zero out any bids for the nft
        zeroBids(_nftIndex, _nftAddress);

        _pendingWithdrawals[bidder] -= amount;
        (bool s, ) = payable(msg.sender).call{value: amount}("");
        if (!s) revert("payment failure");

        IERC721A(_nftAddress).safeTransferFrom(seller, bidder, _nftIndex);

        emit NFTBought(_nftIndex, amount, seller, bidder);
    }

    function zeroOffers(
        uint _nftIndex,
        address _nftAddress,
        address _bidder
    ) internal {
        _nftOfferedForSale[_nftAddress][_nftIndex] = Offer(
            false,
            _nftIndex,
            _bidder,
            0,
            address(0x0)
        );
    }

    // Bids are still escrow.

    // Withdraws all bids for an NFT. @params:
    // - _nftAddress: The address of the NFT.
    // - _userAddress: The address of the user.
    function externalWithdrawAllBids(
        address _nftAddress,
        address _userAddress
    ) public {
        if (msg.sender != _userAddress) revert("You are not authorized");
        _withdrawAllBidsLogic(_nftAddress, _userAddress);
    }

    // Withdraws all bids for an NFT. @params:
    // - _nftAddress: The address of the NFT.
    // - _userAddress: The address of the user.
    function internalWithdrawAllBids(
        address _nftAddress,
        address _userAddress
    ) public onlyRole(DEFAULT_ADMIN_ROLE) {
        _withdrawAllBidsLogic(_nftAddress, _userAddress);
    }

    // Withdraws all bids for an NFT. @params:
    // - _nftAddress: The address of the NFT.
    // - _userAddress: The address of the user.
    function _withdrawAllBidsLogic(
        address _nftAddress,
        address _userAddress
    ) internal {
        // get list of token ids from an nft address
        uint256 listLength = _tokenIdsForUserBids[_userAddress].length;
        // create loop around list length
        for (uint j = 0; j < listLength; j++) {
            // send
            uint _value = _nftBids[_nftAddress][
                _tokenIdsForUserBids[_userAddress][j]
            ].value;

            // remove bid from escrow pool & send to user
            uint index = _tokenIdsForUserBids[_userAddress][j];
            zeroBids(index, _nftAddress);
            sendAndZero(_userAddress, _value);
            emit NFTBidWithdrawn(index, _value, address(this));
        }
        // loop through list returning total to be withdrawn
    }

    // Sends and zeros out a bid. @params:
    // - _userAddress: The address of the user.
    // - _value: The value of the bid.
    function sendAndZero(address _userAddress, uint _value) internal {
        _pendingWithdrawals[_userAddress] -= _value;
        (bool s, ) = payable(_userAddress).call{value: _value}("");
        if (!s) revert("payment failure");
    }
}
