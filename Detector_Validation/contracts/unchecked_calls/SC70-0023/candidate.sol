pragma solidity ^0.4.24;
contract SendBack {
    mapping (address => uint) userBalances;
    function withdrawBalance() {  
		uint amountToWithdraw = userBalances[msg.sender];
		userBalances[msg.sender] = 0;
		require(msg.sender.send(amountToWithdraw));
	}

    function controlledDeposit() public payable {
        require(msg.value <= uint256(-1) - userBalances[msg.sender]);
        userBalances[msg.sender] += msg.value;
    }

}