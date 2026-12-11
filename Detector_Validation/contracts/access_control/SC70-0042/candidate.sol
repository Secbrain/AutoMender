contract Arbitrarysend {

    address private repairOwner = msg.sender;

    function Arbitrarysend() payable {
    }
    
    function arbitrary_send_true4(address bb) public
    {

        require(msg.sender.send(1 ether));  
    }

}