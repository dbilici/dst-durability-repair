# Changelog

## 1.3.5 - 2026-07-25

- Added optional Dreadstone Armor and Dreadstone Helm persistence, disabled by
  default.
- When enabled, Dreadstone equipment no longer disappears at zero durability.
  It unequips, allows the vanilla matching replacement behavior, and remains
  equippable at zero so its normal equipped self-repair can restart.
- Disabled absorption, planar defense, shadow resistance, waterproofing, and
  protection-related tags while Dreadstone equipment is at zero durability.
- Updated the Steam-visible author metadata to `k0za1ak`.

## 1.3.4 - 2026-07-24

- Prepared a new Workshop-uploadable version after synchronizing the source
  with the working 1.3.3 Steam runtime.
- Expanded the Steam description and multiplayer diagnostic documentation.
- No additional gameplay balance changes beyond the recovered 1.3.3 fixes.

## 1.3.3 - 2026-07-16

- Kept Dreadstone Armor and Dreadstone Helm fully vanilla even when another mod
  adds a repair component to them.
- Prevented Dreadstone equipment from becoming eligible for the generic armor
  persistence and Repair Combine patches.
- Switched Bone Helm refuelling to the item-aware fuel callback and played the
  vanilla Nightmare Fuel sound from the player when available, including on
  dedicated servers.
- Routed Repair Combine feedback through the player's replicated vanilla repair
  event so the HUD sound works reliably on dedicated servers.

## 1.3.0 - 2026-07-13

- Added Repair Combine: use one matching armor, fueled or finiteuses item on
  another to add the material item's remaining durability to the target.
- Repair Combine caps the target at 100% durability and consumes one material
  item.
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
