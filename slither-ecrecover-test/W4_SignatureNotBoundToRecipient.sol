// SPDX-License-Identifier: MIT
// Test contract (1 Dec 2026). Not for deployment.
pragma solidity 0.8.24;

contract W4_SignatureNotBoundToRecipient {
    address public signer;
    mapping(bytes32 => bool) public used;
    constructor(address _signer) { signer = _signer; }
    receive() external payable {}

    // Voucher-style mistake: a real signer check, but the signed hash does not
    // include the recipient. Anyone holding any valid signature (for example one
    // copied from the mempool) can send the whole balance to any address.
    function payout(address payable to, bytes32 h, uint8 v, bytes32 r, bytes32 s) external {
        require(!used[h], "used");
        require(ecrecover(h, v, r, s) == signer, "bad signature");
        used[h] = true;
        to.transfer(address(this).balance);
    }
}
