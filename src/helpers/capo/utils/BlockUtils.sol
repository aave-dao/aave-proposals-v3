// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.18;

import 'forge-std/Test.sol';

library BlockUtils {
  function getBlocksPerDayByNetwork(string memory network) internal pure returns (uint256) {
    if (keccak256(bytes(network)) == keccak256(bytes('mainnet'))) {
      return 7300;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('arbitrum'))) {
      return 347000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('avalanche'))) {
      return 65000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('base'))) {
      return 44000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('bnb'))) {
      return 30000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('optimism'))) {
      return 44000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('polygon'))) {
      return 38000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('scroll'))) {
      return 28800;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('gnosis'))) {
      return 17000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('linea'))) {
      return 43_200;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('sonic'))) {
      return 230_000;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('plasma'))) {
      return 86_400;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('ink'))) {
      return 86_400;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('mantle'))) {
      return 43_200;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('megaeth'))) {
      return 86_400;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('xlayer'))) {
      return 86_400;
    }

    if (keccak256(bytes(network)) == keccak256(bytes('monad'))) {
      // ~0.3s blocks since Monad's MIP-12 (Jul 2026), measured Dec 2026
      return 286_000;
    }

    return 7300;
  }
}
