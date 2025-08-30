const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("NFT Marketplace", function () {
  let MyNFT, nft, Marketplace, marketplace, owner, seller, buyer;

  beforeEach(async function () {
    [owner, seller, buyer] = await ethers.getSigners();

    MyNFT = await ethers.getContractFactory("MyNFT");
    nft = await MyNFT.deploy();
    await nft.deployed();

    Marketplace = await ethers.getContractFactory("Marketplace");
    marketplace = await Marketplace.deploy();
    await marketplace.deployed();

    // Mint NFT to seller
    await nft.connect(owner).mint(seller.address);
  });

  it("Should list and buy NFT", async function () {
    // Seller approves marketplace
    await nft.connect(seller).approve(marketplace.address, 0);

    // Seller lists NFT
    await marketplace.connect(seller).listItem(nft.address, 0, ethers.utils.parseEther("1"));

    // Buyer buys NFT
    await marketplace.connect(buyer).buyItem(nft.address, 0, { value: ethers.utils.parseEther("1") });

    expect(await nft.ownerOf(0)).to.equal(buyer.address);
  });
});
