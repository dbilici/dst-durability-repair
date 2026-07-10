# Durability DST

Stops selected special equipment from disappearing when its durability reaches
zero and gives each item an appropriate broken state.

## Features

- **Yellow Amulet:** stays equipped at zero fuel, but its light, bloom, movement
  speed, sanity and shadow-level effects are disabled until refueled.
- **Dreadstone Armor & Helm:** unequip at zero durability and cannot be equipped
  again until repaired above zero. Their normal sanity-powered regeneration is
  unchanged whenever they are usable and equipped.
- **Eye Mask & Shield of Terror:** unequip and persist at zero durability. They
  cannot be equipped again until fed and repaired.
- **Bone Helm:** persists at zero, cannot be equipped while broken and accepts
  Nightmare Fuel; each fuel restores 25% durability.
- **Sewable equipment:** persists, unequips and becomes non-equippable at zero
  until repaired with a Sewing Kit.
- **Other armor:** persists, unequips and becomes non-equippable at zero until
  repaired.
- **Thermal Stone:** has unlimited durability and hides the durability percentage.

All players must have the mod enabled.

Each item can be enabled or disabled separately in the world mod settings.
Optional debug logging and the `DURABILITY_DST_DEBUG()` server-console command
help diagnose multiplayer installation and patching issues.

---

# Türkçe

Seçili özel ekipmanların dayanıklılığı sıfıra ulaştığında kaybolmasını engeller.
Kırık eşyalar tamir edilene kadar koruma ve özel bonus sağlamaz. Thermal Stone
aşınmaz; Bone Helm ise Nightmare Fuel ile doldurulabilir.
