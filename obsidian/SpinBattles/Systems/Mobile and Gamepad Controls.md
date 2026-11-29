---
tags: [system, client, input]
updated: 2026-11-29
---
# Mobile and Gamepad Controls
Client: `UI/MobileControls` (new), `TuskController` (aim assist and routing), `UI/TuskUI` (cooldown info, gamepad hints), `Cutscenes` (a bigger Skip button on touch).

**Touch** (when the device has touch and no keyboard): a layout around the right thumb that keeps clear of Roblox's jump button and the screen's safe areas, and scales with the screen.
- **M1:** a big button; holding it keeps attacking.
- **1 / 2 / 3:** in an arc around M1, showing the move names and a cooldown shade with a countdown.
- **G:** fills with the ultimate meter and glows when ready.
- **R:** only for characters with a Special.
- **V:** only while holding a Saint's Corpse part.
- **BLOCK** (hold) and **DASH**.
- **T · MENU:** a pill at the top right.

Every button goes through the same code its key does. Roblox's automatic touch buttons for those actions are hidden while this layout is up.

**Aim assist (touch only):** skillshots aim at the nearest enemy within 60 studs in a 35° cone in front of the camera, with line of sight. Otherwise they aim where the camera looks. Gamepad assist exists but is off (`CONFIG.AssistGamepad`).

**Gamepad:** uses the mapping already in `TuskConfig.Keys`:

| Button | Action |
|---|---|
| RB | M1 |
| X / Y / B | Abilities 1 / 2 / 3 |
| D-pad up | Ultimate |
| LT | Block |
| RT | Dash |
| LB | Sneak |
| D-pad down | Menu |
| D-pad right | Corpse move (V) |
| RS | Throw item |
| D-pad left | Horse |
| LS | Special (R) |

When the last input was a gamepad, the HUD's key hints show the gamepad names.
