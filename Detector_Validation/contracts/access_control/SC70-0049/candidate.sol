pragma solidity ^0.5.1;
contract Test{

    address payable destination;  

    mapping (address => uint) balances;  

    address private repairOwner = msg.sender;

    constructor() payable public{
        balances[msg.sender] = 0;
    }

    function direct() public{
        require(msg.sender == repairOwner);
  
        require(msg.sender.send(address(this).balance));  
    }

    function init() public{
        require(msg.sender == repairOwner);
  
        destination = msg.sender;  
    }

    function indirect() public{
        require(msg.sender == repairOwner);
  
        require(destination.send(address(this).balance));
    }

    function nowithdraw() public{  
        uint val = balances[msg.sender];
        balances[msg.sender] = 0;
        require(msg.sender.send(val));  
    }

    function buy() payable public{  
        uint value_send = msg.value;  
        uint value_spent = 0 ;  
        uint remaining = value_send - value_spent;  
        require(msg.sender.send(remaining));  
}

}