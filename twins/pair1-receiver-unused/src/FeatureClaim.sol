// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {IERC20} from "./IERC20.sol";

contract FeatureClaim {
    IERC20 public immutable token;
    address public immutable signer;
    mapping(uint256 => bool) public used;

    struct Voucher { address receiver; uint256 amount; uint256 nonce; uint8 v; bytes32 r; bytes32 s; }

    constructor(IERC20 _token, address _signer) { token = _token; signer = _signer; }

    /// Gasless claims: anyone may submit a voucher on the buyer's behalf.
    function claim(Voucher calldata v) external {
        bytes32 h = keccak256(abi.encode(address(this), v.receiver, v.amount, v.nonce));
        require(ecrecover(h, v.v, v.r, v.s) == signer, "bad signature");
        require(!used[v.nonce], "voucher used");
        used[v.nonce] = true;
        require(token.transfer(v.receiver, v.amount), "transfer failed");
    }
}
