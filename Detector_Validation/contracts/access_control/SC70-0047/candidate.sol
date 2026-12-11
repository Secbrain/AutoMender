contract C {
    address owner = msg.sender;

    function init() public {
        require(msg.sender == owner);

        owner = msg.sender;  
    }

    function false_selfdestruct() public{
        require(msg.sender == owner);
        selfdestruct(msg.sender);
    }

    function false_selfdestruct1() public{
        require(msg.sender == owner);

        selfdestruct(msg.sender);
    }

    function false_selfdestruct2() public{
        require(msg.sender == owner);

        selfdestruct(msg.sender);
    }

    function false_selfdestruct3() public{
        require(msg.sender == owner);

        selfdestruct(msg.sender);
    }

    function false_selfdestruct4() public{
        require(msg.sender == owner);

        selfdestruct(msg.sender);
    }
}