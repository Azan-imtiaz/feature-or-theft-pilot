// SPDX-License-Identifier: MIT
// Test contract (1 Dec 2026). Not for deployment.
pragma solidity 0.8.24;

contract W2_IgnoredEcrecover {
    address public signer;
    mapping(bytes32 => bool) public used;
    constructor(address _signer) { signer = _signer; }
    receive() external payable {}

    // ecrecover is called but its result is ignored: anyone can still pay out.
    function payout(address payable to, bytes32 h, uint8 v, bytes32 r, bytes32 s) external {
        ecrecover(h, v, r, s);
        to.transfer(address(this).balance);
    }
}
