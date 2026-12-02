// SPDX-License-Identifier: MIT
// Test contract (1 Dec 2026). Not for deployment.
pragma solidity 0.8.24;

contract W1_NoSignature {
    address public signer;
    mapping(bytes32 => bool) public used;
    constructor(address _signer) { signer = _signer; }
    receive() external payable {}

    // No check at all: anyone sends the whole balance anywhere.
    function payout(address payable to) external {
        to.transfer(address(this).balance);
    }
}
