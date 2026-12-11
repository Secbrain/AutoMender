pragma solidity ^0.4.24;


contract B {
    address public owner = msg.sender;
    
    address public controlledTarget;
    constructor(address controlledCallee) public {
        require(controlledCallee != address(0));
        controlledTarget = controlledCallee;
    }

    function go() public payable {
        address target = controlledTarget;
        require(target.call.value(msg.value)());
        owner.transfer(address(this).balance);
    }
    
    function() public payable {
    }
}