---
tags: [system, server, client, cosmetic]
updated: 2026-11-29
---
# Alternate Outfits
Every character's outfit can be worn in other looks, unlocked by **knockouts with that character**. Shared: `SpinShared.OutfitVariants`. Server: `OutfitService` (and `DataService` saves it). Client: `UI/OutfitClient`.

| Look | Unlock | What it does |
|---|---|---|
| CLASSIC | always | the normal outfit |
| MIDNIGHT | 5 KOs | dark navy and steel |
| *(hand-made)* | 10 KOs | Johnny: Jockey Silks · Gyro: Racing Colours · DIO: Phantom Blood · Jotaro: White Coat (Part 4) · Giorno: Pink Suit · Kira: Kosaku's Suit · Jolyne: Prison Uniform · Diavolo: The Boss |
| GILDED | 15 KOs | gold and ivory |
| REQUIEM | 30 KOs | violet and silver |

![[outfit_variants_dio.png]]

**How it works:**
- **KOs:** the hit that drops someone gives a KO for the character you're playing (once per victim). They're kept in the player attributes `OutfitKOs` and `OutfitChoice` (JSON), saved by DataService.
- **Choosing:** the **OUTFITS** button at the left of the screen opens the wardrobe. It shows every look for your current character with a swatch, and either WEAR / WEARING or "12 / 15 KOs". It asks the server over the `Outfit` remote, and OutfitService checks the look is unlocked.
- **Wearing:** the server sets the character attribute `OutfitVariant`. Every outfit module listens for it and rebuilds itself.
- **The colour swap:** while an outfit builds, `OutfitVariants.push(C, who, character)` swaps the module's colour table for the look, then puts it back. Skin, eyes, lips and similar parts are skipped.
  - The generic looks transform every colour in HSV.
  - The hand-made ones change only the listed keys.
  - This hook was added to all 30 outfit modules (`applyLook` plus a wrapper `apply`).
- A banner shows when a KO unlocks a new look ("NEW OUTFIT UNLOCKED").
