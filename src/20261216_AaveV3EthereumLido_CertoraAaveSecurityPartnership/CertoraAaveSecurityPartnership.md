---
title: "Certora <> Aave Security Partnership 2026-2027"
author: "Certora (implemented by Aave Labs)"
discussions: "https://governance.aave.com/t/arfc-certora-aave-security-partnership-2026-2027/26691"
snapshot: "https://snapshot.org/#/s:aavedao.eth/proposal/0x52744b5b9d1f4a9cc9a95830244251e7f0f373928d38844d9ed03035eb5bcd02"
---

## Simple Summary

This proposal would renew Certora as the Aave DAO's security partner for 12 months, from 9 November 2026 to 8 November 2027, for 2,100,000 GHO paid in aEthLidoGHO from the Aave Collector. The payload would grant Certora an allowance for the time served since 9 November 2026 and stream the remainder until 8 November 2027.

## Motivation

Certora has worked with the Aave DAO without interruption since March 2022. The previous engagement ended on 8 November 2026. Since then, Certora has kept up its services, including audits, AIP reviews and guardian signing, without compensation. The new term starts on 9 November 2026, so there is no gap in coverage.

The engagement provides a dedicated team of 4.25 FTE plus account and project management:

| Service                                      | Allocation                                                                               |
| -------------------------------------------- | ---------------------------------------------------------------------------------------- |
| Audits and security reviews                  | 2 FTE                                                                                    |
| Formal verification                          | 1 FTE                                                                                    |
| Governance proposal review                   | 0.5 FTE                                                                                  |
| Architecture and design review               | 0.25 FTE                                                                                 |
| Front-end, integration and offchain security | 0.5 FTE                                                                                  |
| Incident response                            | 24/7/365                                                                                 |
| Emergency guardian                           | Signer on the governance and protocol emergency guardians                                |
| Account management and reporting             | Technical Account Manager and Project Manager, monthly reports, quarterly public summary |

The full scope is in the ARFC and the Snapshot linked below.

## Specification

| Parameter  | Value                                                                                                                                                    |
| ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Recipient  | Certora, [`0x0F11640BF66e2D9352d9c41434A5C6E597c5e4c8`](https://etherscan.io/address/0x0F11640BF66e2D9352d9c41434A5C6E597c5e4c8)                         |
| Asset      | aEthLidoGHO ([`0x18eFE565A5373f430e2F809b97De30335B3ad96A`](https://etherscan.io/address/0x18eFE565A5373f430e2F809b97De30335B3ad96A))                    |
| Source     | `AaveV3EthereumLido.COLLECTOR` ([`0x464C71f6c2F760DdA6093dCB91C24c39e5d6e18c`](https://etherscan.io/address/0x464C71f6c2F760DdA6093dCB91C24c39e5d6e18c)) |
| Total      | 2,100,000 aEthLidoGHO                                                                                                                                    |
| Term start | 9 November 2026 00:00 UTC (`1794182400`)                                                                                                                 |
| Term end   | 9 November 2027 00:00 UTC (`1825718400`), the end of 8 November 2027                                                                                     |

The payload performs the following actions on Ethereum:

1. It increases Certora's aEthLidoGHO allowance on the Collector by the amount accrued since the term start, pro-rata to elapsed time: `accrued = 2,100,000 * (executionTime - termStart) / (termEnd - termStart)`. Any existing allowance is kept on top.
2. It creates an aEthLidoGHO stream of `2,100,000 - accrued` to Certora, starting at execution and ending at the term end, via `CollectorUtils.stream()`. `CollectorUtils` rounds the amount down to a multiple of the stream duration, so the stream is short by less than one aEthLidoGHO wei per second of duration.

### Deviation from the Snapshot

The Snapshot specified a single stream of 2,100,000 aEthLidoGHO vesting from AIP execution to 8 November 2027. Certora has worked unpaid since 9 November 2026. At their request, the payload pays for the time between the term start and execution as an allowance at execution, and streams the remainder until the term end. The total amount, recipient, asset and term end match the Snapshot. The only difference is that payment for time already served is not deferred.

If the DAO terminates the engagement, it cancels the stream and keeps any unvested amount, as the ARFC specifies.

## References

- Implementation: [AaveV3EthereumLido](https://github.com/aave-dao/aave-proposals-v3/blob/1c688f94f36d4436cbe0441fc8dcc7bd29f780b3/src/20261216_AaveV3EthereumLido_CertoraAaveSecurityPartnership/AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216.sol)
- Tests: [AaveV3EthereumLido](https://github.com/aave-dao/aave-proposals-v3/blob/1c688f94f36d4436cbe0441fc8dcc7bd29f780b3/src/20261216_AaveV3EthereumLido_CertoraAaveSecurityPartnership/AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216.t.sol)
- [Snapshot](https://snapshot.org/#/s:aavedao.eth/proposal/0x52744b5b9d1f4a9cc9a95830244251e7f0f373928d38844d9ed03035eb5bcd02)
- [Discussion](https://governance.aave.com/t/arfc-certora-aave-security-partnership-2026-2027/26691)

## Disclaimer

Certora is the beneficiary of the allowance and stream created by this AIP. Aave Labs implemented the payload and receives no compensation from it.

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
