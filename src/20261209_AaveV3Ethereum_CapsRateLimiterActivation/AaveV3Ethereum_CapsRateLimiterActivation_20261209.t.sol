// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {GovV3Helpers, IPayloadsControllerCore} from 'aave-helpers/src/GovV3Helpers.sol';
import {ReserveConfiguration} from 'aave-v3-origin/contracts/protocol/libraries/configuration/ReserveConfiguration.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';
import {IERC20Metadata} from 'openzeppelin-contracts/contracts/token/ERC20/extensions/IERC20Metadata.sol';
import {AaveV3Ethereum_CapsRateLimiterActivation_20261209, EthereumLlamaGuardCaps} from './AaveV3Ethereum_CapsRateLimiterActivation_20261209.sol';
import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {IAgentHub, IAgentConfigurator} from '../interfaces/chaos-agents/IAgentHub.sol';
import {IBaseAaveAgent} from '../interfaces/IBaseAaveAgent.sol';
import {ICapsRangeValidationModule as IRvm} from '../interfaces/ICapsRangeValidationModule.sol';
import {IRiskOracle} from '../interfaces/IRiskOracle.sol';
import {IOwnable2Step} from '../interfaces/IOwnable2Step.sol';
import {ICapsBorrowForwarder} from '../interfaces/ICapsBorrowForwarder.sol';
import {ICapsReducerOracle} from '../interfaces/ICapsReducerOracle.sol';
import {ICreditDelegationToken} from 'aave-v3-origin/contracts/interfaces/ICreditDelegationToken.sol';

/// @dev The Router entry points the cut keeper route uses.
interface ILlamaguardRouter {
  function addRoute(
    bytes32 workflowId,
    address forwarder,
    address author,
    bytes10 workflowName,
    address riskOracle,
    bytes4 publishSelector,
    address agentHub,
    uint256[] calldata agentIds,
    uint64 maxReportAgeSeconds
  ) external;

  function onReport(bytes calldata metadata, bytes calldata report) external;
}

/// @dev RiskOracle getters the operator setup checks, not in IRiskOracle.
interface IRiskOracleSetup {
  function isAuthorized(address sender) external view returns (bool);

  function getAllUpdateTypes() external view returns (string[] memory);
}

/**
 * @dev Test for AaveV3Ethereum_CapsRateLimiterActivation_20261209
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261209_AaveV3Ethereum_CapsRateLimiterActivation/AaveV3Ethereum_CapsRateLimiterActivation_20261209.t.sol -vv
 */
