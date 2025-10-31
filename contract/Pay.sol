// SPDX-License-Identifier: MIT
pragma solidity >= 0.8.20;


import "@openzeppelin/contracts/access/Ownable.sol";


contract BAllPay is Ownable {

    address public immutable firstShareAddress;
    mapping (string => address) public orders;


    event Received(address sender, uint256 value);
    event PaySuccess(string indexed orderId, address indexed payAddress, uint256 indexed amount);


    constructor(address _firstShareAddress) Ownable(msg.sender) {
        firstShareAddress = _firstShareAddress;
    }


    fallback() external {}
    receive() external payable {
        emit Received(msg.sender, msg.value);
    }

    function pay(string calldata orderId) payable public {
        require(msg.value > 0, "PAY: Invalid Amount");
        require(orders[orderId] == address(0), "PAY: Order already exists");

        payable(firstShareAddress).transfer(msg.value);
        orders[orderId] = msg.sender;
        emit PaySuccess (orderId, msg.sender, msg.value);

    }

}