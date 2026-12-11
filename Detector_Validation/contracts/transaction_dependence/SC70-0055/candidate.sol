pragma solidity ^0.4.16;

contract EthTxOrderDependenceMinimal {
    address public owner;
    bool public claimed;
    uint public reward;

    bool private repairRewardConfigured;

    mapping(address => bool) public controlledClaimants;
    function authorizeClaimant(address claimant) public {
        require(msg.sender == owner && !claimed && claimant != address(0));
        controlledClaimants[claimant] = true;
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

    function claimReward(uint256 submission) {
        require(repairRewardConfigured);
        require(controlledClaimants[msg.sender]);
        require (!claimed);
        require(submission < 10);
        claimed = true;
        msg.sender.transfer(reward);
    }
}