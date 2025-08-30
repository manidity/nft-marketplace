// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC721 {
    function transferFrom(address from, address to, uint tokenId) external;
}

contract Marketplace {
    struct Listing {
        address seller;
        uint price;
    }

    mapping(address => mapping(uint => Listing)) public listings;

    event ItemListed(address indexed nft, uint indexed tokenId, address seller, uint price);
    event ItemSold(address indexed nft, uint indexed tokenId, address buyer, uint price);

    function listItem(address nft, uint tokenId, uint price) external {
        require(price > 0, "Price must be > 0");

        IERC721(nft).transferFrom(msg.sender, address(this), tokenId);

        listings[nft][tokenId] = Listing(msg.sender, price);
        emit ItemListed(nft, tokenId, msg.sender, price);
    }

    function buyItem(address nft, uint tokenId) external payable {
        Listing memory item = listings[nft][tokenId];
        require(item.price > 0, "Item not for sale");
        require(msg.value >= item.price, "Insufficient payment");

        delete listings[nft][tokenId];

        payable(item.seller).transfer(msg.value);
        IERC721(nft).transferFrom(address(this), msg.sender, tokenId);

        emit ItemSold(nft, tokenId, msg.sender, item.price);
    }
}
