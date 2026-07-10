# Durability DST

Bu DST modu özel ekipmanların kırılma davranışlarını değiştirir:

- Yellow Amulet (`yellowamulet` / Magiluminescence)
- Dreadstone Armor (`armordreadstone`)
- Dreadstone Helm (`dreadstonehat`)
- Eye Mask (`eyemaskhat`)
- Shield of Terror (`shieldofterror`)
- Bone Helm (`skeletonhat`)
- Thermal Stone (`heatrock`)
- Sewing Kit ile tamir edilebilen kıyafet ve ekipmanlar
- Diğer standart zırhlar

## Davranışlar

- Yellow Amulet sıfır yakıtta takılı kalır; ışık, bloom, hız, sanity ve shadow
  level etkileri kapanır. Yakıt doldurulunca yeniden çalışır.
- Dreadstone Armor ve Helm sıfıra düştüğünde çıkarılıp envantere geri konur ve
  tamir edilene kadar giyilemez. Dayanıklılık tekrar sıfırın üstüne çıkarılıp
  giyildiğinde sanity kullanan doğal tamir mekanizması normal çalışır.
- Eye Mask ve Shield of Terror sıfırda kaybolmaz, otomatik çıkarılır ve tamir
  edilene kadar yeniden kuşanılamaz.
- Bone Helm sıfırda kaybolmaz ve tamir edilene kadar giyilemez. Nightmare Fuel
  kabul eder; her Nightmare Fuel dayanıklılığın yüzde 25'ini doldurur.
- Dikilebilir ekipmanlar sıfırda kaybolmaz, otomatik çıkarılır ve Sewing Kit ile
  tamir edilene kadar giyilemez.
- Diğer zırhlar sıfırda kaybolmaz, otomatik çıkarılır ve tamir edilene kadar
  giyilemez veya koruma sağlamaz.
- Thermal Stone artık sıcak-soğuk döngülerinde dayanıklılık kaybetmez ve
  envanterde durability yüzdesi göstermez.

## Configuration

Every affected item has an individual **Enabled / Disabled** setting. Settings
are stored per world and must be enabled by the host/server when adding the mod
to an existing multiplayer world.

## Multiplayer diagnostics

Enable **Debug Logging** in the world's mod configuration, restart the world,
then inspect `client_log.txt` and the shard's `server_log.txt`. A working server
patch prints messages such as:

```text
[Durability DST 1.2.1][server] yellowamulet: applying persistent fuel patch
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

> Not: Ham Yellow Gem (`yellowgem`) dayanıklılık kullanan veya kuşanılan bir
> eşya değildir. Bu nedenle burada Yellow Amulet hedeflenmiştir.
