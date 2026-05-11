// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.33;

// import the script contract std
import {Script} from "../lib/forge-std/src/Script.sol";
import {console} from "../lib/forge-std/src/console.sol";
import {ERC721Minter} from "../src/ERC721Minter.sol";
import {PaymentToken} from "../src/PaymentToken.sol";
import {Base64} from "../lib/openzeppelin-contracts/contracts/utils/Base64.sol";

contract DeployERC721NFTMinter is Script {
    address developer = 0x61F1DddBC2D68Fba5Be5591eD1CADD2105A1805c;

        string public first_NFT_IMAGE = string(
            abi.encodePacked(
                "data:application/json;base64,",
                Base64.encode(
                    bytes(
                        abi.encodePacked(
                            '{"name":"MONKEY NFT ID #1",',
                            '"description":"first monkey created, buy me please",',
                            '"image":"ipfs://bafkreih4uizhbkofbv56lcyxdzv2vc6xb5uoqade5shd2gxct5gvbydgi4"}'
                        )
                    )
                )
            )
        );


    //<contract name> public <deployment contract name>
    PaymentToken public paymentToken;
    ERC721Minter public erc721Minter;

    function run() public {
        vm.startBroadcast();

        // deploying the payment token 
        // "new" keyword - used to deploy a contract 
        paymentToken = new PaymentToken("PaymentTOken", "PTN");

        // logging it out 
        console.log("this is the payment token address", address(paymentToken));

        // minting the token to the address i want to use
        paymentToken.mint(100e18, developer);

        //deploy for nft 
        erc721Minter = new ERC721Minter("Minter", "MTR", address(paymentToken));
        console.log("this is the NFT contract", address(erc721Minter));

        paymentToken.approve(address(erc721Minter), type(uint256).max);
        erc721Minter.MintNFT(first_NFT_IMAGE);
        vm.stopBroadcast();
    }

    // abi.encode - USED WHEN YOU NEED TO DECODE AN INFORMATION, 
    // ABI.ENCODEPACKED - USED WHEN YOU DONT NEED TO DECODE AN INFORMATION.
    // concatenation: to join two or more same or differnt data types together. Example (string , uint)
    // abi.encode(AB + C) = AB, C ~ AB + C 
    // ABI.encodePacked( ab + c ) = ABC = ~ a + bc = abc abc = abc



    // rpc... https://rpc.sepolia.org

    // forge script script/DeployERC721NFTMinter.s.sol:DeployERC721NFTMinter --rpc-url https://eth-sepolia.g.alchemy.com/v2/UGhwswGgApn2IDbtKqGDS --private-key <private key> --broadcast --verify --ether-scan <etherscan api key>

    // cast wallet import <your name> --interactive

}