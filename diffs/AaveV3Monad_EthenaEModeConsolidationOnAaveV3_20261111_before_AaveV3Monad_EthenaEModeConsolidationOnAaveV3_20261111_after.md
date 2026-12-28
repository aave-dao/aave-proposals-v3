## EMode changes

### EMode: USDe__Stablecoins (id: 7)

| description | value before | value after |
| --- | --- | --- |
| label | - | USDe__Stablecoins |
| ltv | - | 91 % |
| liquidationThreshold | - | 93 % |
| liquidationBonus | - | 2 % [10200] |
| borrowableBitmap | - | USDT0, USDC, AUSD, GHO |
| collateralBitmap | - | USDe |
| isolated | - | :x: |


## Event logs

#### 0xC7A386Da9cB528aa86feD862a7bf33d10AA8455B (AaveV3Monad.POOL_CONFIGURATOR)

| index | event |
| --- | --- |
| 0 | AssetLtvzeroInEModeChanged(asset: 0x9FC74f8Ed616B5BaF52a170caa97d6d3898602d1 (symbol: PT-AUSD-8OCT2026), categoryId: 5, ltvzero: true) |
| 1 | AssetLtvzeroInEModeChanged(asset: 0x8B562578b2f9Aa8C14cCda3c5d6CBCEaD3B06a57 (symbol: PT-AUSD-17DEC2026), categoryId: 6, ltvzero: true) |
| 2 | EModeCategoryAdded(categoryId: 7, ltv: 9100, liquidationThreshold: 9300, liquidationBonus: 10200, oracle: 0x0000000000000000000000000000000000000000, label: USDe__Stablecoins) |
| 3 | EModeCategoryIsolationChanged(categoryId: 7, isolated: false) |
| 4 | AssetCollateralInEModeChanged(asset: 0x5d3a1Ff2b6BAb83b63cd9AD0787074081a52ef34 (symbol: USDe), categoryId: 7, collateral: true) |
| 5 | AssetBorrowableInEModeChanged(asset: 0xe7cd86e13AC4309349F30B3435a9d337750fC82D (symbol: USDT0), categoryId: 7, borrowable: true) |
| 6 | AssetBorrowableInEModeChanged(asset: 0x754704Bc059F8C67012fEd69BC8A327a5aafb603 (symbol: USDC), categoryId: 7, borrowable: true) |
| 7 | AssetBorrowableInEModeChanged(asset: 0x00000000eFE302BEAA2b3e6e1b18d08D69a9012a (symbol: AUSD), categoryId: 7, borrowable: true) |
| 8 | AssetBorrowableInEModeChanged(asset: 0xfc421aD3C883Bf9E7C4f42dE845C4e4405799e73 (symbol: GHO), categoryId: 7, borrowable: true) |

#### 0xa9d0EAFF48cE1DF468f9eAeb7e628c413343F6A2 (AaveV3Monad.ACL_ADMIN, GovernanceV3Monad.EXECUTOR_LVL_1)

| index | event |
| --- | --- |
| 9 | ExecutedAction(target: 0x5615dEB798BB3E4dFa0139dFa1b3D433Cc23b72f, value: 0, signature: execute(), data: 0x, executionTime: 1796065862, withDelegatecall: true, resultData: 0x) |

#### 0x442CA936e5E6Db875357d0A16481145c96dd9a82 (GovernanceV3Monad.PAYLOADS_CONTROLLER)

| index | event |
| --- | --- |
| 10 | PayloadExecuted(payloadId: 13) |

## Raw storage changes

### 0x442ca936e5e6db875357d0a16481145c96dd9a82 (GovernanceV3Monad.PAYLOADS_CONTROLLER)

| slot | previous value | new value |
| --- | --- | --- |
| 0xa8f2d96126c6d0ad63adabaef7bf5cf47f163fb0c218a473d28f62312d197bcf | 0x006b0dca45000000000002000000000000000000000000000000000000000000 | 0x006b0dca45000000000003000000000000000000000000000000000000000000 |
| 0xa8f2d96126c6d0ad63adabaef7bf5cf47f163fb0c218a473d28f62312d197bd0 | 0x000000000000000000093a800000000000006b3beec600000000000000000000 | 0x000000000000000000093a800000000000006b3beec60000000000006b0dca46 |

### 0x69a5f9ad4f96ebf0a0c792dd42a01cc5c0102fef (AaveV3Monad.POOL)

| slot | previous value | new value |
| --- | --- | --- |
| 0x01290583d43e205f46f8d824d1236df318521e471f570a5b36fa1844856e40d8 | 0x000000000000000000000000000000000000000000000000000000000000080f | 0x000000000000000000000000000020000000000000000000000000000000080f |
| 0x1e4061ed12ce1f4439fe6c7922bd1dce45af754358ce2f94214f93749947e40a | 0x0000000000000000000000000000000000000000000000000000000000000000 | 0x000000000000000000000000000000000000000000000000000427d82454238c |
| 0x1e4061ed12ce1f4439fe6c7922bd1dce45af754358ce2f94214f93749947e40b | 0x0000000000000000000000000000000000000000000000000000000000000000 | 0x555344655f5f537461626c65636f696e73000000000000000000000000000022 |
| 0x1e4061ed12ce1f4439fe6c7922bd1dce45af754358ce2f94214f93749947e40c | 0x0000000000000000000000000000000000000000000000000000000000000000 | 0x0000000000000000000000000000000000000000000000000000000000000813 |
| 0x50039cf134a124858bd88bbc9225ec3c537b89a0e9237ce39fe1813e6edf8259 | 0x0000000000000000000000000000000000000000000000000000000000000807 | 0x0000000000000000000000000000100000000000000000000000000000000807 |


## Raw diff

```json
{
  "eModes": {
    "7": {
      "from": null,
      "to": {
        "borrowableBitmap": "2067",
        "collateralBitmap": "4",
        "eModeCategory": 7,
        "isolated": false,
        "label": "USDe__Stablecoins",
        "liquidationBonus": 10200,
        "liquidationThreshold": 9300,
        "ltv": 9100
      }
    }
  }
}
```
