pragma solidity ^0.4.24;

contract SimpleSuicide {
  address private repairOwner = msg.sender;

    function sudicideAnyone() {

    selfdestruct(msg.sender);
  }

}