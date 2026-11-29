---
tags: [system]
updated: 2026-11-22
---
# Combat Adapter
`ServerScriptService.SpinServer.CombatAdapter`: the **only** place damage, stun, block and knockback happen.
- `Hooks.ApplyDamage / ApplyStun / IsBlocking / CanAct / CanBeHit`: plug in your own combat system
- Attributes: `Blocking`, `IFrames`, `Armored`, `Stunned`
- Safety caps: MaxKnockback 90, MaxStun 1.0, stun immunity 0.5 s after a stun ends

## Steel Ball Run peace and ultimate meter (2026-11-28)
- `canBeHit` refuses any hit where the target **or** the attacker's character has `RacePeace` (the race's first stage).
- **Ultimates don't refill the meter:** `TuskService.spendUlt` sets the player attribute `TuskUltNoGainUntil`, and for `TuskConfig.Ultimate.NoGainAfterUse` (10 s) `addUlt` gives nothing. So an ultimate's own hits (and a perfect dodge in that window) can't pay for the next one.

## Knockback safety (and the void rescue)
**The bug:** the user got sent flying and dropped into the void by DIO, and then by every NPC.
- **Cause:** knockback, the NPC dash and C-Moon's gravity pushes each used a `LinearVelocity` with `MaxForce = math.huge`. When hits landed faster than a push lasted (a barrage, or a 4-hit combo), the pushes stacked: several infinite-force constraints fought each other, Roblox's physics blew up, and the player was thrown to a broken (NaN) position, which is the void.
- **One push at a time:** `applyKnockback` removes any old `SpinKnockback` before adding a new one.
- **A finite force:** each push uses `body mass × KnockbackForce` (3000), still strong but never infinite.
- **No broken directions:** a NaN or infinite direction or strength falls back to "straight back" or does nothing.
- **NPC dash:** it pushes sideways only (`PerAxis`, no vertical force) with a finite force, so it can't launch whoever it runs into.

**Void rescue (`VoidRescue`):** every 0.25 s each player's last safe spot is remembered (standing on something, not flying fast).
- **When it triggers:** a position that's NaN, below Y −150, above Y 3000, or more than 20,000 studs out.
- **What it does:** it clears every push, stops the player dead and puts them back on that safe spot. Numbers: `TuskConfig.VoidRescue`.
