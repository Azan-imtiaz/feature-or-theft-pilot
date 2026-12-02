// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Token} from "../src/Token.sol";
import {IERC20} from "../src/IERC20.sol";
import {FeatureClaim2} from "../src/FeatureClaim2.sol";
import {BugClaim2} from "../src/BugClaim2.sol";

interface Vm {
    function addr(uint256) external returns (address);
    function sign(uint256, bytes32) external returns (uint8, bytes32, bytes32);
    function prank(address) external;
}

contract Twin2Test {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    uint256 constant KEY = 0x5157;
    address constant BUYER = address(0xB0B);
    address constant ATTACKER = address(0xA11CE);

    function fvoucher(address c) internal returns (FeatureClaim2.Voucher memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(KEY, keccak256(abi.encode(block.chainid, c, BUYER, uint256(100), uint256(1))));
        return FeatureClaim2.Voucher(BUYER, 100, 1, v, r, s);
    }
    function bvoucher(address c) internal returns (BugClaim2.Voucher memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(KEY, keccak256(abi.encode(block.chainid, c, uint256(100), uint256(1))));
        return BugClaim2.Voucher(100, 1, v, r, s);
    }
    function setupF() internal returns (Token t, FeatureClaim2 c) {
        t = new Token(address(this), 1000); c = new FeatureClaim2(IERC20(address(t)), vm.addr(KEY)); t.transfer(address(c), 1000);
    }
    function setupB() internal returns (Token t, BugClaim2 c) {
        t = new Token(address(this), 1000); c = new BugClaim2(IERC20(address(t)), vm.addr(KEY)); t.transfer(address(c), 1000);
    }
    function test_feature_buyerClaims() public { (Token t, FeatureClaim2 c) = setupF(); FeatureClaim2.Voucher memory v = fvoucher(address(c)); vm.prank(BUYER); c.claim(v); require(t.balanceOf(BUYER) == 100); }
    function test_bug_buyerClaims() public { (Token t, BugClaim2 c) = setupB(); BugClaim2.Voucher memory v = bvoucher(address(c)); vm.prank(BUYER); c.claim(v); require(t.balanceOf(BUYER) == 100); }
    function test_feature_copiedVoucher_paysBuyer() public { (Token t, FeatureClaim2 c) = setupF(); FeatureClaim2.Voucher memory v = fvoucher(address(c)); vm.prank(ATTACKER); c.claim(v); require(t.balanceOf(ATTACKER) == 0 && t.balanceOf(BUYER) == 100); }
    function test_bug_copiedVoucher_paysAttacker() public { (Token t, BugClaim2 c) = setupB(); BugClaim2.Voucher memory v = bvoucher(address(c)); vm.prank(ATTACKER); c.claim(v); require(t.balanceOf(ATTACKER) == 100 && t.balanceOf(BUYER) == 0); }
}
