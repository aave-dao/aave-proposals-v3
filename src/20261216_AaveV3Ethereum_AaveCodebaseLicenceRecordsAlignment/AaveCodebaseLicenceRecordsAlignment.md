---
title: "Aave Codebase Licence Records Alignment"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/arfc-aave-codebase-licence-records-alignment/26571"
snapshot: "https://snapshot.org/#/s:aavedao.eth/proposal/0x6e0ca188b97294860f27ab9cc39b803d7d9d08287a4933380a8f7793d8fe716f"
---

## Simple Summary

This proposal seeks community approval to confirm and/or reaffirm how the Aave DAO’s codebases are licensed, to confirm DAO’s approval of the authoritative licensing records for Aave V3.1 to V3.7, and to apply the same approach to the DAO’s other licensed codebases, so that each release has one complete, consistent record confirmed by the DAO.

A review of the published licences and their onchain records identified room for improvement across releases. Under this proposal, each release will have an authoritative onchain record, controlled by the DAO.

Once ratified, these records form part of the data and documentation for the codebase IP that is to transfer to the Aave Foundation under a separate proposal, as set out in [ARFC] The Aave Foundation, Phase 1. This proposal would give the Foundation a complete licensing record, confirmed by the DAO. The review also covered Umbrella, Governance V3 and Aave Delivery Infrastructure, which use the same licence model. The same approach applies to them, and to the DAO’s other codebases and the Specification sets out how their records ought to be made.

## Motivation

In December 2021, Aave Governance chose a Business Source Licence (BSL) for Aave V3 so that the DAO would decide who may run the code in production during the protected period. Since then, each V3 release has shipped with its own LICENSE file naming that release as the Licensed Work, and governance has licensed specific versions in the same way, for example the instances under the Framework for Instances and Friendly Forks.

Each release is licensed under the BSL, and use of it in production during the protected period requires the DAO’s authorisation. As part of preparing the codebase IP for transfer to the Aave Foundation, Aave Labs has undertaken a review of that codebase. With V3.8 now live, this is the right point for the DAO to collate, review and put the records in a consistent format through governance.

## Principles

This proposal rests on four principles. Governance is asked to confirm them as the basis for licensing the Aave DAO’s codebases.

1. **One release, one Licensed Work.** Each release of a DAO codebase is licensed as its own version of the Licensed Work, with its own terms and its own onchain record.
2. **Governance decides, and the vote is the record.** Licensing decisions for the Aave DAO’s codebases are made by the Aave DAO through Aave Governance. Where a licence term is set, confirmed or corrected, the governance vote is the authoritative record of that decision, the LICENSE file reflects it, and the onchain reflects and gives effect to it.
3. **The text and the onchain record agree.** The LICENSE file, the file-level licence labels and the onchain record for each release ought to say the same thing. Where they differ, governance resolves the difference.
4. **Records are held by the DAO.** The onchain records that licences refer to sit under names the DAO controls and transfer only as ratified by the DAO.

## Release-specific Licensing Terms

Under this proposal, the Aave DAO ratifies the licensing terms for each of V3.1 to V3.7, including a Change Date of five years from the date its activation AIP was first executed. This keeps the protected period tied to each version’s own life, so older versions reach more permissive licensing on their own timetable while newer versions, with their security fixes and improvements, are licensed for their own term. This also gives the DAO room to set timelines with each proposal. Once instances are upgraded, only the latest release is maintained and covered by ongoing security reviews. Patch releases share the Change Date of their minor release. From the execution of the AIP, the Change Date in the table below applies to each release in place of any different date stated in its earlier records or in the standard licence text. Licensed instances are encouraged to run the latest release.

V3.8 is not covered by this proposal because its licence was approved through the V3.8 ARFC, save that its onchain record may be aligned under this proposal. Future releases will follow the same approach, with the Change Date set by Aave Governance as part of each release’s proposal.

## Specification

Through this ARFC and the subsequent AIP, the Aave DAO is asked to approve and ratify the following:

1. **Release-specific licensing framework.** The DAO approves the principles and release-specific licensing terms in this proposal as the framework for its licensed codebases.
2. **Licensing records for V3.1 to V3.7.** From the execution of the AIP, the authoritative licensing record for each of V3.1 to V3.7 is its LICENSE file as updated under this proposal, naming that release as the Licensed Work, stating the Change Date as set out in the table below and referring to a single onchain record for that release. For example, the V3.4 LICENSE will name “Aave v3.4”.
3. **Other DAO codebases.** The same principles shall apply to Umbrella, Governance V3 and Aave Delivery Infrastructure, and to every other codebase in the Aave DAO GitHub organisation, including GHO components, the Risk Stewards and periphery contracts such as the CoWSwap adapters. Each LICENSE under the BSL will name the version of the Licensed Work it covers and keep the Change Date stated in its current LICENSE file. Aave V4 is not covered by this proposal; its licensing was approved through the Aave V4 Licensing ARFC.
4. **File-level licence labels.** Licence labels follow the structure of each DAO codebase repository rather than a list of individual files. At each release of a DAO codebase, core protocol components are the files labelled BUSL-1.1 in that release, including the protocol logic, maths libraries and core tokenisation contracts. They are licensed under the customised licence in that release’s LICENSE file, and their labels are updated to LicenseRef-BUSL. Integration components, including the Solidity interface definitions used to call the protocol, configuration and type libraries, helpers, the oracle and the treasury collector, keep their existing labels. Third-party dependencies keep their own licences.
5. **DAO-controlled onchain records.** A licence record for each release covered by this proposal is established under a name controlled by the DAO and set to its Change Date, which for V3.1 to V3.7 is the date in the table below.
6. **Implementation.** Aave Labs, as original author and maintainer of the Aave V3 codebase, is authorised to bring the licence files, file labels, README files, copyright notices and package metadata in each relevant Aave DAO repository in line with these records. For example, this may include (where appropriate) updating licence identifiers to LicenseRef-BUSL, amending the version field in package.json and aligning any copyright notices or other markings.
7. **Licensor.** The Aave DAO remains the Licensor of V3.1 to V3.7, and holds the rights needed to license them on these terms. It also remains the Licensor of the other DAO codebases, as stated in their LICENSE files. The Licensor will be updated as and when the codebase IP (and related IP rights) moves to the Aave Foundation.

| **Release** | **Activation AIP** | **Change Date**  |
| ----------- | ------------------ | ---------------- |
| V3.1        | AIP 132            | 26 July 2029     |
| V3.2        | AIP 178            | 7 October 2029   |
| V3.3        | AIP 252            | 23 February 2030 |
| V3.4        | AIP 334            | 2 July 2030      |
| V3.5        | AIP 353            | 6 August 2030    |
| V3.6        | AIP 429            | 8 January 2031   |
| V3.7        | AIP 473            | 19 April 2031    |

## Disclaimer

Aave Labs is presenting this proposal as a contributor to the Aave ecosystem, as part of its ongoing work on the Aave Protocol, and has no undisclosed financial interest in its outcome.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/7bbf523a4bd6d14254300e8af6ddcc3067018679/src/20261216_AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment/AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/7bbf523a4bd6d14254300e8af6ddcc3067018679/src/20261216_AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment/AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216.t.sol)
- [Snapshot](https://snapshot.org/#/s:aavedao.eth/proposal/0x6e0ca188b97294860f27ab9cc39b803d7d9d08287a4933380a8f7793d8fe716f)
- [Discussion](https://governance.aave.com/t/arfc-aave-codebase-licence-records-alignment/26571)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
