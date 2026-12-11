pragma solidity 0.4.24;  

contract HoneyPot {
    address addr;  
    function withdraw() public payable {  
        addr.transfer(42 ether);
    }
	
}