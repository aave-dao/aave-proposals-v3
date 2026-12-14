import {Effect} from 'effect';
import {isV2Market, isV3Market} from '../common';
import {AnyFeatureModule, CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {flashBorrower} from './flashBorrower';
import {capsUpdates} from './capsUpdates';
import {rateUpdatesV2, rateUpdatesV3} from './rateUpdates';
import {collateralsUpdates} from './collateralsUpdates';
import {borrowsUpdates} from './borrowsUpdates';
import {eModeUpdates} from './eModesUpdates';
import {eModeCreations} from './eModesCreation';
import {eModeAssets} from './eModesAssets';
import {priceFeedsUpdates} from './priceFeedsUpdates';
import {freezeUpdates} from './freeze';
import {emissionUpdates} from './emission';
import {assetListing, assetListingCustom} from './assetListing';
import {hubAssetListing} from './v4/hub/hubAssetListing';
import {hubAssetConfigUpdate} from './v4/hub/hubAssetConfigUpdate';
import {hubSpokeToAssetsAddition} from './v4/hub/hubSpokeToAssetsAddition';
import {hubSpokeConfigUpdate} from './v4/hub/hubSpokeConfigUpdate';
import {hubAssetHalt} from './v4/hub/hubAssetHalt';
import {hubAssetDeactivation} from './v4/hub/hubAssetDeactivation';
import {hubAssetCapsReset} from './v4/hub/hubAssetCapsReset';
import {hubSpokeDeactivation} from './v4/hub/hubSpokeDeactivation';
import {hubSpokeCapsReset} from './v4/hub/hubSpokeCapsReset';
import {spokeReserveListing} from './v4/spoke/spokeReserveListing';
import {spokeReserveConfigUpdate} from './v4/spoke/spokeReserveConfigUpdate';
import {spokeLiquidationConfigUpdate} from './v4/spoke/spokeLiquidationConfigUpdate';
import {spokeDynamicReserveConfigAddition} from './v4/spoke/spokeDynamicReserveConfigAddition';
import {spokeDynamicReserveConfigUpdate} from './v4/spoke/spokeDynamicReserveConfigUpdate';
import {spokePositionManagerUpdate} from './v4/spoke/spokePositionManagerUpdate';
import {accessManagerRoleMembership} from './v4/access/accessManagerRoleMembership';
import {accessManagerRoleUpdate} from './v4/access/accessManagerRoleUpdate';
import {accessManagerTargetFunctionRoleUpdate} from './v4/access/accessManagerTargetFunctionRoleUpdate';
import {accessManagerTargetAdminDelayUpdate} from './v4/access/accessManagerTargetAdminDelayUpdate';
import {positionManagerSpokeRegistration} from './v4/positionManager/positionManagerSpokeRegistration';
import {positionManagerRoleRenouncement} from './v4/positionManager/positionManagerRoleRenouncement';
import {onboardAssetToHub} from './v4/bundles/onboardAssetToHub';
import {onboardReserveToSpoke} from './v4/bundles/onboardReserveToSpoke';
import {tuneSpokeRisk} from './v4/bundles/tuneSpokeRisk';
import {tuneReserveRisk} from './v4/bundles/tuneReserveRisk';
import {wirePositionManager} from './v4/bundles/wirePositionManager';
import {manageRole} from './v4/bundles/manageRole';

const PLACEHOLDER_MODULE: FeatureModule<{}> = {
  description: 'Something different not supported by configEngine',
  value: FEATURE.OTHERS,
  cli: () => Effect.succeed({}),
  build: ({}) => {
    const response: CodeArtifact = {
      code: {execute: ['// custom code goes here']},
    };
    return response;
  },
};
const FEATURE_MODULES_V2: AnyFeatureModule[] = [rateUpdatesV2, PLACEHOLDER_MODULE];
const FEATURE_MODULES_V3: AnyFeatureModule[] = [
  rateUpdatesV3,
  capsUpdates,
  collateralsUpdates,
  borrowsUpdates,
  flashBorrower,
  priceFeedsUpdates,
  assetListing,
  assetListingCustom,
  eModeCreations,
  eModeUpdates,
  eModeAssets,
  freezeUpdates,
  emissionUpdates,
  PLACEHOLDER_MODULE,
];
const FEATURE_MODULES_V4: AnyFeatureModule[] = [
  hubAssetListing,
  hubAssetConfigUpdate,
  hubSpokeToAssetsAddition,
  hubSpokeConfigUpdate,
  hubAssetHalt,
  hubAssetDeactivation,
  hubAssetCapsReset,
  hubSpokeDeactivation,
  hubSpokeCapsReset,
  spokeReserveListing,
  spokeReserveConfigUpdate,
  spokeLiquidationConfigUpdate,
  spokeDynamicReserveConfigAddition,
  spokeDynamicReserveConfigUpdate,
  spokePositionManagerUpdate,
  accessManagerRoleMembership,
  accessManagerRoleUpdate,
  accessManagerTargetFunctionRoleUpdate,
  accessManagerTargetAdminDelayUpdate,
  positionManagerSpokeRegistration,
  positionManagerRoleRenouncement,
  onboardAssetToHub,
  onboardReserveToSpoke,
  tuneSpokeRisk,
  tuneReserveRisk,
  wirePositionManager,
  manageRole,
  PLACEHOLDER_MODULE,
];

export function featureModulesFor(market: MarketIdentifier): ReadonlyArray<AnyFeatureModule> {
  if (isV2Market(market)) return FEATURE_MODULES_V2;
  if (isV3Market(market)) return FEATURE_MODULES_V3;
  return FEATURE_MODULES_V4;
}
