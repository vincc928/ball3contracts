// SPDX-License-Identifier: MIT
pragma solidity >= 0.8.20;


import "./OwnableManager.sol";
import "./SafeMath.sol";
import "@openzeppelin/contracts/token/ERC1155/extensions/ERC1155Supply.sol";
import "@openzeppelin/contracts/utils/Strings.sol";


library Counters {
    using SafeMath for uint256;

    struct Counter {
        // This variable should never be directly accessed by users of the library: interactions must be restricted to
        // the library's function. As of Solidity v0.5.2, this cannot be enforced, though there is a proposal to add
        // this feature: see https://github.com/ethereum/solidity/issues/4637
        uint256 _value; // default: 0
    }

    function initCounter(Counter storage counter, uint256 value_) internal {
        counter._value = value_;
    }

    function current(Counter storage counter) internal view returns (uint256) {
        return counter._value;
    }

    function increment(Counter storage counter) internal {
        // The {SafeMath} overflow check can be skipped here, see the comment at the top
        counter._value += 1;
    }

    function decrement(Counter storage counter) internal {
        counter._value = counter._value.sub(1);
    }
}


contract BAll3GameProps is OwnableManager, ERC1155Supply {
    using Counters for Counters.Counter;

    Counters.Counter private _tokenIds;
    mapping (string => OperateRecord) public operateIds;
    string private _name;
    string private _symbol;
    string private _baseURI;
    bool public publicTraded;


    event Airdrop(address indexed from, address indexed to, uint256 indexed quantity, uint256 tokenId, string operateId, uint256 timestamp);

    struct OperateRecord {
        address owner;
        uint256 users;
        uint256 total;
        uint256 tokenId;
        uint256 timestamp;
        string operateId;
        bool completed;
    }


    constructor() ERC1155("") {
        _name = "BALL3: Game Props";
        _symbol = "Game Props";
        _baseURI = "";
        publicTraded = false;

        _tokenIds.initCounter(1000);
    }


    function nextTokenId() public view returns (uint256) {
        return _tokenIds.current() + 1;
    }

    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function baseURI() public view returns (string memory) {
        return _baseURI;
    }

    function tokenURI(uint256 tokenId) public view returns (string memory) {
        return uri(tokenId);
    }

    function uri(uint256 tokenId) public view override returns (string memory) {
        return bytes(_baseURI).length > 0 ? string.concat(_baseURI, Strings.toString(tokenId), ".json") : super.uri(tokenId);
    }

    function _update(address from, address to, uint256[] memory ids, uint256[] memory values) internal virtual override {
        if (publicTraded == false) {
            require(isRole(1), "_UPDATE: Non owner");
        }

        super._update(from, to, ids, values);
    }

    function setApprovalForAll(address operator, bool approved) public virtual override {
        if (publicTraded == false) {
            require(isRole(1), "SET_APPROVAL_FOR_ALL: Non owner");
        }

        _setApprovalForAll(_msgSender(), operator, approved);
    }

    function burn(address account, uint256 id, uint256 value) public virtual {
        require(
            account == _msgSender() || isApprovedForAll(account, _msgSender()),
            "ERC1155: caller is not owner nor approved"
        );

        if (publicTraded == false) {
            require(isRole(1), "BURN: Non owner");
        }

        _burn(account, id, value);
    }

    function burnBatch(address account, uint256[] memory ids, uint256[] memory values) public virtual {
        require(
            account == _msgSender() || isApprovedForAll(account, _msgSender()),
            "ERC1155: caller is not owner nor approved"
        );

        if (publicTraded == false) {
            require(isRole(1), "BURN_BATCH: Non owner");
        }

        _burnBatch(account, ids, values);
    }

    function batchBalanceOf(address account, uint256[] memory tokenIds) public view returns (uint256[] memory) {
        uint256[] memory vals = new uint256[](tokenIds.length);

        for (uint8 i = 0; i < tokenIds.length; i++)
            vals[i] = balanceOf(account, tokenIds[i]);

        return vals;
    }




    function setPublicTraded(uint8 trade_) onlyOwner public {
        publicTraded = (trade_ == 1);
    }

    function setMetaUri(string memory uri_) onlyOwner public {
        _baseURI = uri_;
        _setURI(uri_);
    }

    function mint(address owner, uint256 quantity) onlyAdmin public {
        _tokenIds.increment();
        uint256 id = _tokenIds.current();
        _mint(owner, id, quantity, "");
    }

    function mintTo(address owner, uint256 quantity, uint256 tokenId) onlyAdmin public {
        _mint(owner, tokenId, quantity, "");
    }

    function batchTransfer(
        address[] calldata froms,
        address[] calldata tos,
        uint256[] calldata quantitys,
        uint256 tokenId,
        string calldata operateId
    ) onlyAdmin public {
        require(!operateIds[operateId].completed, "BATCH_TRANSFER: operateId is invalid");

        uint256 total = 0;
        for (uint8 i = 0; i < quantitys.length && i < froms.length && i < tos.length; i++) {
            total = total + quantitys[i];
        }

        for (uint8 i = 0; i < froms.length && i < tos.length && i < quantitys.length; i++) {
            _safeTransferFrom(froms[i], tos[i], tokenId, quantitys[i], "");
            emit Airdrop(froms[i], tos[i], quantitys[i], tokenId, operateId, block.timestamp);
        }

        operateIds[operateId] = OperateRecord(msg.sender, quantitys.length, total, tokenId, block.timestamp, operateId, true);
    }



}
