# Durability & Repair

![Durability & Repair](workshop_preview.png)

## Release status

- Version: `1.3.5`
- Steam Workshop ID: `3759186161`
- Steam Workshop visibility: Public
- Workshop URL: https://steamcommunity.com/sharedfiles/filedetails/?id=3759186161

This DST mod changes how selected equipment behaves when its durability reaches
zero:

- Yellow Amulet (`yellowamulet` / Magiluminescence)
- Eye Mask (`eyemaskhat`)
- Shield of Terror (`shieldofterror`)
- Bone Helm (`skeletonhat`)
- Dreadstone Armor (`armordreadstone`) and Dreadstone Helm (`dreadstonehat`)
- Thermal Stone (`heatrock`)
- Clothing and equipment repairable with a Sewing Kit
- Other armor with an existing repair path
- Condition-tracked equipment that shares the same prefab

## Behavior

- Two armor, fueled, or finite-use items with the same prefab can be combined.
  The material item's remaining percentage is added to the target, capped at
  100%, and the material item is consumed.
- Yellow Amulet stays equipped at zero fuel, but its light, bloom, speed,
  sanity, and shadow-level effects turn off until it is refuelled.
- Eye Mask and Shield of Terror persist at zero, unequip automatically, and
  cannot be equipped again until repaired.
- Bone Helm persists at zero and remains blocked until repaired. Each Nightmare
  Fuel restores 25% durability.
- Sewable equipment persists, unequips automatically, and remains blocked until
  repaired with a Sewing Kit.
- Other armor with a repair path persists at zero, unequips automatically, and
  cannot be equipped or provide protection until repaired.
- When an item is automatically unequipped, the mod tries to equip a usable
  replacement with the same prefab from the inventory.
- Non-repairable armor keeps its vanilla break behavior.
- Dreadstone support is disabled by default. When enabled, Dreadstone Armor and
  Dreadstone Helm persist and unequip at zero, remain equippable so their
  normal equipped self-repair can restart, and provide no protection while
  empty. Vanilla matching replacement behavior is preserved. They remain
  excluded from Repair Combine.
- Thermal Stone no longer loses durability through temperature cycles and no
  longer displays a durability percentage in the inventory.

## Configuration

Every affected item has an individual **Enabled / Disabled** setting.
Dreadstone support defaults to **Disabled**; the existing gameplay options
remain enabled by default. Settings are stored per world and must be enabled by
the host/server when adding the mod to an existing multiplayer world.

## Multiplayer diagnostics

Enable **Debug Logging** in the world's mod configuration, restart the world,
then inspect `client_log.txt` and the shard's `server_log.txt`. A working server
patch prints messages such as:

```text
[Durability & Repair 1.3.5][server] yellowamulet: applying persistent fuel patch
```

If only `[client] ... component missing` appears and no matching `[server]`
message exists, the mod is installed for the client but is not enabled on the
world/server.

The host or server console can also run:

```text
DURABILITY_DST_DEBUG()
```

This reports each setting, the number of spawned target items and how many were
patched on that runtime.

> Note: The raw Yellow Gem (`yellowgem`) is neither condition-tracked nor
> equippable. The Yellow Amulet is therefore the intended target.
