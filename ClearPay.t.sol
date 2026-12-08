// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import "../src/ClearPay.sol";

interface Vm {
    function prank(address) external;
    function expectRevert() external;
    function warp(uint256) external;
}
contract MockUSDC is IERC20 {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    function mint(address to, uint256 amount) external { balanceOf[to] += amount; }
    function approve(address spender, uint256 amount) external returns (bool) { allowance[msg.sender][spender] = amount; return true; }
    function transfer(address to, uint256 amount) external returns (bool) { balanceOf[msg.sender] -= amount; balanceOf[to] += amount; return true; }
    function transferFrom(address from, address to, uint256 amount) external returns (bool) { allowance[from][msg.sender] -= amount; balanceOf[from] -= amount; balanceOf[to] += amount; return true; }
}
contract ClearPayTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    MockUSDC token;
    ClearPay escrow;
    address merchant = address(0xA11CE);
    address customer = address(0xB0B);
    address outsider = address(0xCAFE);
    uint256 constant AMOUNT = 2500e6;
    uint64 deadline;
    function setUp() public {
        token = new MockUSDC(); escrow = new ClearPay(address(token));
        token.mint(customer, AMOUNT * 2);
        deadline = uint64(block.timestamp + 1 days);
        vm.prank(merchant); escrow.createInvoice(customer, AMOUNT, deadline);
        vm.prank(customer); token.approve(address(escrow), AMOUNT * 2);
    }
    function _fund() internal { vm.prank(customer); escrow.fund(1); }
    function _deliver() internal { vm.prank(merchant); escrow.markDelivered(1); }
    function _status(uint256 id) internal view returns (ClearPay.Status s) { (,,,,s) = escrow.invoices(id); }
    function testHappyPath() public {
        _fund(); require(token.balanceOf(address(escrow)) == AMOUNT); _deliver();
        vm.prank(customer); escrow.release(1);
        require(token.balanceOf(merchant) == AMOUNT && token.balanceOf(address(escrow)) == 0);
        require(_status(1) == ClearPay.Status.Released);
    }
    function testMerchantCannotRelease() public { _fund(); _deliver(); vm.expectRevert(); vm.prank(merchant); escrow.release(1); }
    function testOutsiderCannotFund() public { vm.expectRevert(); vm.prank(outsider); escrow.fund(1); }
    function testOutsiderCannotDeliver() public { _fund(); vm.expectRevert(); vm.prank(outsider); escrow.markDelivered(1); }
    function testOutsiderCannotRefund() public { _fund(); vm.expectRevert(); vm.prank(outsider); escrow.refund(1); }
    function testCannotReleaseBeforeDelivery() public { _fund(); vm.expectRevert(); vm.prank(customer); escrow.release(1); }
    function testCustomerCannotRefundEarly() public { _fund(); vm.expectRevert(); vm.prank(customer); escrow.refund(1); }
    function testMerchantRefund() public { _fund(); _deliver(); vm.prank(merchant); escrow.refund(1); require(token.balanceOf(customer) == AMOUNT * 2); require(_status(1) == ClearPay.Status.Refunded); }
    function testExpiredCustomerRefund() public { _fund(); _deliver(); vm.warp(deadline); vm.prank(customer); escrow.refund(1); require(token.balanceOf(customer) == AMOUNT * 2); }
    function testExpiredReleaseRejected() public { _fund(); _deliver(); vm.warp(deadline); vm.expectRevert(); vm.prank(customer); escrow.release(1); }
    function testExpiredFundRejected() public { vm.warp(deadline); vm.expectRevert(); vm.prank(customer); escrow.fund(1); }
    function testDoubleFundRejected() public { _fund(); vm.expectRevert(); vm.prank(customer); escrow.fund(1); }
    function testDoubleReleaseRejected() public { _fund(); _deliver(); vm.prank(customer); escrow.release(1); vm.expectRevert(); vm.prank(customer); escrow.release(1); }
    function testRefundAfterReleaseRejected() public { _fund(); _deliver(); vm.prank(customer); escrow.release(1); vm.expectRevert(); vm.prank(merchant); escrow.refund(1); }
    function testInvalidTerms() public { vm.expectRevert(); vm.prank(merchant); escrow.createInvoice(merchant, AMOUNT, deadline); }
    function testTwoInvoicesStayIsolated() public {
        _fund(); vm.prank(merchant); escrow.createInvoice(customer, AMOUNT, deadline);
        vm.prank(customer); escrow.fund(2); vm.prank(merchant); escrow.refund(1);
        require(token.balanceOf(address(escrow)) == AMOUNT); require(_status(2) == ClearPay.Status.Funded);
    }
}
