---
tags: [game, searchblox, code, install]
status: built
updated: 2026-12-04
---
# Searchblox Scripts
The 5 scripts that make up [[Searchblox]], where each one goes in Studio, and the server settings. The ModuleScripts must be named **exactly** as below.

| Script | Type | Goes in | What it does |
|---|---|---|---|
| **SearchIndex** | ModuleScript | ReplicatedStorage | The built-in sites, search, instant answers and generated results (about 1,050 lines) |
| **MediaMaker** | ModuleScript | ReplicatedStorage | Makes and plays the videos and the art |
| **MediaApps** | ModuleScript | ReplicatedStorage | The ClipBox, Loopz and Images screens (`MediaApps.init(ctx)`) |
| **SearchServer** | Script | ServerScriptService | Creates the remotes in a `SearchRemotes` folder (Search, GetPage, GetTrending, FilterText, GetPosts, PostVideo, NewPost). Also handles filtering, Wikipedia, trending and posts, and adds a Baseplate and a SpawnLocation if the place has none |
| **SearchClient** | LocalScript | StarterPlayer → StarterPlayerScripts | The whole browser window (about 1,200 lines) |

**Or open `Searchblox.rbxlx`**, which already has everything in place with HTTP requests on. `build.py` makes it from the sources.

**Settings** (`CONFIG` at the top of SearchServer):

| Setting | Value |
|---|---|
| USE_WIKIPEDIA | true (false = built-in sites only) |
| MAX_QUERY_LENGTH | 100 |
| SEARCH_COOLDOWN | 1 s per player |
| PAGE_COOLDOWN | 0.5 s per player |
| MAX_RESULTS / MAX_WIKI_RESULTS | 10 / 6 |
| MAX_PAGE_LENGTH | 5000 |
| CACHE_SECONDS | 600 |
| TRENDING_COUNT | 6 |
| BLOCKED_WORDS | 17 words |

GetPosts returns the newest 50 Loopz posts.

**Start-up safety (latest version):**
- If MediaMaker is missing or broken, SearchServer still starts search; only Loopz posting is turned off.
- SearchClient waits at most about 5 s for the media modules. If they're missing, it hides the ClipBox and Loopz buttons, and the window always appears within about 10 s.
- Look in **View → Output** for yellow `[Searchblox]` warnings.
