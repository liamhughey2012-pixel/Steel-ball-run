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
