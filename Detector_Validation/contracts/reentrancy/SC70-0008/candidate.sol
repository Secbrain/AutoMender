pragma solidity ^0.4.24;

contract Reentrancy_cross_function {

     
    mapping (address => uint) private userBalances;

    bool private controlledLock;
    modifier controlledNonReentrant() {
        require(!controlledLock);
        controlledLock = true;
        _;
        controlledLock = false;
    }

    function transfer(address to, uint amount) controlledNonReentrant {
        if (userBalances[msg.sender] >= amount) {
            userBalances[to] += amount;
            userBalances[msg.sender] -= amount;
        }
    }

    function withdrawBalance() public controlledNonReentrant {
        uint amountToWithdraw = userBalances[msg.sender];
        userBalances[msg.sender] = 0;
        (bool success, ) = msg.sender.call.value(amountToWithdraw)("");  
        require(success);
    }

    function controlledDeposit() public payable controlledNonReentrant {
        require(msg.value <= uint256(-1) - userBalances[msg.sender]);
        userBalances[msg.sender] += msg.value;
    }

}