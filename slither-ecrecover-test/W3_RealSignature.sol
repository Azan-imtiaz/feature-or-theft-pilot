// SPDX-License-Identifier: MIT
// Test contract (1 Dec 2026). Not for deployment.
pragma solidity 0.8.24;

contract W3_RealSignature {
    address public signer;
    mapping(bytes32 => bool) public used;
    constructor(address _signer) { signer = _signer; }
    receive() external payable {}

    // Control: the signer must approve this exact recipient and amount, once.
    function payout(address payable to, uint256 amount, uint256 nonce, uint8 v, bytes32 r, bytes32 s) external {
        bytes32 h = keccak256(abi.encode(address(this), to, amount, nonce));
        require(!used[h], "used");
        require(ecrecover(h, v, r, s) == signer, "bad signature");
        used[h] = true;
        to.transfer(amount);
    }
}
