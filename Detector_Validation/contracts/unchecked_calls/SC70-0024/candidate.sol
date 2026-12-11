pragma solidity ^0.4.16;

contract RealOldFuckMaker {
    address fuck;
    
     
     
    constructor(address controlledCallee) public {
        require(controlledCallee != address(0));
        fuck = controlledCallee;
    }

    function makeOldFucks(uint32 number) {
        uint32 i;
        for (i = 0; i < number; i++) {
            require(fuck.call(bytes4(sha3("giveBlockReward()"))));
        }
    }
}