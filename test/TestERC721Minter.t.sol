// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.33;


import {Test} from "../lib/forge-std/src/Test.sol";
import {PaymentToken} from "../src/PaymentToken.sol";
import {ERC721Minter} from "../src/ERC721Minter.sol";

contract TestERC721Minter is Test {
    PaymentToken public paymentToken;
    ERC721Minter public eRC721Minter;
    address deployer;
    address minter;

    function setUp() public {
        // actors 
        deployer = makeAddr("paymentTOken");
        minter = makeAddr("Minter");

        // set up our contract: deploy
        paymentToken = new PaymentToken("Tests Please", "Test");
        eRC721Minter = new ERC721Minter("Tests Please", "Test", address(paymentToken));

        // give out fake money -> deal
        vm.deal(deployer, 100e18);
        vm.deal(minter, 100e18);

        paymentToken.mint(100e18, deployer);
        paymentToken.mint(100e18, minter);
    }


    // 1. payMintFee
    function testPayMintFee() public {
        // test that the money is being paid to the right contract 
        vm.startPrank(minter);

        // apporve that erc721 contract can spend money on behalf of minter
        paymentToken.approve(address(eRC721Minter), 5e16);
        eRC721Minter.payMintFee(); 
        
        assertEq(paymentToken.balanceOf(address(eRC721Minter)), 5e16);
        vm.stopPrank();
    }
    
    // 2. SetTokenURI

    // mintNFT
}