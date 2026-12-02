// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {IERC20} from "./IERC20.sol";

contract FeatureClaim2 {
    IERC20 public immutable token;
    address public immutable signer;
    mapping(uint256 => bool) public used;

    struct Voucher { address receiver; uint256 amount; uint256 nonce; uint8 v; bytes32 r; bytes32 s; }

    constructor(IERC20 _token, address _signer) {
        require(_signer != address(0), "zero signer");
        token = _token;
        signer = _signer;
    }

    function claim(Voucher calldata v) external {
        bytes32 h = keccak256(abi.encode(block.chainid, address(this), v.receiver, v.amount, v.nonce));
        require(uint256(v.s) <= 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0, "bad s");
        address who = ecrecover(h, v.v, v.r, v.s);
        require(who != address(0) && who == signer, "bad signature");
        require(!used[v.nonce], "voucher used");
        used[v.nonce] = true;
        require(token.transfer(v.receiver, v.amount), "transfer failed");
    }
}
