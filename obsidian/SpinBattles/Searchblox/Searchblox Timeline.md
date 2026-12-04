---
tags: [game, searchblox, log]
status: in progress
updated: 2026-12-04
---
# Searchblox Timeline
How [[Searchblox]] was built, request by request, and what's still open. Everything below happened on 2026-12-04; times are UTC.

| Time | The ask | What was done |
|---|---|---|
| 01:13 | "Make a Roblox game that is basically Google" | The whole first version: the place file, a README and every feature above |
| 01:20 | Where do I put the code? | How to open the .rbxlx or add the scripts, and how to turn on HTTP |
| 01:22 | An HTTP error; make it full screen | getJson can cope with HTTP being off; the window went full screen |
| 01:24 to 01:28 | The full SearchServer, the same error again | Checks whether HTTP is on before using it; both scripts sent in full |
| 01:28 | "The UI is gone" | Asked for a screenshot of Output |
| 01:30 | Make it smaller, like at the start | Back to a window |
| 01:32 | Fix SearchServer | A stricter HTTP check |
| 01:34 | Better look, "1 million variants", a Krillion game | New results page, generated results, number facts. The Krillion site was blocked |
| 01:35 | Images, a YouTube and a TikTok | Images tab, ClipBox, Loopz, MediaMaker and MediaApps |
| 01:56 | "The UI is gone again" | SearchClient no longer waits forever for the media modules |
| 01:57 | "The UI is still gone" | SearchServer starts even if MediaMaker fails; the window always appears |

## Still open
- [ ] **Test it in Roblox Studio.** Nothing has been tested there yet; the code was only checked by hand.
- [ ] **The "UI is gone" bug:** replace SearchServer and SearchClient, open **View → Output**, press Play, and send a screenshot of the `[Searchblox]` warnings (or of the Explorer if the window still doesn't appear).
- [ ] **The Krillion-style game:** describe how it plays.
- [ ] **Loopz posts aren't saved:** they disappear when the server closes.
- [ ] **Back up the code:** put `/home/user/searchblox/` in a GitHub repo.
