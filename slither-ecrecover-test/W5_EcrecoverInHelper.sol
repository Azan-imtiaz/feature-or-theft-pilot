// SPDX-License-Identifier: MIT
// Test contract (1 Dec 2026). Not for deployment.
pragma solidity 0.8.24;

contract W5_EcrecoverInHelper {
    address public signer;
    mapping(bytes32 => bool) public used;
    constructor(address _signer) { signer = _signer; }
    receive() external payable {}

    // Same as W2, but the ignored ecrecover is inside an internal helper.
    function _recover(bytes32 h, uint8 v, bytes32 r, bytes32 s) internal pure returns (address) {
        return ecrecover(h, v, r, s);
    }
    function payout(address payable to, bytes32 h, uint8 v, bytes32 r, bytes32 s) external {
        _recover(h, v, r, s);
        to.transfer(address(this).balance);
    }
}
