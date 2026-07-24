[h1]Durability & Repair[/h1]

Repairable equipment waits for repair instead of disappearing at zero
durability. Non-repairable armor keeps its vanilla break behavior.

[h2]Features[/h2]

[list]
[*][b]Repair Combine:[/b] use one matching armor, fueled, or finite-use item on another. The material item's remaining percentage is added to the target, capped at 100%, and the material item is consumed.
[*][b]Yellow Amulet:[/b] stays equipped at zero fuel but becomes inert. Light, bloom, speed, sanity, and shadow-level effects return after refuelling.
[*][b]Eye Mask and Shield of Terror:[/b] persist and unequip at zero. Feed them before equipping again.
[*][b]Bone Helm:[/b] persists and unequips at zero. Each Nightmare Fuel restores 25% durability.
[*][b]Sewable equipment:[/b] persists, unequips, and remains blocked until repaired with a Sewing Kit.
[*][b]Repairable armor:[/b] persists and unequips at zero. A usable matching replacement in the inventory is equipped when possible.
[*][b]Thermal Stone:[/b] no longer wears out and no longer shows a durability percentage.
[*][b]Dreadstone equipment:[/b] remains completely vanilla and is excluded from Repair Combine.
[/list]

[h2]Configuration[/h2]

Every gameplay group can be enabled or disabled independently:

[list]
[*]Repair Combine
[*]Sewable items
[*]Repairable armor
[*]Yellow Amulet
[*]Eye Mask
[*]Shield of Terror
[*]Bone Helm
[*]Infinite Thermal Stone
[/list]

All gameplay options default to [b]Enabled[/b]. Debug Logging defaults to
[b]Disabled[/b].

[h2]Multiplayer and troubleshooting[/h2]

The server and every joining player must install and enable the same version.
Configuration belongs to the world/host.

If an item behaves differently on the host and a client, enable Debug Logging,
restart the world, reproduce the problem, and include both the affected
client's log and the shard's server log. The host/server console command
[code]DURABILITY_DST_DEBUG()[/code] reports effective settings, spawned target
items, successful server patches, and patch errors.

Version: 1.3.4

[hr][/hr]

[h1]Türkçe[/h1]

Tamir edilebilen ekipmanlar dayanıklılık sıfıra ulaştığında kaybolmaz; otomatik
çıkarılır ve tamir edilene kadar yeniden takılamaz. Yellow Amulet takılı kalır
ama yakıt doldurulana kadar etkisizleşir. Aynı tür dayanıklılık kullanan iki
eşya birleştirilebilir; kaynak eşyanın kalan yüzdesi hedefe eklenir ve kaynak
eşya tüketilir. Tamir edilemeyen zırhlar normal şekilde kırılır.

Thermal Stone aşınmaz. Bone Helm, Nightmare Fuel ile her kullanımda %25 tamir
edilebilir. Dreadstone Armor ve Dreadstone Helm tamamen vanilla davranışını
korur. Bütün oynanış grupları dünya ayarlarından ayrı ayrı kapatılabilir.
