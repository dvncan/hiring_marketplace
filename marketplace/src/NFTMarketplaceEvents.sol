pragma solidity ^0.8.24;

contract NFTMarketplaceEvents {
    struct MarketplaceCurrency {
        address tokenAddress;
        TokenType tokenType;
        bool marketplaceAccepted;
    }

    error TokenTypeError();
    error NotOwnerError();
    error TokenNotForSaleError();
    error TokenAlreadyForSaleError();
    error TokenPriceNotMetError();
    error PriceInvalidError();
    error NotApprovedError();
    error NotApprovedOrOwnerError();
    

    enum TokenType {
        NONE,
        NATIVE,
        ERC20,
        ERC721,
        ERC1155
    }

    struct Offer {
        bool isForSale;
        uint nftIndex;
        address seller;
        uint minValue;
        address onlySellTo;
    }

    struct Bid {
        bool hasBid;
        uint nftIndex;
        address bidder;
        uint value;
    }

    event NewTokenAdded(TokenType t, address a);

    event TokenRemoved(address a);

    event PaymentComplete();

    event NFTOfferCreated(
        uint indexed nftIndex,
        uint minValue,
        address indexed toAddress
    );
    event NFTBidEntered(
        uint indexed nftIndex,
        uint value,
        address indexed fromAddress
    );
    event NFTBidWithdrawn(
        uint indexed nftIndex,
        uint value,
        address indexed fromAddress
    );
    event NFTBought(
        uint indexed nftIndex,
        uint value,
        address indexed fromAddress,
        address indexed toAddress
    );
    event NFTOfferRemoved(uint indexed nftIndex);
}
