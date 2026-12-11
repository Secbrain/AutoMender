pragma solidity ^0.4.22;

contract FindThisHash {
    bytes32 constant public hash = 0xc241b13d2be7e6008fa142cf5530b5f4ef076195b6266dd97fa08305e70c9005;

    mapping(address => bytes32) private repairCommitment;
    mapping(address => uint256) private repairCommitBlock;
    mapping(address => uint256) public controlledPrize;
    bool public controlledSolved;

    function commitSolution(bytes32 commitment) public {
        require(commitment != bytes32(0));
        repairCommitment[msg.sender] = commitment;
        repairCommitBlock[msg.sender] = block.number;
    }

    constructor() public payable {}  

    function solve(string solution) public {
        require(!controlledSolved);
        require(address(this).balance >= 1000 ether);
        controlledSolved = true;
        require(repairCommitBlock[msg.sender] != 0);
        require(block.number > repairCommitBlock[msg.sender]);
        require(repairCommitment[msg.sender] == keccak256(abi.encodePacked(msg.sender, solution)));
        delete repairCommitment[msg.sender];
        delete repairCommitBlock[msg.sender];
         
        require(hash == sha3(solution));
        controlledPrize[msg.sender] = 1000 ether;
    }

    function claimPrize(address recipient) public {
        require(recipient != address(0));
        uint256 amount = controlledPrize[msg.sender];
        require(amount > 0);
        controlledPrize[msg.sender] = 0;
        require(recipient.call.value(amount)());
    }

}