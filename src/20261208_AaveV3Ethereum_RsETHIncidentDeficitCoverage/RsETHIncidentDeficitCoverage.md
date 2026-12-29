---
title: "Closing the WETH Deficit on Aave V3 Ethereum Core"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/direct-to-aip-closing-the-weth-deficit-on-aave-v3-ethereum-core/26798"
---

## Incident Recap

In April 2026, the rsETH exploit left the attacker's positions on Aave V3 backed by unbacked rsETH. Emergency actions froze rsETH and wrsETH on every market and set their LTV to 0. A follow-up AIP liquidated the attacker positions, which created bad debt that the Pool recorded as reserve deficit:

| Network       | Asset  | Deficit        |
| ------------- | ------ | -------------- |
| Ethereum Core | WETH   | 52,964.44 WETH |
| Arbitrum      | WETH   | 29,835.19 WETH |
| Arbitrum      | wstETH | 821.26 wstETH  |

On Ethereum, the same AIP raised the Umbrella WETH deficit offset from 77 WETH to 53,041.44 WETH, so that the deficit would not slash stkwaEthWETH stakers. The offset was raised by 52,964.439525910725842244 WETH, which is 0.000000224429845465 WETH more than the 52,964.439525686295996779 WETH of deficit the liquidations created, because part of the attacker debt was repaid during the liquidations. The AIP also granted Umbrella `DEFAULT_ADMIN_ROLE` to the Recovery Guardian Safe (`0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9`) to cover the deficit. None of the deficit has been covered so far.

These payloads cover the Ethereum Core WETH deficit created by the attacker liquidations. Arbitrum is handled separately.

Since the liquidation AIP, other liquidations created 0.0144 WETH of deficit on Ethereum Core. It is not part of the rsETH bad debt, so it is not covered here: it stays under the pre-incident 77 WETH deficit offset, as small deficits were before the incident.

## Coverage Plan

The Recovery Guardian Safe first receives at least 52,964.439525686295996779 aWETH, the deficit created by the liquidation AIP, plus 1 gwei, and holds it until execution. It then executes two payloads, each through a single `DELEGATECALL` Safe transaction:

1. `AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208` covers 0.1 WETH of the deficit through Umbrella, to test the coverage flow with a small amount. The Recovery Guardian keeps its Umbrella admin role. It can only be executed once.
2. `AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208` covers the remaining 52,964.34 WETH of the rsETH incident deficit, sets the Umbrella WETH deficit offset back to its pre-incident value of 77 WETH, and gives up the Recovery Guardian's Umbrella roles. It reverts if the trial was not executed first.

No AIP is needed. The 1 gwei buffer covers aToken rounding: each aWETH transfer can cost the Safe 1 wei more than the amount covered.

## Specification

Both payloads share the same coverage logic, in `RsETHIncidentDeficitCoverageBase`, and cover a fixed amount. They revert unless they run at the Recovery Guardian address, and only use aWETH already held by the Safe: they never wrap ETH or supply to the Pool. The aWETH allowance to Umbrella is reset to 0 after the coverage. The payloads have no storage and only read constants, so the Safe's own storage (owners, threshold, modules, guard, fallback handler) is not touched.

**Trial payload** `execute()`:

1. Reads the WETH deficit `D`.
2. Grants itself `COVERAGE_MANAGER_ROLE` on Umbrella.
3. Approves 0.1 aWETH to Umbrella and calls `Umbrella.coverDeficitOffset(WETH, 0.1 WETH)`, which pulls the aWETH and calls `Pool.eliminateReserveDeficit`. Resets the aWETH allowance to Umbrella to 0. Reverts unless the deficit is now `D - 0.1 WETH`. The deficit offset also decreases by 0.1 WETH.
4. Renounces `COVERAGE_MANAGER_ROLE` on Umbrella.
5. Reverts unless the deficit offset is now 53,041.339525910725842244 WETH, so the trial cannot be executed twice.

**Full coverage payload** `execute()`:

1. Reads the WETH deficit `D`.
2. Grants itself `COVERAGE_MANAGER_ROLE` on Umbrella.
3. Approves `A` = 52,964.339525686295996779 aWETH, the deficit created by the liquidation AIP minus the trial amount, to Umbrella and calls `Umbrella.coverDeficitOffset(WETH, A)`, which lowers the deficit offset by `A`. Resets the aWETH allowance to Umbrella to 0. Reverts unless the deficit is now `D - A`.
4. Renounces `COVERAGE_MANAGER_ROLE` on Umbrella.
5. Reverts unless the deficit offset is now 77.000000224429845465 WETH.
6. Calls `Umbrella.setDeficitOffset(WETH, 77 WETH)`, which removes the 0.000000224429845465 WETH left above the pre-incident value. Umbrella reverts if the WETH deficit left is above 77 WETH plus the pending deficit.
7. Renounces `DEFAULT_ADMIN_ROLE` on Umbrella.

Any aWETH left above the incident deficit stays with the Safe. After execution, the Governance Executor Lvl1 remains the only Umbrella admin. The rsETH freeze, the Arbitrum deficits and the Arbitrum Recovery Guardian permissions are out of scope.

## References

- Implementation: [AaveV3Ethereum Trial](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208.sol), [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-closing-the-weth-deficit-on-aave-v3-ethereum-core/26798)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
