---
tags: [system, server, client, social]
status: built
updated: 2026-11-29
---
# Crews
Server: `CrewService`. Client: `UI/CrewUI`. Remote: `Crew`. Numbers: `TuskConfig.Crews`. (The idea was [[Crews]].)

**The button:** **CREW** at the top right, right under POSES (TUSK ACTS is under it). The race card and the phone menu pill moved down to make room.

**Making a crew:**
- **Name and colour:** type a name (3-20 letters, passed through **Roblox's text filter**) and pick one of 8 colours.
- **Leading:** you lead it. Invite anyone in the server (they get an ACCEPT / DECLINE card), up to **4** in a crew.
- **Kicking and leaving:** the leader can kick (X). Anyone can leave, and when the leader leaves, the next member leads.

**What being in a crew does:**
- **Everyone sees it:** **"[CREW NAME]"** in the crew's colour floats over each member's head.
- **No friendly fire:** crewmates can't hurt each other. CombatAdapter refuses a hit between two characters with the same `CrewId`.
- **A shared bounty pot:** when a crewmate claims a bounty (a contract or a price on someone's head), every other crewmate online gets **25%** of it on top ("+$100 · BEN CLAIMED A BOUNTY FOR THE CREW").
- **Crew chat:** a chat box in the crew panel, only for the crew. Each message goes through Roblox's text filter per reader, and messages pop up as a toast when the panel is closed.
- **Saved:** your crew (its id, name, colour, leader and members) is saved with your data (`Crew`). When you come back you're in it again, and crewmates who are online together are back together. If you were kicked while away, you aren't brought back.
