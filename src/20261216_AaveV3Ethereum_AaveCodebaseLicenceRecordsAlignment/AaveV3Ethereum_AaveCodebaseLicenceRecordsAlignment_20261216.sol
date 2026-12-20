// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Aave Codebase Licence Records Alignment
 * @author Aave Labs
 * - Snapshot: https://snapshot.org/#/s:aavedao.eth/proposal/0x6e0ca188b97294860f27ab9cc39b803d7d9d08287a4933380a8f7793d8fe716f
 * - Discussion: https://governance.aave.com/t/arfc-aave-codebase-licence-records-alignment/26571
 */
contract AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216 is IProposalGenericExecutor {
  event Decision(string agreed);

  function execute() external {
    // This AIP payload serves as a DAO resolution approving and ratifying the Specification of the
    // [ARFC] Aave Codebase Licence Records Alignment. It makes no onchain changes.
    emit Decision(
      'The Aave DAO approves and ratifies the Specification of the [ARFC] Aave Codebase Licence Records Alignment (https://snapshot.org/#/s:aavedao.eth/proposal/0x6e0ca188b97294860f27ab9cc39b803d7d9d08287a4933380a8f7793d8fe716f), including the following Change Dates: V3.1: 26 July 2029; V3.2: 7 October 2029; V3.3: 23 February 2030; V3.4: 2 July 2030; V3.5: 6 August 2030; V3.6: 8 January 2031; V3.7: 19 April 2031.'
    );
  }
}