contract AaveV3Ethereum_CapsRateLimiterActivation_20261209_Test is ProtocolV3TestBase {
  using ReserveConfiguration for DataTypes.ReserveConfigurationMap;

  AaveV3Ethereum_CapsRateLimiterActivation_20261209 internal proposal;

  IAgentHub internal constant HUB = IAgentHub(MiscEthereum.AGENT_HUB);
  address internal constant RVM = EthereumLlamaGuardCaps.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE;
  address internal constant RISK_ORACLE = EthereumLlamaGuardCaps.LLAMARISK_CAPS_RISK_ORACLE;
  ICapsBorrowForwarder internal constant FORWARDER =
    ICapsBorrowForwarder(EthereumLlamaGuardCaps.LLAMARISK_CAPS_BORROW_FORWARDER);
  /// @dev The forwarder's launch limits, as described in the AIP. Same as Arbitrum.
  uint256 internal constant FORWARDER_MAX_RAISE_BUFFERS = 12;
  uint256 internal constant FORWARDER_MIN_RAISE_DELAY = 36 hours;

  /// @dev Test borrower: WBTC collateral and a WETH borrow well inside one buffer.
  uint256 internal constant COLLATERAL_AMOUNT = 200e8;
  uint256 internal constant BORROW_AMOUNT = 1_000 ether;
  uint256 internal constant VARIABLE_RATE_MODE = 2;
  /// @dev The LlamaGuard Router, already in the address book.
  address internal constant ROUTER = MiscEthereum.LLAMARISK_RISK_ORACLE_ROUTER;

  /// @dev Chainlink CRE forwarder on Ethereum, the only caller of `Router.onReport`.
  address internal constant CRE_FORWARDER = 0x0b93082D9b3C7C97fAcd250082899BAcf3af3885;
  /// @dev The cut keeper's write gas limit. The Router runs `check` over every listed reserve, then `execute`.
  uint256 internal constant KEEPER_WRITE_GAS_LIMIT = 8_000_000;
  /// @dev `publishBulkRiskParameterUpdates`, the selector of the keeper route.
  bytes4 internal constant PUBLISH_BULK_SELECTOR = 0x031ed79c;

  struct Entry {
    address asset;
    uint64 maxCap; // 0: the borrow cap at execution
    uint64 maxHeadroom;
  }

  uint256 internal raiseAgentId;
  uint256 internal cutAgentId;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26643900);
    proposal = new AaveV3Ethereum_CapsRateLimiterActivation_20261209();

    uint256 startCount = HUB.getAgentCount();
    raiseAgentId = startCount;
    cutAgentId = startCount + 1;
  }

  /// forge-config: default.isolate = true
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_CapsRateLimiterActivation_20261209',
      AaveV3Ethereum.POOL,
      address(proposal)
    );
  }

  /// @dev The payload registers agents and lists reserves in the module; no reserve configuration moves.
  function test_reserveConfigChanges() public {
    ReserveConfig[] memory allConfigsBefore = createConfigurationSnapshot(
      'preAaveV3Ethereum_CapsRateLimiterActivation_20261209',
      AaveV3Ethereum.POOL
    );

    executePayload(vm, address(proposal));

    ReserveConfig[] memory allConfigsAfter = createConfigurationSnapshot(
      'postAaveV3Ethereum_CapsRateLimiterActivation_20261209',
      AaveV3Ethereum.POOL
    );

    diffReports(
      'preAaveV3Ethereum_CapsRateLimiterActivation_20261209',
      'postAaveV3Ethereum_CapsRateLimiterActivation_20261209'
    );

    _noReservesConfigsChangesApartNewListings(allConfigsBefore, allConfigsAfter);
  }

  /// @dev The agent ids the workflow configs name.
  function test_agentIdsAreTheExpectedOnes() public view {
    assertEq(raiseAgentId, proposal.RAISE_AGENT_ID(), 'raise agent id');
    assertEq(cutAgentId, proposal.CUT_AGENT_ID(), 'cut agent id');
  }

  /// @dev Bytecode and immutable wiring of the predeployed contracts, and their owners.
  function test_contractsPredeployedAndWired() public view {
    address[2] memory agents = [
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_RAISE_AGENT,
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_CUT_AGENT
    ];
    for (uint256 i; i < agents.length; ++i) {
      IBaseAaveAgent agent = IBaseAaveAgent(agents[i]);
      assertGt(agents[i].code.length, 0, 'agent has no code');
      assertEq(agent.AGENT_HUB(), MiscEthereum.AGENT_HUB);
      assertEq(agent.RANGE_VALIDATION_MODULE(), RVM);
      assertEq(agent.POOL(), address(AaveV3Ethereum.POOL));
      assertEq(agent.getUpdateType(), proposal.UPDATE_TYPE());
    }

    assertGt(EthereumLlamaGuardCaps.LLAMARISK_CAPS_REDUCER_ORACLE.code.length, 0, 'no reducer');
    assertEq(
      ICapsReducerOracle(EthereumLlamaGuardCaps.LLAMARISK_CAPS_REDUCER_ORACLE).RVM(),
      RVM,
      'reducer RVM'
    );
    assertEq(IRvm(RVM).AGENT_HUB(), MiscEthereum.AGENT_HUB);
    assertEq(IRvm(RVM).POOL(), address(AaveV3Ethereum.POOL));
    assertEq(IRvm(RVM).riskCouncil(), AaveV3Ethereum.RISK_COUNCIL);
    assertEq(IOwnable(RVM).owner(), GovernanceV3Ethereum.EXECUTOR_LVL_1);
    assertEq(IOwnable(address(HUB)).owner(), GovernanceV3Ethereum.EXECUTOR_LVL_1, 'AgentHub owner');

    address admin = MiscEthereum.LLAMARISK_RISK_ORACLE_ADMIN_SAFE;
    assertEq(IOwnable2Step(ROUTER).owner(), admin, 'Router owner');
    assertEq(IOwnable2Step(ROUTER).pendingOwner(), address(0), 'Router pending owner');
    assertEq(
      IOwnable(EthereumLlamaGuardCaps.LLAMARISK_CAPS_PARAMETER_REGISTRY).owner(),
      GovernanceV3Ethereum.EXECUTOR_LVL_1
    );
  }

  /// @dev The operator setup that has to happen before the AIP: the admin Safe owns the RiskOracle, which knows
  ///      the update type and accepts the Router (done at block 26,606,442).
  function test_riskOracleHandedOver() public view {
    assertEq(
      IOwnable(RISK_ORACLE).owner(),
      MiscEthereum.LLAMARISK_RISK_ORACLE_ADMIN_SAFE,
      'RiskOracle owner'
    );
    assertTrue(IRiskOracleSetup(RISK_ORACLE).isAuthorized(ROUTER), 'Router not authorized');
    string[] memory types = IRiskOracleSetup(RISK_ORACLE).getAllUpdateTypes();
    assertEq(types.length, 1, 'update types');
    assertEq(types[0], proposal.UPDATE_TYPE(), 'update type');
  }

  function test_borrowForwarderPredeployedAndWired() public view {
    assertGt(address(FORWARDER).code.length, 0, 'no forwarder');
    assertEq(IOwnable(address(FORWARDER)).owner(), GovernanceV3Ethereum.EXECUTOR_LVL_1);
    assertEq(FORWARDER.POOL(), address(AaveV3Ethereum.POOL), 'forwarder POOL');
    assertEq(FORWARDER.RVM(), RVM, 'forwarder RVM');
    assertEq(FORWARDER.CONFIG_ENGINE(), AaveV3Ethereum.CONFIG_ENGINE, 'forwarder CONFIG_ENGINE');
    assertTrue(
      FORWARDER.isCaller(AaveV3Ethereum.RISK_COUNCIL),
      'Risk Council is not a forwarder caller'
    );
    assertEq(FORWARDER.maxRaiseBuffers(), FORWARDER_MAX_RAISE_BUFFERS, 'forwarder maxRaiseBuffers');
    assertEq(FORWARDER.minRaiseDelay(), FORWARDER_MIN_RAISE_DELAY, 'forwarder minRaiseDelay');
  }

  function test_agentsRegisteredAndRiskAdminGranted() public {
    uint256 countBefore = HUB.getAgentCount();

    executePayload(vm, address(proposal));

    assertEq(HUB.getAgentCount(), countBefore + 2, 'expected exactly two new agents');
    // The forwarder raises caps through the config engine too.
    assertTrue(
      AaveV3Ethereum.ACL_MANAGER.isRiskAdmin(address(FORWARDER)),
      'forwarder is not a risk admin'
    );
    _assertAgent(
      raiseAgentId,
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_RAISE_AGENT,
      RISK_ORACLE,
      proposal.RAISE_DELAY()
    );
    _assertAgent(
      cutAgentId,
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_CUT_AGENT,
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_REDUCER_ORACLE,
      0
    );
  }

  /// @dev The module's agents, borrow bounds and every listed entry after execution.
  function test_rangeValidationModuleConfigured() public {
    Entry[] memory entries = _entries();
    // The hard maximum of a listed reserve is its borrow cap at execution.
    for (uint256 i; i < entries.length; ++i) {
      if (entries[i].maxCap == 0) entries[i].maxCap = uint64(_borrowCap(entries[i].asset));
    }

    executePayload(vm, address(proposal));

    IRvm rvm = IRvm(RVM);
    AaveV3Ethereum_CapsRateLimiterActivation_20261209 p = proposal;

    IRvm.AgentConfig memory agent = rvm.getAgent(raiseAgentId);
    assertEq(uint8(agent.direction), uint8(IRvm.Direction.RAISE), 'raise agent direction');
    assertEq(uint8(agent.kind), uint8(IRvm.CapKind.BORROW), 'raise agent kind');
    agent = rvm.getAgent(cutAgentId);
    assertEq(uint8(agent.direction), uint8(IRvm.Direction.CUT), 'cut agent direction');
    assertEq(uint8(agent.kind), uint8(IRvm.CapKind.BORROW), 'cut agent kind');

    IRvm.Bounds memory bounds = rvm.getBounds(IRvm.CapKind.BORROW);
    assertEq(bounds.alphaBpsLimit, p.ALPHA_BPS_LIMIT(), 'alphaBpsLimit');
    assertEq(bounds.cutBandBpsLimit, p.CUT_BAND_BPS_LIMIT(), 'cutBandBpsLimit');
    assertEq(bounds.maxIncreaseBps, p.MAX_INCREASE_BPS(), 'maxIncreaseBps');
    assertEq(bounds.cooldown, p.COOLDOWN(), 'cooldown');

    for (uint256 i; i < entries.length; ++i) {
      IRvm.KeyState memory key = rvm.getKeyState(entries[i].asset, IRvm.CapKind.BORROW);
      // Labelled by address: MKR returns its symbol as bytes32.
      string memory symbol = vm.toString(entries[i].asset);
      assertGt(entries[i].maxCap, 0, symbol);
      assertEq(key.maxCap, entries[i].maxCap, string.concat(symbol, ' maxCap'));
      assertEq(key.maxHeadroom, entries[i].maxHeadroom, string.concat(symbol, ' maxHeadroom'));
      assertEq(key.alphaBps, p.ALPHA_BPS(), string.concat(symbol, ' buffer share'));
      assertEq(key.cutBandBps, p.CUT_BAND_BPS(), string.concat(symbol, ' cut band'));
      assertEq(key.holdUntil, 0, string.concat(symbol, ' hold'));
      assertEq(key.lastIncreaseAt, 0, string.concat(symbol, ' lastIncreaseAt'));
      if (entries[i].asset == p.USAT()) {
        assertEq(
          key.onboardingUntil,
          block.timestamp + p.USAT_ONBOARDING_PERIOD(),
          'USAT onboarding'
        );
        assertEq(key.listingCap, entries[i].maxCap, 'USAT listing cap');
      } else {
        assertEq(key.onboardingUntil, 0, string.concat(symbol, ' onboarding'));
      }
    }

    // Every reserve but GHO is listed.
    assertEq(AaveV3Ethereum.POOL.getReservesList().length, entries.length + 1, 'reserve count');
    assertEq(
      rvm.getKeyState(AaveV3EthereumAssets.GHO_UNDERLYING, IRvm.CapKind.BORROW).maxCap,
      0,
      'GHO is listed'
    );
  }

  /// @dev If another registration takes id 7 first, the payload must fail rather than wire the
  ///      module to the wrong agents.
  function test_revertIfAgentIdTaken() public {
    address[] memory none = new address[](0);
    string memory updateType = proposal.UPDATE_TYPE();
    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    HUB.registerAgent(
      IAgentConfigurator.AgentRegistrationInput({
        admin: MiscEthereum.PROTOCOL_GUARDIAN,
        riskOracle: RISK_ORACLE,
        isAgentEnabled: false,
        isAgentPermissioned: false,
        isMarketsFromAgentEnabled: false,
        agentAddress: EthereumLlamaGuardCaps.LLAMARISK_CAPS_RAISE_AGENT,
        expirationPeriod: 1,
        minimumDelay: 0,
        updateType: updateType,
        agentContext: bytes(''),
        allowedMarkets: none,
        restrictedMarkets: none,
        permissionedSenders: none
      })
    );

    address controller = address(GovV3Helpers.getPayloadsController(block.chainid));
    uint40 payloadId = GovV3Helpers.readyPayload(vm, address(proposal), controller);
    // The executor wraps the payload's UnexpectedAgentId in FAILED_ACTION_EXECUTION ('29').
    vm.expectRevert(bytes('29'));
    IPayloadsControllerCore(controller).executePayload(payloadId);
  }

  /// @dev Current caps sit above debt plus one buffer, so cuts are due right after execution. The
  ///      Router can apply them; any other caller is skipped.
  function test_e2eCutThroughRouter() public {
    executePayload(vm, address(proposal));

    uint256[] memory ids = new uint256[](1);
    ids[0] = cutAgentId;
    (bool shouldExecute, IAgentHub.ActionData[] memory actions) = HUB.check(ids);
    assertTrue(shouldExecute, 'no cut due after execution');
    assertEq(actions.length, 1);
    assertGt(actions[0].markets.length, 0);

    vm.expectRevert(IAgentHub.NoActionCanBePerformed.selector);
    HUB.execute(actions);

    address[] memory markets = actions[0].markets;
    uint256[] memory capsBefore = new uint256[](markets.length);
    for (uint256 i; i < markets.length; ++i) capsBefore[i] = _borrowCap(markets[i]);

    vm.prank(ROUTER);
    HUB.execute(actions);

    for (uint256 i; i < markets.length; ++i) {
      uint256 cap = _borrowCap(markets[i]);
      assertLt(cap, capsBefore[i], 'cap not cut');
      assertGe(cap, _debtTokens(markets[i]), 'cap cut below debt');
    }
  }

  /// @dev The first keeper run, through the real `Router.onReport` with the keeper's gas limit: an empty bulk report,
  ///      then `check` and `execute` on the cut agent in the same call. The Router catches an out-of-gas `check`, so
  ///      a limit that is too low still lands the report but cuts nothing. Every due cap must be cut.
  /// forge-config: default.isolate = true
  function test_firstCutThroughOnReport() public {
    executePayload(vm, address(proposal));

    bytes32 workflowId = keccak256('caps-cut-keeper');
    bytes10 workflowName = bytes10('capskeeper');
    address workflowOwner = makeAddr('workflowOwner');
    uint256[] memory ids = new uint256[](1);
    ids[0] = cutAgentId;
    vm.prank(IOwnable(ROUTER).owner());
    ILlamaguardRouter(ROUTER).addRoute(
      workflowId,
      CRE_FORWARDER,
      workflowOwner,
      workflowName,
      RISK_ORACLE,
      PUBLISH_BULK_SELECTOR,
      address(HUB),
      ids,
      360
    );

    (, IAgentHub.ActionData[] memory actions) = HUB.check(ids);
    address[] memory markets = actions[0].markets;
    uint256[] memory capsBefore = new uint256[](markets.length);
    for (uint256 i; i < markets.length; ++i) capsBefore[i] = _borrowCap(markets[i]);

    bytes memory empty = abi.encode(
      new string[](0),
      new bytes[](0),
      new string[](0),
      new address[](0),
      new bytes[](0)
    );
    vm.prank(CRE_FORWARDER);
    ILlamaguardRouter(ROUTER).onReport{gas: KEEPER_WRITE_GAS_LIMIT}(
      abi.encodePacked(workflowId, workflowName, workflowOwner),
      abi.encode(uint64(block.timestamp), empty)
    );

    for (uint256 i; i < markets.length; ++i) {
      uint256 cap = _borrowCap(markets[i]);
      assertLt(cap, capsBefore[i], 'cap not cut');
      assertGe(cap, _debtTokens(markets[i]), 'cap cut below debt');
    }
    assertTrue(_isDue(markets, AaveV3EthereumAssets.mUSD_UNDERLYING), 'mUSD not due');
    assertFalse(_isDue(markets, proposal.USAT()), 'USAT cut while onboarding');
    (bool stillDue, ) = HUB.check(ids);
    assertFalse(stillDue, 'cut still due after the run');
  }

  /// @dev USAT has no debt yet, so without onboarding the first cut would take its listing cap down to one buffer.
  ///      Onboarding holds the cap for 21 days, then a cut is due.
  function test_usatOnboarding() public {
    address usat = proposal.USAT();
    uint256 listingCap = _borrowCap(usat);
    assertGt(listingCap, 0, 'USAT not listed at the fork block');

    executePayload(vm, address(proposal));

    uint256[] memory ids = new uint256[](1);
    ids[0] = cutAgentId;
    (, IAgentHub.ActionData[] memory actions) = HUB.check(ids);
    assertFalse(_isDue(actions[0].markets, usat), 'USAT cut while onboarding');

    vm.warp(block.timestamp + proposal.USAT_ONBOARDING_PERIOD() - 1);
    (, actions) = HUB.check(ids);
    assertFalse(_isDue(actions[0].markets, usat), 'USAT cut before onboarding ends');

    vm.warp(block.timestamp + 1);
    (, actions) = HUB.check(ids);
    assertTrue(_isDue(actions[0].markets, usat), 'USAT not due after onboarding');
    assertEq(_borrowCap(usat), listingCap, 'USAT cap moved');
  }

  /// @dev After a cut and a borrow, a raise one token above debt plus one buffer is refused and a raise to exactly
  ///      debt plus one buffer goes through. Both stay under maxCap, so only the buffer rule decides.
  function test_raiseAboveTheRuleIsRefused() public {
    executePayload(vm, address(proposal));
    _executeDueCuts();
    _setUpRiskOracle();

    address weth = AaveV3EthereumAssets.WETH_UNDERLYING;
    address borrower = _fundBorrower();
    vm.prank(borrower);
    AaveV3Ethereum.POOL.borrow(weth, BORROW_AMOUNT, VARIABLE_RATE_MODE, 0, borrower);

    IRvm.ReserveState memory state = IRvm(RVM).getReserveState(weth, IRvm.CapKind.BORROW);
    assertGt(state.raiseCap, state.cap, 'no raise due after the borrow');
    assertLt(state.raiseCap, state.maxCap, 'raise limited by maxCap, not by the buffer rule');

    uint256[] memory ids = new uint256[](1);
    ids[0] = raiseAgentId;

    _publishRaise(weth, state.raiseCap + 1);
    (bool shouldExecute, ) = HUB.check(ids);
    assertFalse(shouldExecute, 'raise above debt plus one buffer accepted');

    _publishRaise(weth, state.raiseCap);
    IAgentHub.ActionData[] memory actions;
    (shouldExecute, actions) = HUB.check(ids);
    assertTrue(shouldExecute, 'raise to debt plus one buffer refused');
    vm.prank(ROUTER);
    HUB.execute(actions);
    assertEq(_borrowCap(weth), state.raiseCap, 'cap not raised to debt plus one buffer');
  }

  /// @dev The Risk Council raises the WETH cap and borrows for a delegating borrower in one call. The new cap
  ///      stays within the hard maximum and the forwarder keeps nothing.
  function test_forwarderRaiseCapAndBorrow() public {
    executePayload(vm, address(proposal));
    _executeDueCuts();

    address weth = AaveV3EthereumAssets.WETH_UNDERLYING;
    address borrower = _fundBorrower();
    IERC20Metadata debtToken = IERC20Metadata(
      AaveV3Ethereum.POOL.getReserveVariableDebtToken(weth)
    );
    vm.prank(borrower);
    ICreditDelegationToken(address(debtToken)).approveDelegation(address(FORWARDER), BORROW_AMOUNT);

    uint256 capBefore = _borrowCap(weth);
    uint256 debtBefore = debtToken.balanceOf(borrower);

    vm.prank(AaveV3Ethereum.RISK_COUNCIL);
    FORWARDER.raiseCapAndBorrow(weth, BORROW_AMOUNT, borrower);

    assertEq(
      IERC20Metadata(weth).balanceOf(borrower),
      BORROW_AMOUNT,
      'borrower did not get the tokens'
    );
    assertApproxEqAbs(
      debtToken.balanceOf(borrower),
      debtBefore + BORROW_AMOUNT,
      2, // index rounding on the mint and on the balance read
      'debt not on the borrower'
    );
    assertEq(IERC20Metadata(weth).balanceOf(address(FORWARDER)), 0, 'forwarder kept tokens');

    uint256 capAfter = _borrowCap(weth);
    assertGt(capAfter, capBefore, 'cap not raised');
    IRvm.KeyState memory key = IRvm(RVM).getKeyState(weth, IRvm.CapKind.BORROW);
    assertLe(capAfter, key.maxCap, 'cap above the hard maximum');
  }

  /// @dev Every Core reserve but GHO, in getReservesList order: borrowable today first, then the rest.
  function _entries() internal view returns (Entry[] memory entries) {
    AaveV3Ethereum_CapsRateLimiterActivation_20261209 p = proposal;
    entries = new Entry[](68);
    entries[0] = Entry(AaveV3EthereumAssets.WETH_UNDERLYING, 0, p.WETH_MAX_HEADROOM());
    entries[1] = Entry(AaveV3EthereumAssets.wstETH_UNDERLYING, 0, p.WSTETH_MAX_HEADROOM());
    entries[2] = Entry(AaveV3EthereumAssets.WBTC_UNDERLYING, 0, p.WBTC_MAX_HEADROOM());
    entries[3] = Entry(AaveV3EthereumAssets.USDC_UNDERLYING, 0, p.USDC_MAX_HEADROOM());
    entries[4] = Entry(AaveV3EthereumAssets.DAI_UNDERLYING, 0, p.DAI_MAX_HEADROOM());
    entries[5] = Entry(AaveV3EthereumAssets.LINK_UNDERLYING, 0, p.LINK_MAX_HEADROOM());
    entries[6] = Entry(AaveV3EthereumAssets.USDT_UNDERLYING, 0, p.USDT_MAX_HEADROOM());
    entries[7] = Entry(AaveV3EthereumAssets.PYUSD_UNDERLYING, 0, p.PYUSD_MAX_HEADROOM());
    entries[8] = Entry(AaveV3EthereumAssets.USDe_UNDERLYING, 0, p.USDE_MAX_HEADROOM());
    entries[9] = Entry(AaveV3EthereumAssets.cbBTC_UNDERLYING, 0, p.CBBTC_MAX_HEADROOM());
    entries[10] = Entry(AaveV3EthereumAssets.USDS_UNDERLYING, 0, p.USDS_MAX_HEADROOM());
    entries[11] = Entry(AaveV3EthereumAssets.RLUSD_UNDERLYING, 0, p.RLUSD_MAX_HEADROOM());
    entries[12] = Entry(AaveV3EthereumAssets.USDtb_UNDERLYING, 0, p.USDTB_MAX_HEADROOM());
    entries[13] = Entry(AaveV3EthereumAssets.EURC_UNDERLYING, 0, p.EURC_MAX_HEADROOM());
    entries[14] = Entry(AaveV3EthereumAssets.USDG_UNDERLYING, 0, p.USDG_MAX_HEADROOM());
    entries[15] = Entry(AaveV3EthereumAssets.cirBTC_UNDERLYING, 0, p.CIRBTC_MAX_HEADROOM());
    entries[16] = Entry(p.USAT(), 0, p.USAT_MAX_HEADROOM());
    entries[17] = Entry(
      AaveV3EthereumAssets.AAVE_UNDERLYING,
      p.AAVE_MAX_CAP(),
      p.AAVE_MAX_HEADROOM()
    );
    entries[18] = Entry(AaveV3EthereumAssets.cbETH_UNDERLYING, 0, p.CBETH_MAX_HEADROOM());
    entries[19] = Entry(AaveV3EthereumAssets.rETH_UNDERLYING, 0, p.RETH_MAX_HEADROOM());
    entries[20] = Entry(AaveV3EthereumAssets.LUSD_UNDERLYING, 0, p.LUSD_MAX_HEADROOM());
    entries[21] = Entry(AaveV3EthereumAssets.CRV_UNDERLYING, 0, p.CRV_MAX_HEADROOM());
    entries[22] = Entry(AaveV3EthereumAssets.MKR_UNDERLYING, 0, p.MKR_MAX_HEADROOM());
    entries[23] = Entry(AaveV3EthereumAssets.SNX_UNDERLYING, 0, p.SNX_MAX_HEADROOM());
    entries[24] = Entry(AaveV3EthereumAssets.BAL_UNDERLYING, 0, p.BAL_MAX_HEADROOM());
    entries[25] = Entry(AaveV3EthereumAssets.UNI_UNDERLYING, 0, p.UNI_MAX_HEADROOM());
    entries[26] = Entry(AaveV3EthereumAssets.LDO_UNDERLYING, 0, p.LDO_MAX_HEADROOM());
    entries[27] = Entry(AaveV3EthereumAssets.ENS_UNDERLYING, 0, p.ENS_MAX_HEADROOM());
    entries[28] = Entry(AaveV3EthereumAssets.ONE_INCH_UNDERLYING, 0, p.ONE_INCH_MAX_HEADROOM());
    entries[29] = Entry(AaveV3EthereumAssets.FRAX_UNDERLYING, 0, p.FRAX_MAX_HEADROOM());
    entries[30] = Entry(AaveV3EthereumAssets.RPL_UNDERLYING, 0, p.RPL_MAX_HEADROOM());
    entries[31] = Entry(AaveV3EthereumAssets.sDAI_UNDERLYING, 0, p.SDAI_MAX_HEADROOM());
    entries[32] = Entry(AaveV3EthereumAssets.STG_UNDERLYING, 0, p.STG_MAX_HEADROOM());
    entries[33] = Entry(AaveV3EthereumAssets.KNC_UNDERLYING, 0, p.KNC_MAX_HEADROOM());
    entries[34] = Entry(AaveV3EthereumAssets.FXS_UNDERLYING, 0, p.FXS_MAX_HEADROOM());
    entries[35] = Entry(AaveV3EthereumAssets.crvUSD_UNDERLYING, 0, p.CRVUSD_MAX_HEADROOM());
    entries[36] = Entry(AaveV3EthereumAssets.weETH_UNDERLYING, 0, p.WEETH_MAX_HEADROOM());
    entries[37] = Entry(AaveV3EthereumAssets.osETH_UNDERLYING, 0, p.OSETH_MAX_HEADROOM());
    entries[38] = Entry(AaveV3EthereumAssets.ETHx_UNDERLYING, 0, p.ETHX_MAX_HEADROOM());
    entries[39] = Entry(
      AaveV3EthereumAssets.sUSDe_UNDERLYING,
      p.SUSDE_MAX_CAP(),
      p.SUSDE_MAX_HEADROOM()
    );
    entries[40] = Entry(AaveV3EthereumAssets.tBTC_UNDERLYING, 0, p.TBTC_MAX_HEADROOM());
    entries[41] = Entry(AaveV3EthereumAssets.rsETH_UNDERLYING, 0, p.RSETH_MAX_HEADROOM());
    entries[42] = Entry(AaveV3EthereumAssets.LBTC_UNDERLYING, 0, p.LBTC_MAX_HEADROOM());
    entries[43] = Entry(AaveV3EthereumAssets.eBTC_UNDERLYING, 0, p.EBTC_MAX_HEADROOM());
    entries[44] = Entry(
      AaveV3EthereumAssets.PT_eUSDE_29MAY2025_UNDERLYING,
      0,
      p.PT_EUSDE_29MAY2025_MAX_HEADROOM()
    );
    entries[45] = Entry(
      AaveV3EthereumAssets.PT_sUSDE_31JUL2025_UNDERLYING,
      0,
      p.PT_SUSDE_31JUL2025_MAX_HEADROOM()
    );
    entries[46] = Entry(
      AaveV3EthereumAssets.PT_USDe_31JUL2025_UNDERLYING,
      0,
      p.PT_USDE_31JUL2025_MAX_HEADROOM()
    );
    entries[47] = Entry(
      AaveV3EthereumAssets.PT_eUSDE_14AUG2025_UNDERLYING,
      0,
      p.PT_EUSDE_14AUG2025_MAX_HEADROOM()
    );
    entries[48] = Entry(AaveV3EthereumAssets.eUSDe_UNDERLYING, 0, p.EUSDE_MAX_HEADROOM());
    entries[49] = Entry(AaveV3EthereumAssets.FBTC_UNDERLYING, 0, p.FBTC_MAX_HEADROOM());
    entries[50] = Entry(
      AaveV3EthereumAssets.PT_sUSDE_25SEP2025_UNDERLYING,
      0,
      p.PT_SUSDE_25SEP2025_MAX_HEADROOM()
    );
    entries[51] = Entry(
      AaveV3EthereumAssets.PT_USDe_25SEP2025_UNDERLYING,
      0,
      p.PT_USDE_25SEP2025_MAX_HEADROOM()
    );
    entries[52] = Entry(
      AaveV3EthereumAssets.tETH_UNDERLYING,
      p.TETH_MAX_CAP(),
      p.TETH_MAX_HEADROOM()
    );
    entries[53] = Entry(AaveV3EthereumAssets.ezETH_UNDERLYING, 0, p.EZETH_MAX_HEADROOM());
    entries[54] = Entry(AaveV3EthereumAssets.XAUt_UNDERLYING, 0, p.XAUT_MAX_HEADROOM());
    entries[55] = Entry(
      AaveV3EthereumAssets.PT_sUSDE_27NOV2025_UNDERLYING,
      0,
      p.PT_SUSDE_27NOV2025_MAX_HEADROOM()
    );
    entries[56] = Entry(
      AaveV3EthereumAssets.PT_USDe_27NOV2025_UNDERLYING,
      0,
      p.PT_USDE_27NOV2025_MAX_HEADROOM()
    );
    entries[57] = Entry(
      AaveV3EthereumAssets.PT_USDe_5FEB2026_UNDERLYING,
      0,
      p.PT_USDE_5FEB2026_MAX_HEADROOM()
    );
    entries[58] = Entry(
      AaveV3EthereumAssets.PT_sUSDE_5FEB2026_UNDERLYING,
      0,
      p.PT_SUSDE_5FEB2026_MAX_HEADROOM()
    );
    entries[59] = Entry(AaveV3EthereumAssets.mUSD_UNDERLYING, 0, p.MUSD_MAX_HEADROOM());
    entries[60] = Entry(AaveV3EthereumAssets.syrupUSDT_UNDERLYING, 0, p.SYRUPUSDT_MAX_HEADROOM());
    entries[61] = Entry(
      AaveV3EthereumAssets.PT_USDe_7MAY2026_UNDERLYING,
      0,
      p.PT_USDE_7MAY2026_MAX_HEADROOM()
    );
    entries[62] = Entry(
      AaveV3EthereumAssets.PT_sUSDE_7MAY2026_UNDERLYING,
      0,
      p.PT_SUSDE_7MAY2026_MAX_HEADROOM()
    );
    entries[63] = Entry(
      AaveV3EthereumAssets.PT_srUSDe_2APR2026_UNDERLYING,
      0,
      p.PT_SRUSDE_2APR2026_MAX_HEADROOM()
    );
    entries[64] = Entry(AaveV3EthereumAssets.BTCb_UNDERLYING, 0, p.BTCB_MAX_HEADROOM());
    entries[65] = Entry(
      AaveV3EthereumAssets.PT_srUSDe_25JUN2026_UNDERLYING,
      0,
      p.PT_SRUSDE_25JUN2026_MAX_HEADROOM()
    );
    entries[66] = Entry(
      AaveV3EthereumAssets.PT_USDG_28MAY2026_UNDERLYING,
      0,
      p.PT_USDG_28MAY2026_MAX_HEADROOM()
    );
    entries[67] = Entry(
      AaveV3EthereumAssets.PT_srUSDe_22OCT2026_UNDERLYING,
      0,
      p.PT_SRUSDE_22OCT2026_MAX_HEADROOM()
    );
  }

  /// @dev Runs the cuts that are due right after execution, through the Router.
  function _executeDueCuts() internal {
    uint256[] memory ids = new uint256[](1);
    ids[0] = cutAgentId;
    (bool shouldExecute, IAgentHub.ActionData[] memory actions) = HUB.check(ids);
    assertTrue(shouldExecute, 'no cut due after execution');
    vm.prank(ROUTER);
    HUB.execute(actions);
  }

  /// @dev Stands in for the operator setup still pending at the fork block: the RiskOracle owner adds the update
  ///      type and authorizes the Router. A no-op once both are done on chain.
  function _setUpRiskOracle() internal {
    address owner = IOwnable(RISK_ORACLE).owner();
    string memory updateType = proposal.UPDATE_TYPE();
    if (IRiskOracleSetup(RISK_ORACLE).getAllUpdateTypes().length == 0) {
      vm.prank(owner);
      IRiskOracle(RISK_ORACLE).addUpdateType(updateType);
    }
    if (!IRiskOracleSetup(RISK_ORACLE).isAuthorized(ROUTER)) {
      vm.prank(owner);
      IRiskOracle(RISK_ORACLE).addAuthorizedSender(ROUTER);
    }
  }

  /// @dev Publishes a raise for `asset` to `newCap` on the RiskOracle, as a routed CRE report would.
  function _publishRaise(address asset, uint256 newCap) internal {
    string memory updateType = proposal.UPDATE_TYPE();
    vm.prank(ROUTER);
    IRiskOracle(RISK_ORACLE).publishRiskParameterUpdate(
      'e2e-test',
      abi.encode(newCap),
      updateType,
      asset,
      bytes('')
    );
  }

  /// @dev A borrower with WBTC collateral. The WBTC supply cap is lifted in the fork so the deposit fits.
  function _fundBorrower() internal returns (address borrower) {
    borrower = makeAddr('borrower');
    address wbtc = AaveV3EthereumAssets.WBTC_UNDERLYING;
    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    AaveV3Ethereum.POOL_CONFIGURATOR.setSupplyCap(wbtc, 0);
    deal(wbtc, borrower, COLLATERAL_AMOUNT);
    vm.startPrank(borrower);
    IERC20Metadata(wbtc).approve(address(AaveV3Ethereum.POOL), COLLATERAL_AMOUNT);
    AaveV3Ethereum.POOL.supply(wbtc, COLLATERAL_AMOUNT, borrower, 0);
    vm.stopPrank();
  }

  function _assertAgent(
    uint256 agentId,
    address agent,
    address riskOracle,
    uint256 minimumDelay
  ) internal view {
    assertEq(HUB.getAgentAddress(agentId), agent);
    assertTrue(HUB.isAgentEnabled(agentId), 'agent not enabled');
    assertEq(HUB.getRiskOracle(agentId), riskOracle);
    assertEq(HUB.getUpdateType(agentId), proposal.UPDATE_TYPE());
    assertEq(HUB.getAgentAdmin(agentId), MiscEthereum.PROTOCOL_GUARDIAN);
    assertEq(HUB.getExpirationPeriod(agentId), proposal.EXPIRATION_PERIOD());
    assertEq(HUB.getMinimumDelay(agentId), minimumDelay);
    assertTrue(HUB.isMarketsFromAgentEnabled(agentId), 'markets not read from the agent');
    assertEq(abi.decode(HUB.getAgentContext(agentId), (address)), AaveV3Ethereum.CONFIG_ENGINE);

    assertTrue(HUB.isAgentPermissioned(agentId), 'agent not permissioned');
    address[] memory senders = HUB.getPermissionedSenders(agentId);
    assertEq(senders.length, 1, 'one permissioned sender');
    assertEq(senders[0], ROUTER);

    // Both agents delegatecall the config engine, so the PoolConfigurator checks the role on the agent.
    assertTrue(AaveV3Ethereum.ACL_MANAGER.isRiskAdmin(agent), 'agent is not a risk admin');
  }

  function _isDue(address[] memory markets, address asset) internal pure returns (bool) {
    for (uint256 i; i < markets.length; ++i) if (markets[i] == asset) return true;
    return false;
  }

  function _borrowCap(address asset) internal view returns (uint256) {
    return AaveV3Ethereum.POOL.getConfiguration(asset).getBorrowCap();
  }

  function _debtTokens(address asset) internal view returns (uint256) {
    IERC20Metadata debt = IERC20Metadata(AaveV3Ethereum.POOL.getReserveVariableDebtToken(asset));
    return debt.totalSupply() / 10 ** debt.decimals();
  }
}
