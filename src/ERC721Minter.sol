//SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

// version check 
// imports 
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions
// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions

// IMPORT YOR ERC721 FROM OZ 
import {ERC721} from "../lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import {PaymentToken} from "../src/PaymentToken.sol";
import {IERC20} from "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {ERC721URIStorage} from "../lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

contract ERC721Minter is ERC721URIStorage, Ownable {
    // forge install OpenZeppelin/openzeppelin-contracts
    error babaYouNoGetReached();
    error MaximumNftReached();
    error USERNFTCountReached();

    // this is an nft contract where people can mint NFTs of thier choice with the image they want.
    // users must pay some fungible token(TCH6)0.1ETHER as token payment for minting an NFT
    // have a fungible token added to the src

    uint256 public constant fee = 5e16;
    address public paymentToken;
    uint256 public incrementaId;
    uint256 public max_NFT_To_Mint = 10000;

    mapping (address user => uint8 amountMinted) public UserNFTCount;

    constructor(string memory _name, string memory _symbol, address _paymentToken) ERC721(_name, _symbol) Ownable(msg.sender) {
        paymentToken = _paymentToken;
    }


    function MintNFT(string memory _URI) external {
        UserNFTCount[msg.sender] += 1;
        uint256 id = incrementaId;
        // CEI
        // check THAT IN TOTAL ALL THE users must not mint more than 10k NFT
        // require(max_NFT_To_Mint <= 10000, "Maximum mint reached");
        if (incrementaId == max_NFT_To_Mint) {
            revert MaximumNftReached();
        }
        // CHECK THE USER IS HOLDING A CERTAIN AMOUNT OF OUR PAYMENT TOKEN

        // EACH USER CAN ONLY MINT 3 PER WALLET ADDRESS
        if (UserNFTCount[msg.sender] > 3) {
            revert USERNFTCountReached();
        }

        // first call is zero
        // effect
        // create the set token URI: this part does the minting
        _safeMint(msg.sender, id);
        SetTokenURI(id, _URI);
        incrementaId = id + 1;

        // interaction
        // payMintFEE : collect the fee to pay 
        payMintFee();
    }

    function sellNFT() public {
        
    }

    // ipfs://bafkreih4uizhbkofbv56lcyxdzv2vc6xb5uoqade5shd2gxct5gvbydgi4
    function SetTokenURI(uint256 _id, string memory URI) public  {
        _setTokenURI(_id, URI );
    }

    // function get Nft name

    // function getID

    function payMintFee() public {
        // if the caller doesnt have more than the fee amount revert the guy
        uint256 amount = IERC20(paymentToken).balanceOf(msg.sender);

        if (amount < fee) {
           revert babaYouNoGetReached();
        }
        // TRANSFER FEE FROM THE CALLER OF THIS FUNCTION TO THIS CONTRACT
        // address(this) -> contract address
        IERC20(paymentToken).transferFrom(msg.sender, address(this), fee);
    }

    function withdrawFee(uint256 amount) public onlyOwner {
        IERC20(paymentToken).transferFrom(address(this), msg.sender , amount);
    }
}