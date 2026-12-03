---
tags: [system, server, client, quests, npc]
status: built
updated: 2026-12-03
---
# Speedwagon's Quests
Server: `QuestService`. Client: `UI/QuestUI`. Remote: `Quest`. Numbers and lines: `TuskConfig.Quests`. (From the idea [[Quests from the NPCs]].)

**Robert E. O. Speedwagon** stands by the bounty board. Nobody can hurt him. He's stood **on the ground**: the server raycasts down from his spot (ignoring him and the board) and puts the bottom of his boots on the floor. Before 2026-12-03 he was placed from the board's pivot plus 3 studs, so he floated. **When you talk to him he turns to face you** (a smooth 0.3 s turn, on the spot). After 10 s (`TuskConfig.Quests.FaceBackAfter`) with no one else talking to him, he turns back to his spot by the board.
- **His look (Part 1):** a bowler hat with a blade in its brim, the scar across his face, an open brown vest over a striped shirt, a white scarf and boots.
- **The marker over his head** is per player: a gold **!** when he has a quest for you, a green **?** when you can hand one in, and nothing while you're on one or once you've done them all.

**Talking to him (E)** opens his dialogue panel.
- **The panel:** his name plate, what he says (typed out), and the quest's name, goal, reward and number (QUEST 2 OF 7).
- **The buttons:** **ACCEPT**, **TURN IN** or **GOODBYE**. Walking away closes it.
- **The tracker:** top left, **just under the character card and its CHARACTERS tab** (at 12, 146; it used to be centred on the left side and rode up over the card on short screens). It hides while the character list is open. While you're on a quest, it shows the goal, a progress bar and the reward, then "DONE! RETURN TO SPEEDWAGON". Hand it in within 18 studs of him.

## The quests (in order)
| # | Quest | Goal | Reward |
|---|---|---|---|
| 1 | A GENTLEMAN'S WELCOME | Deal 250 damage | $150 |
| 2 | PROVE YOUR RESOLVE | Take down 3 Stand users | $200 |
| 3 | A TRUE GENTLEMAN | Land 3 perfect blocks | $200 |
| 4 | THE BOUNTY HUNTER | Claim a bounty from the board | $300 |
| 5 | SLIPPERY AS A SNAKE | Land 3 perfect dodges | $250 |
| 6 | INTO THE MANSION | Clear a boss raid | $600 |
| 7 | THE SPEEDWAGON FOUNDATION | Deal 3,000 damage | $1,000 |

That's **$2,700** in all. Each quest has its own line from him when he gives it and when you hand it in.

**How progress counts:**
- **The usual counters:** BountyService's job counters (damage, Stand users and players taken down, perfect blocks and dodges, bounties claimed) also call `QuestService.progress`.
- **Raids:** RaidService calls it with "Raids" on a victory.
- **Accepted quests only:** only the quest you've accepted counts, and only its own type.
- **Saved:** your place in the chain is saved with your data (`SpeedwagonQuest`).
- **Adding more:** add entries to `TuskConfig.Quests.Speedwagon.List`.
