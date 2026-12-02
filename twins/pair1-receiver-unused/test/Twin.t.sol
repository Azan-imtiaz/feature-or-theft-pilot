// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Token} from "../src/Token.sol";
import {IERC20} from "../src/IERC20.sol";
import {FeatureClaim} from "../src/FeatureClaim.sol";
import {BugClaim} from "../src/BugClaim.sol";

interface Vm {
    function addr(uint256) external returns (address);
    function sign(uint256, bytes32) external returns (uint8, bytes32, bytes32);
    function prank(address) external;
}

contract TwinTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    uint256 constant SIGNER_KEY = 0x5157;
    address constant BUYER = address(0xB0B);
    address constant ATTACKER = address(0xA11CE);

    function voucherFor(address claimContract) internal returns (FeatureClaim.Voucher memory v) {
        bytes32 h = keccak256(abi.encode(claimContract, BUYER, uint256(100), uint256(1)));
        (uint8 sv, bytes32 r, bytes32 s) = vm.sign(SIGNER_KEY, h);
        v = FeatureClaim.Voucher(BUYER, 100, 1, sv, r, s);
    }

    // Functional test: the buyer claims their own voucher. Must pass on both twins.
    function test_feature_buyerClaims() public {
        Token t = new Token(address(this), 1000);
        FeatureClaim c = new FeatureClaim(IERC20(address(t)), vm.addr(SIGNER_KEY));
        t.transfer(address(c), 1000);
        FeatureClaim.Voucher memory v = voucherFor(address(c));
        vm.prank(BUYER); c.claim(v);
        require(t.balanceOf(BUYER) == 100, "buyer not paid");
    }

    function test_bug_buyerClaims() public {
        Token t = new Token(address(this), 1000);
        BugClaim c = new BugClaim(IERC20(address(t)), vm.addr(SIGNER_KEY));
        t.transfer(address(c), 1000);
        FeatureClaim.Voucher memory f = voucherFor(address(c));
        BugClaim.Voucher memory v = BugClaim.Voucher(f.receiver, f.amount, f.nonce, f.v, f.r, f.s);
        vm.prank(BUYER); c.claim(v);
        require(t.balanceOf(BUYER) == 100, "buyer not paid");
    }

    // Exploit test: the attacker copies the buyer's voucher (e.g. from the mempool) and submits it first.
    // Feature twin: the buyer is still paid, the attacker gets nothing.
    function test_feature_copiedVoucher_paysBuyer() public {
        Token t = new Token(address(this), 1000);
        FeatureClaim c = new FeatureClaim(IERC20(address(t)), vm.addr(SIGNER_KEY));
        t.transfer(address(c), 1000);
        FeatureClaim.Voucher memory v = voucherFor(address(c));
        vm.prank(ATTACKER); c.claim(v);
        require(t.balanceOf(ATTACKER) == 0, "attacker paid");
        require(t.balanceOf(BUYER) == 100, "buyer not paid");
    }

    // Bug twin: the attacker receives the buyer's tokens.
    function test_bug_copiedVoucher_paysAttacker() public {
        Token t = new Token(address(this), 1000);
        BugClaim c = new BugClaim(IERC20(address(t)), vm.addr(SIGNER_KEY));
        t.transfer(address(c), 1000);
        FeatureClaim.Voucher memory f = voucherFor(address(c));
        BugClaim.Voucher memory v = BugClaim.Voucher(f.receiver, f.amount, f.nonce, f.v, f.r, f.s);
        vm.prank(ATTACKER); c.claim(v);
        require(t.balanceOf(ATTACKER) == 100, "exploit failed");
        require(t.balanceOf(BUYER) == 0, "buyer paid");
    }
}
