pragma solidity ^0.4.18;

contract AMRepairERC20 {
    function transferFrom(address from, address to, uint256 value) public returns (bool);
}

contract EBU{
    
    function transfer(address from,address caddress,address[] _tos,uint[] v)public returns (bool){
        require(msg.sender == from);
        require(_tos.length > 0);
        require(v.length >= _tos.length);
        for(uint i=0;i<_tos.length;i++){
            require(AMRepairERC20(caddress).transferFrom(from, _tos[i], v[i]));
        }
        return true;
    }
}