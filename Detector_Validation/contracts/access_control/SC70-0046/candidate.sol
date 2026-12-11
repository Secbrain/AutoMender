pragma solidity ^0.5.4;  

contract Contract {

    address payable owner;  

    constructor () public{
        owner = msg.sender;
    }

    function test1() public {  
        require(tx.origin == owner);  
        msg.sender.require(240194);  
    }

    function test2() public {  
        require(msg.sender == owner);
    }

    function test3() public {
        require(msg.sender == owner);
        require(msg.sender.send(240194));  
    }

    function test4() public {
        require(msg.sender == owner);  
        selfdestruct(owner);  
    }
}
