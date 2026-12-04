---
tags: [game, searchblox, features]
status: built
updated: 2026-12-04
---
# Searchblox Features
Everything [[Searchblox]] does: search and instant answers, Wikipedia, trending, text filtering, the Images tab, and the ClipBox and Loopz video apps.

**Search and results**
- Each result shows a round favicon, the site name, the URL, the title and a snippet, under "About N results".
- Tabs: **All, Images, Videos, News, Games**.
- Also on the page: "People also ask" questions and related-search chips you can click.
- **Built-in sites** (`SearchIndex`): about 14 made-up sites (weather, jokes, Luau scripting, obby tips, pizza and recipes, cats, dogs, space, dinosaurs, news, maths, the internet, games, help).
- **Wikipedia results:** real articles, fetched with HttpService and opened in the game. They're skipped if HTTP is off.
- **Generated results** ("1 million variants"): about 10 results built from templates for any search. The same search always gives the same results, with a big made-up result count.
- **Instant answers:** a calculator (`(5+3)^2`), number facts (the number in words, prime or not, factors, binary, hex, Roman numerals), coin flip, dice, random number, time and date, jokes, and how many players are in the server.
- **Trending:** what's being searched on the server. Searches are filtered before anyone else sees them.

**Safety**
- Every search, generated page ID, ClipBox search and Loopz caption goes through Roblox's text filter (TextService).
- A **BLOCKED_WORDS** list (17 words) hides any Wikipedia result whose title or snippet contains one of them.

**Images tab**
- Players in the server whose names match the search (search "me" for yourself).
- Roblox catalog images (`AvatarEditorService:SearchCatalog`).
- Generated "AI-style" art.
- Click an image to see it bigger. The All tab also shows a strip of images.

**ClipBox** (its own video app)
- A grid of videos with search.
- The player has play/pause, a seek bar, likes, subscribe, "Up next" and comments.
- The videos are animated GUI scenes, not real videos. Video results open here.

**Loopz** (its own shorts app)
- **For You:** an endless feed of generated shorts. Scroll with the mouse wheel or the arrow keys.
- **Server:** shorts made by players. **+ Create** lets you pick a character emoji, a background and an animation, then write a caption (up to 60 characters, filtered) and post it to everyone in the server.
- There's a wait between posts. The last reply said 15 s, an earlier plan said 10 s, so check `SearchServer`. Posts only last while the server runs.

**MediaMaker** is the engine that makes and animates the videos and art (it runs on RenderStepped).

**Asked for but not built:** a game based on krillion.io. That site couldn't be reached from the session, so the user was asked to describe how it plays.
