pragma solidity 0.4.26;

contract LuckyDoubler {
    uint256 public constant COMMIT_WINDOW = 1 days;
    uint256 public constant REVEAL_WINDOW = 1 days;
    uint256 public nextRound = 1;
    uint256 public totalEscrow;
    uint256 public totalCredits;
    mapping(address => uint256) public credits;
    bool private withdrawing;

    struct Round {
        address first;
        address second;
        bytes32 commitment0;
        bytes32 commitment1;
        bytes32 secret0;
        bytes32 secret1;
        uint256 stake;
        uint256 commitDeadline;
        uint256 revealDeadline;
        bool joined;
        bool revealed0;
        bool revealed1;
        bool closed;
        bool completed;
    }
    mapping(uint256 => Round) internal rounds;
    mapping(uint256 => uint256) internal values;
    event Opened(uint256 indexed id, address first, address second, uint256 stake);
    event Joined(uint256 indexed id);
    event Revealed(uint256 indexed id, address participant);
    event Completed(uint256 indexed id, bytes32 entropy, uint256 value);
    event Aborted(uint256 indexed id, uint8 reason);

    function commitmentFor(uint256 id, uint8 role, address participant, bytes32 secret)
        public view returns (bytes32)
    {
        require(role < 2);
        return keccak256(abi.encodePacked(address(this), id, role, participant, secret));
    }

    function _add(uint256 a, uint256 b) internal pure returns (uint256 c) {
        c = a + b;
        require(c >= a);
    }

    function _credit(address recipient, uint256 amount) internal {
        credits[recipient] = _add(credits[recipient], amount);
        totalCredits = _add(totalCredits, amount);
    }

    function _open(uint256 id, address peer, bytes32 commitment) internal {
        require(id == nextRound && nextRound < uint256(-1));
        require(peer != address(0) && peer != msg.sender);
        require(commitment != bytes32(0));
        require(msg.value > 0 && msg.value <= uint256(-1) / 2);
        nextRound += 1;
        Round storage r = rounds[id];
        r.first = msg.sender;
        r.second = peer;
        r.commitment0 = commitment;
        r.stake = msg.value;
        r.commitDeadline = _add(block.timestamp, COMMIT_WINDOW);
        totalEscrow = _add(totalEscrow, msg.value);
        emit Opened(id, msg.sender, peer, msg.value);
    }

    function join(uint256 id, bytes32 commitment) public payable {
        Round storage r = rounds[id];
        require(r.first != address(0) && !r.closed && !r.joined);
        require(msg.sender == r.second && block.timestamp < r.commitDeadline);
        require(commitment != bytes32(0) && msg.value == r.stake);
        r.commitment1 = commitment;
        r.joined = true;
        r.revealDeadline = _add(block.timestamp, REVEAL_WINDOW);
        totalEscrow = _add(totalEscrow, msg.value);
        emit Joined(id);
    }

    function reveal(uint256 id, bytes32 secret) public {
        Round storage r = rounds[id];
        require(r.joined && !r.closed && block.timestamp < r.revealDeadline);
        if (msg.sender == r.first) {
            require(!r.revealed0 && commitmentFor(id, 0, msg.sender, secret) == r.commitment0);
            r.secret0 = secret;
            r.revealed0 = true;
        } else {
            require(msg.sender == r.second);
            require(!r.revealed1 && commitmentFor(id, 1, msg.sender, secret) == r.commitment1);
            r.secret1 = secret;
            r.revealed1 = true;
        }
        emit Revealed(id, msg.sender);
        if (r.revealed0 && r.revealed1) {
            r.closed = true;
            r.completed = true;
            totalEscrow -= r.stake * 2;
            bytes32 entropy = keccak256(abi.encodePacked(address(this), id, r.secret0, r.secret1));
            uint256 beforeCredits = totalCredits;
            _settle(id, entropy);
            assert(totalCredits == _add(beforeCredits, r.stake * 2));
            emit Completed(id, entropy, values[id]);
        }
    }

    function expire(uint256 id) public {
        Round storage r = rounds[id];
        require(r.first != address(0) && !r.closed);
        if (!r.joined) {
            require(block.timestamp >= r.commitDeadline);
            r.closed = true;
            totalEscrow -= r.stake;
            _credit(r.first, r.stake);
            emit Aborted(id, 1);
        } else {
            require(block.timestamp >= r.revealDeadline);
            r.closed = true;
            totalEscrow -= r.stake * 2;
            if (r.revealed0 && !r.revealed1) {
                _credit(r.first, r.stake * 2);
            } else if (r.revealed1 && !r.revealed0) {
                _credit(r.second, r.stake * 2);
            } else {
                _credit(r.first, r.stake);
                _credit(r.second, r.stake);
            }
            emit Aborted(id, 2);
        }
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

    function result(uint256 id) public view returns (uint256) {
        require(rounds[id].completed);
        return values[id];
    }

    function state(uint256 id) public view returns
        (bool joined, bool firstRevealed, bool secondRevealed, bool closed, bool completed)
    {
        Round storage r = rounds[id];
        return (r.joined, r.revealed0, r.revealed1, r.closed, r.completed);
    }

    function deadlines(uint256 id) public view returns (uint256, uint256) {
        return (rounds[id].commitDeadline, rounds[id].revealDeadline);
    }

    function () public payable { revert(); }

    address public owner;
    mapping(uint256 => uint256) public limits;
    constructor() public { owner = msg.sender; }
    function changeOwner(address newOwner) public {
        require(msg.sender == owner && newOwner != address(0));
        owner = newOwner;
    }
    function rand(uint256 id, address peer, bytes32 commitment, uint256 max) public payable {
        require(msg.value == 1 && max > 0);
        limits[id] = max;
        _open(id, peer, commitment);
    }
    function _settle(uint256 id, bytes32 entropy) internal {
        Round storage r = rounds[id];
        values[id] = uint256(entropy) % limits[id];
        _credit(r.first, r.stake);
        _credit(r.second, r.stake);
    }
}
