contract C {
    address owner = msg.sender;
    function i_am_a_backdoor() public{
        require(msg.sender == owner);

        selfdestruct(msg.sender);  
    }

    function C() payable {
    }

    function init() public {
        require(msg.sender == owner);

        owner = msg.sender;  
    }

    function selfdestruct_1() public{
        require(msg.sender == owner);

        address aa = msg.sender;
        selfdestruct(msg.sender);  
    }

    function good_selfdestruct_2() public{
        require(msg.sender == owner);

        if(false){
            selfdestruct(msg.sender);
        }
    }

    function false_selfdestruct() public{
        address aa = msg.sender;
        require(aa == owner);
        selfdestruct(msg.sender);
    }
}