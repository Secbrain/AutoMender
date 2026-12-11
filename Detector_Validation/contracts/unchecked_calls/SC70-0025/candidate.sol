pragma solidity ^0.4.23;

 

contract keepMyEther {
    mapping(address => uint256) public balances;
    
    function () payable public {
        balances[msg.sender] += msg.value;
    }
    
    function withdraw() public {
        uint256 withdrawal = balances[msg.sender];
        balances[msg.sender] = 0;
        require(msg.sender.call.value(withdrawal)());
    }
}