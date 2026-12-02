// SPDX-License-Identifier: MIT
// Test contract (1 Dec 2026). Not for deployment.
pragma solidity 0.8.24;

contract V3_RealOnlyOwner {
    address public owner;
    constructor() { owner = msg.sender; }
    // Control: a real owner check.
    modifier onlyOwner() {
        require(msg.sender == owner, "Ownable: caller is not the owner");
        _;
    }

    // Three risky operations; only the guard differs between files.
    function sendAll(address payable to) external onlyOwner {
        to.transfer(address(this).balance);
    }
    function kill(address payable to) external onlyOwner {
        selfdestruct(to);
    }
    function run(address target, bytes calldata data) external onlyOwner {
        (bool ok, ) = target.delegatecall(data);
        require(ok, "call failed");
    }
    receive() external payable {}
}
