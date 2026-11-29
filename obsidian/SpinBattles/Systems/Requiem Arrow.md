---
tags: [system, server, client, requiem]
updated: 2026-11-29
---
# The Requiem Arrow
Server: `ArrowService`. Client: `RequiemClient`. Numbers: `TuskConfig.RequiemArrow`.
- **Spawning:** every **5 minutes** (the first one 1 minute after the server starts), an arrow turns up at a random spot in the desert, up to 360 studs from the map's centre.
  - It always lands on open, low ground: never on the mountains (over `MaxHeight`), in water, or on a roof.
  - An arrow nobody has taken vanishes when the next one turns up somewhere else.
- **Not marked:** it's an ordinary arrow stuck in the sand at a slant (wooden shaft, gold head with a scarab, white fletching). It has no glow, light, beam, particles, highlight or map marker. The only way to find it is to look.
- **Everyone is told:** a wooden sign drops in at the top of the screen ("A REQUIEM ARROW HAS APPEARED · SOMEWHERE IN THE DESERT · IT'S ON THE BOUNTY BOARD"), with a letterboxed title card. Everyone also hears who takes it, and when an untaken one vanishes.
- **Taking it:** hold E for 1.5 s next to it (the prompt only shows up close).
  - **Playing Polnareff (Silver Chariot):** a cutscene (about 8.2 s, skippable, toggle `TuskConfig.Cutscenes.ChariotRequiem`):
    1. Wide: Polnareff and Silver Chariot as the daylight fades.
    2. Close on Silver Chariot's chest: the arrow strikes ("ズキュゥゥン").
    3. Its silver armour shatters off it and a whirl of black shadow rises, with violet lightning, as night really falls on your screen.
    4. The camera tilts up Chariot Requiem from its boots to its hat while pale souls slip loose ("THE STAND HAS GONE BEYOND ITSELF").
    5. Requiem towers over Polnareff, collapsed on his knees.

    It's **SILVER CHARIOT REQUIEM** (Act 24) until he goes down. Dying sends him back to Act 23. Anyone else near sees the shadow rise and darkness pulse out.
  - **Playing Giorno (Gold Experience):** a cutscene: the arrow streaks into Gold Experience, a pillar of gold and violet light swallows it, Giorno and Requiem in profile against a cosmic sky ("WHAT YOU ARE SEEING IS CERTAINLY THE TRUTH."), then Requiem towers over him. It's **GOLD EXPERIENCE REQUIEM** (Act 31) until he goes down; everyone else near sees the pillar of light. See [[Giorno Giovanna]].
  - **Anyone else** (or Requiem Polnareff picking up another): **THE ARROW'S BLESSING** for 90 s. You hit 20% harder, take 20% less, move 15% faster and charge your ultimate 50% faster. A gold glint round you shows it (everyone can see).
- **Bounty board:** while an arrow is out, the board has a **FIND IT** poster ("LOCATION UNKNOWN", $250). Accept it, and the tracker says only "SOMEWHERE IN THE DESERT", with no distance and no marker. You're paid the moment you take the arrow; anyone else holding the contract loses it ("X took the Requiem Arrow").
- **Announced as a bounty:** when an arrow turns up, everyone gets a banner: "NEW BOUNTY: THE REQUIEM ARROW · $X · CHECK THE BOARD". If it vanishes untaken, anyone hunting it loses the contract.
- **Post your own bounty on it:** in the board's POST tab, the arrow is a target ("ARROW · OUT NOW", or "ARROW · NEXT ONE" while none is out). Posted Cash adds to its poster's reward and is paid (Pinkerton Badge applies) to **whoever takes the arrow**, contract or not. It carries over to the next arrow if one vanishes; it's never refunded. Same min, max and cap as other posts (`TuskConfig.Bounty.Post`).
- Blessing hooks: `ArrowBlessUntil`, `ArrowDamage` and `ArrowResist` (in CombatAdapter.dealHit), `ArrowUltGain` (in TuskService.addUlt), and the `ArrowBlessing` move modifier.

- **Purple flash:** when an arrow turns up, a purple Highlight shows it through walls for `HighlightTime` (5) seconds, fading over the last second. After that it's unmarked.
- **Starting Cash:** players start with `Bounty.StartingCash` (250), so they can post straight away. `StudioCash` (now 0) can give extra Cash when testing in Studio. Pressing POST without enough Cash, or without picking a target, now shows a banner saying why.

- **Look (2026-11-26):** like the Stand Arrows in the series. It has an ornate gold leaf-shaped head with barbs and a ridge, with the tip just in the sand. A gold scarab sits at its base (wing cases, legs, a violet gem). The shaft is dark wood with gold bands and a bound grip, topped by three striped feathers, with a little mound of sand and pebbles round it. Nothing glows. ![[requiem_arrow_preview.png]]
- **Kira** (added 2026-11-29): the arrow turns Killer Queen into [[Killer Queen Bites the Dust|KILLER QUEEN: BITES THE DUST]] (Act 40) after a 7 s cutscene (`REQUIEM_OF.Kira`: Delay 6.8, Protect 7).
