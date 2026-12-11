pragma solidity ^0.5.0;  

contract TxOrigin {

    address payable owner;  

    constructor() public{ owner = msg.sender; }

    function bug0() public{  
        require(msg.sender == owner);  
    }

    function bug2() public{  
        if (msg.sender != owner) {  
            revert();
        }
    }

    function legit0() public{  
        require(tx.origin == msg.sender);  
    }
    
    function legit1() public{  
        require(msg.sender == owner);
        owner.transfer(address(this).balance);  
    }
}