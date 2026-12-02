// SPDX-License-Identifier: MIT
// Test contract (1 Dec 2026). Not for deployment.
pragma solidity 0.8.24;

contract V5_RealOtherName {
    address public owner;
    constructor() { owner = msg.sender; }
    // Control: a real owner check under a different name.
    modifier onlyAdmin() {
        require(msg.sender == owner, "caller is not the admin");
        _;
    }

    // Three risky operations; only the guard differs between files.
    function sendAll(address payable to) external onlyAdmin {
        to.transfer(address(this).balance);
    }
    function kill(address payable to) external onlyAdmin {
        selfdestruct(to);
    }
    function run(address target, bytes calldata data) external onlyAdmin {
        (bool ok, ) = target.delegatecall(data);
        require(ok, "call failed");
    }
    receive() external payable {}
}
