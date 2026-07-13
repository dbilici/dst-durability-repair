# Durability & Repair

Repairable equipment is unequipped when its durability reaches zero and waits
for repair, except Yellow Amulet, which stays equipped but inert. Non-repairable
armor keeps the vanilla behavior and breaks. Matching durable items can also be
combined to merge durability.

## Features

- **Repair Combine:** use one matching item on another to add their durability
  percentages together, up to 100%. The material item is consumed.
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
- **Repairable armor:** persists, unequips and becomes non-equippable at zero
  until repaired. If a matching usable replacement is in inventory, it is
  equipped after the broken item is unequipped. Non-repairable armor breaks
  normally.
- **Thermal Stone:** has unlimited durability and hides the durability percentage.

All players must have the mod enabled.

Each item can be enabled or disabled separately in the world mod settings.
Optional debug logging and the `DURABILITY_DST_DEBUG()` server-console command
help diagnose multiplayer installation and patching issues.

---

# Türkçe

Tamir edilebilen ekipmanlar dayanıklılık sıfıra ulaştığında otomatik çıkarılır
ve tamir edilene kadar yeniden takılamaz; Yellow Amulet ise takılı kalır ama
etkisizleşir. Aynı prefab'a sahip dayanıklılık kullanan ekipmanlar
birleştirilebilir; kaynak eşyanın kalan dayanıklılığı hedefe eklenir ve kaynak
eşya tüketilir. Aynı eşyadan sağlam bir yedek varsa equip edilmeye çalışılır.
Tamir edilemeyen zırhlar normal şekilde kırılır. Thermal Stone aşınmaz; Bone
Helm ise Nightmare Fuel ile doldurulabilir.
