# Changelog

## 1.3.0 - 2026-07-13

- Added Repair Combine: use one matching armor, fueled or finiteuses item on
  another to add the material item's remaining durability to the target.
- Repair Combine caps the target at 100% durability and consumes one material
  item.
- Dreadstone Armor, Dreadstone Helm and Battle Helm now always keep their
  vanilla break/removal behavior.

## 1.2.2 - 2026-07-13

- Non-repairable armor now keeps the vanilla break/removal behavior.
- Repairable armor still persists, unequips at zero durability and cannot be
  equipped again until repaired.
- When repairable equipment unequips at zero durability, a matching usable
  replacement is equipped from inventory when available.
- Yellow Amulet still stays equipped at zero fuel, but its effects are disabled
  until refueled.

## 1.2.1 - 2026-07-09

Internal cleanup; no gameplay changes intended.

- Removed the copied vanilla `Fueled:DoDelta` body: replacing each prefab's
  depleted callback is enough to keep fueled items at zero durability.
- Bone Helm now relies on the vanilla `shadowdominance` component and equip
  handlers for its owner effects instead of manual tag bookkeeping.
- Yellow Amulet restores its effects by replaying the vanilla equip handler
  instead of a hand-copied light/bloom/fuel sequence.
- Unified the broken-item stat overrides into one helper and the client-side
  "component missing" diagnostics into one message.
- Simplified `MakePersistentArmor` to always unequip and block re-equipping,
  matching how every caller already used it.

## 1.2.0 - 2026-07-07

- Sewable wearables now persist at zero durability, unequip and cannot be
  equipped again until repaired.
- Other armor now uses the same persistent broken state by default.
- Bone Helm and Dreadstone equipment now require an external repair above zero
  before they can be equipped again.
- Dreadstone retains its normal self-regeneration whenever it is usable and
  equipped.
- Replaced delayed broken-item equip rejection with replicated equip
  restrictions.

## 1.1.2 - 2026-07-07

- Fixed prefab error isolation using the sandbox-safe `GLOBAL.pcall` function.

## 1.1.1 - 2026-07-07

- Fixed a server crash when spawning or equipping Bone Helm caused by a
  sandboxed `FUELTYPE` lookup.
- Isolated prefab patch errors so one item failure is logged without disabling
  the entire mod.
- Added per-prefab patch-error counts to `DURABILITY_DST_DEBUG()`.

## 1.1.0 - 2026-07-07

- Added an English enable/disable option for every affected item.
- Added optional multiplayer diagnostics for mod loading, prefab patching,
  durability break events and refuelling.
- Debug output now explains when only a client prefab is seen and the server-side
  component is missing.

## 1.0.0 - 2026-07-06

- Yellow Amulet persists at zero fuel and becomes fully inactive until refueled.
- Dreadstone Armor and Helm persist, unequip when broken, and may be equipped at
  zero durability to use their normal repair mechanic without granting bonuses.
- Eye Mask and Shield of Terror persist, unequip when broken, and cannot be
  equipped again until repaired.
- Bone Helm persists, becomes inactive at zero durability, and accepts Nightmare
  Fuel; each fuel restores 25% durability.
- Thermal Stones no longer lose durability and no longer display a durability
  percentage.
