---
tags: [game, searchblox, overview]
status: in progress
updated: 2026-12-04
---
# Searchblox
**Another game of mine, separate from Spin Battlegrounds:** a web browser and search engine *inside* Roblox. It's "basically Google in Roblox", but with its own name and look (no Google branding).

Players open a browser window with a colourful **Searchblox** logo, a search bar, **Searchblox Search** and **I'm Feeling Lucky** buttons, back and home buttons and an address bar (`searchblox.com/...`). A search gives a results page drawn from three places:
- a small built-in "mini web" of made-up sites;
- real **Wikipedia** articles;
- generated results.

Clicking a result opens the page in the game. The **X** closes the browser so you can walk around, and the **🔍** button opens it again. It also has an **Images** tab and two original video apps: **ClipBox** (long videos) and **Loopz** (vertical shorts).

| | |
|---|---|
| **Built in** | the Claude Code session "Roblox Google game", 2026-12-04 (01:13 to 01:57 UTC) |
| **Scripts** | 5 (see [[Searchblox Scripts]]) |
| **Place file** | `Searchblox.rbxlx` (has everything already in place, with HTTP requests on) |
| **Status** | not tested in Studio yet; the "UI is gone" bug is still open |

**Pages:**
- [[Searchblox Features]]: everything it does.
- [[Searchblox Scripts]]: the 5 scripts, where they go, and the settings.
- [[Searchblox Timeline]]: every request, what was done, and what's still open.

**Needs:** Game Settings → Security → **Allow HTTP Requests** for the Wikipedia results (save the game to Roblox first). Without it, search still works, using only the built-in and generated results.

**Where the code lives:** only in that session's container, at `/home/user/searchblox/` (`src/` holds the five scripts, plus `build.py`, `default.project.json` for Rojo, and a README). The files were sent straight to the user. It isn't in a git repo and hasn't been pushed anywhere. **To keep it safe, put it in a GitHub repo.**
