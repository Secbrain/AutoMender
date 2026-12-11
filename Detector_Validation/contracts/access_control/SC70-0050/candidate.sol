contract TxOrigin {

    address owner;  

    constructor() { owner = msg.sender; }  

    modifier onlyOwner {
        require(msg.sender == owner);  
        _;	
    }

    function bug0() {  
        require(msg.sender == owner);  
    }

    function bug2() {  
        if (msg.sender == owner) {  
            revert();
        }
    }

    function bug3() {  
        if ((msg.sender != owner) || (tx.origin != msg.sender)) {  
            revert();
        }
    }

    function bug4() {  
        assert(msg.sender != owner);  
    }

    function bug5() {  
        while(msg.sender != owner)  
    	{
    	    break;
    	}
    }

    function bug6() {  
	   address medi = msg.sender;  
        require(medi == owner);  
    }

    function legit0(){  
        require(tx.origin == msg.sender);  
    }
    
    function legit1(){  
        require(msg.sender == owner);
        owner.transfer(address(this).balance);  
    }
}