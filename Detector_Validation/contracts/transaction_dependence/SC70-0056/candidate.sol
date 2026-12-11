pragma solidity ^0.4.16;

contract EthTxOrderDependenceMinimal {
    address public owner;
    bool public claimed;
    uint public reward;

    bool private repairRewardConfigured;

    mapping(address => bytes32) public controlledClaimCommitment;
    mapping(address => uint256) public controlledClaimBlock;
    function commitClaim(bytes32 digest) public {
        require(repairRewardConfigured && !claimed && digest != bytes32(0));
        controlledClaimCommitment[msg.sender] = digest;
        controlledClaimBlock[msg.sender] = block.number;
    }

    function EthTxOrderDependenceMinimal() public {
        owner = msg.sender;
    }

    function setReward() public payable {
        require(!repairRewardConfigured);
        repairRewardConfigured = true;
        require (!claimed);

        require(msg.sender == owner);
        owner.transfer(reward);
        reward = msg.value;
    }

    function claimReward(uint256 submission, bytes32 salt) {
        require(controlledClaimBlock[msg.sender] != 0 && block.number > controlledClaimBlock[msg.sender]);
        require(controlledClaimCommitment[msg.sender] == keccak256(abi.encodePacked(msg.sender, submission, salt)));
        delete controlledClaimCommitment[msg.sender];
        delete controlledClaimBlock[msg.sender];
        require(repairRewardConfigured);
        require (!claimed);
        require(submission < 10);
        claimed = true;
        msg.sender.transfer(reward);
    }
}