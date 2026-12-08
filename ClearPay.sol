// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

/// @notice Educational testnet-only escrow for a standard six-decimal USDC token.
/// @dev No administrator, adjudication or automatic execution. Not audited.
contract ClearPay {
    enum Status { Created, Funded, Delivered, Released, Refunded }
    struct Invoice {
        address merchant;
        address customer;
        uint256 amount;
        uint64 deadline;
        Status status;
    }
    IERC20 public immutable token;
    uint256 public nextId = 1;
    mapping(uint256 => Invoice) public invoices;
    bool private locked;

    event InvoiceCreated(uint256 indexed id, address indexed merchant, address indexed customer, uint256 amount, uint64 deadline);
    event Funded(uint256 indexed id);
    event Delivered(uint256 indexed id);
    event Released(uint256 indexed id);
    event Refunded(uint256 indexed id);

    modifier nonReentrant() {
        require(!locked, "Reentrant call");
        locked = true;
        _;
        locked = false;
    }

    constructor(address tokenAddress) {
        require(tokenAddress.code.length > 0, "Token must be a contract");
        token = IERC20(tokenAddress);
    }

    function createInvoice(address customer, uint256 amount, uint64 deadline) external returns (uint256 id) {
        require(customer != address(0) && customer != msg.sender, "Invalid customer");
        require(amount > 0 && deadline > block.timestamp, "Invalid terms");
        id = nextId++;
        invoices[id] = Invoice(msg.sender, customer, amount, deadline, Status.Created);
        emit InvoiceCreated(id, msg.sender, customer, amount, deadline);
    }

    function fund(uint256 id) external nonReentrant {
        Invoice storage i = invoices[id];
        require(msg.sender == i.customer && i.status == Status.Created, "Cannot fund");
        require(block.timestamp < i.deadline, "Expired");
        i.status = Status.Funded;
        require(token.transferFrom(msg.sender, address(this), i.amount), "Transfer failed");
        emit Funded(id);
    }

    function markDelivered(uint256 id) external {
        Invoice storage i = invoices[id];
        require(msg.sender == i.merchant && i.status == Status.Funded, "Cannot mark delivered");
        require(block.timestamp < i.deadline, "Expired");
        i.status = Status.Delivered;
        emit Delivered(id);
    }

    function release(uint256 id) external nonReentrant {
        Invoice storage i = invoices[id];
        require(msg.sender == i.customer && i.status == Status.Delivered, "Cannot release");
        require(block.timestamp < i.deadline, "Expired");
        i.status = Status.Released;
        require(token.transfer(i.merchant, i.amount), "Transfer failed");
        emit Released(id);
    }

    function refund(uint256 id) external nonReentrant {
        Invoice storage i = invoices[id];
        require(i.status == Status.Funded || i.status == Status.Delivered, "Cannot refund");
        require(msg.sender == i.merchant || (msg.sender == i.customer && block.timestamp >= i.deadline), "Refund not permitted");
        i.status = Status.Refunded;
        require(token.transfer(i.customer, i.amount), "Transfer failed");
        emit Refunded(id);
    }
}
