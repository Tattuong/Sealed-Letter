# Google Play IAP — Sealed Letter

Package: `com.sealedlettermng.sealedletter`

## Coin packs (consumable)
| Product ID | Coins |
|------------|-------|
| slt_pack_1 | 50 |
| slt_pack_2 | 100 |
| slt_pack_3 | 200 |
| slt_pack_4 | 350 |
| slt_pack_5 | 500 |
| slt_pack_6 | 750 |
| slt_pack_7 | 1000 |
| slt_pack_8 | 1500 |
| slt_pack_9 | 2200 |
| slt_pack_10 | 3000 |

## Premium (non-consumable)
- `slt_remove_ads` — Remove ads

## Remote kill-switch
GET `https://api2.blwsmartware.net/N231.json`

If `disable=1`: hide Google Billing UI, shop with coins still works.

Expected JSON fields: `name`, `id`, `version`, `disable`, `code`, `status`, `msg`

Current: `code=FULL_IAP`, `disable=0`, `status=ONLINE`
