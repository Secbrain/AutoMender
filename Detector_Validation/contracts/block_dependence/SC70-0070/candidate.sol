pragma solidity 0.4.26;

contract Ethraffle_v4b {
    uint256 public constant prize = 2.5 ether;
    uint256 public constant fee = 0.03 ether;
    uint256 public constant totalTickets = 1;
    uint256 public constant pricePerTicket = prize + fee;
    address public feeAddress;
    uint256 public raffleId = 1;
    uint256 public totalEscrow;
    uint256 public totalCredits;
    mapping(address => uint256) public credits;
    mapping(uint256 => address) public contestants;
    mapping(uint256 => bool) public completed;
    bool private withdrawing;

    event TicketPurchase(uint256 indexed id, address contestant, uint256 number);
    event RaffleResult(uint256 indexed id, uint256 winningNumber, address winningAddress);

    constructor() public { feeAddress = msg.sender; }

    function _add(uint256 a, uint256 b) internal pure returns (uint256 c) {
        c = a + b;
        require(c >= a);
    }

    function _credit(address recipient, uint256 amount) internal {
        credits[recipient] = _add(credits[recipient], amount);
        totalCredits = _add(totalCredits, amount);
    }

    function buyTickets(uint256 id) public payable {
        require(id == raffleId && id < uint256(-1));
        require(msg.value == pricePerTicket && contestants[id] == address(0));
        contestants[id] = msg.sender;
        totalEscrow = _add(totalEscrow, msg.value);
        emit TicketPurchase(id, msg.sender, 0);
    }

    function chooseWinner(uint256 id) public {
        require(id == raffleId && contestants[id] != address(0) && !completed[id]);
        completed[id] = true;
        raffleId = _add(raffleId, 1);
        totalEscrow -= pricePerTicket;
        _credit(contestants[id], prize);
        _credit(feeAddress, fee);
        emit RaffleResult(id, 0, contestants[id]);
    }

    function result(uint256 id) public view returns (uint256) {
        require(completed[id]);
        return 0;
    }

    function withdraw(address recipient) public {
        require(!withdrawing && recipient != address(0));
        uint256 amount = credits[msg.sender];
        require(amount > 0);
        credits[msg.sender] = 0;
        totalCredits -= amount;
        withdrawing = true;
        require(recipient.call.value(amount)());
        withdrawing = false;
    }

    function () public payable { revert(); }
}
