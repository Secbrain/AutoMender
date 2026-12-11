pragma solidity ^0.4.24;

contract IntegerOverflowAdd {
    mapping (address => uint256) public balanceOf;

     
    constructor(uint256 controlledInitialSupply) public {
        balanceOf[msg.sender] = controlledInitialSupply;
    }

    function transfer(address _to, uint256 _value) public{
         
        require(balanceOf[msg.sender] >= _value);
        balanceOf[msg.sender] -= _value;
        require(_value <= uint256(-1) - balanceOf[_to]);
        balanceOf[_to] += _value;
}

}