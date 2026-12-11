contract C{
    address owner = msg.sender;  

    function i_am_a_backdoor() public{
        require(msg.sender == owner);
  
        selfdestruct(msg.sender);  
    }

    function selfdestruct_1() public{
        require(msg.sender == owner);
  
        address aa = msg.sender;
        selfdestruct(msg.sender);  
    }

     
	 
     

    function good_selfdestruct() public{  
    	address aa = msg.sender;
    	require(aa == owner);
        selfdestruct(msg.sender);  
    }
}