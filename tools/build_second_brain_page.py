"""Builds the Second Brain web page from the Obsidian vault (obsidian/SpinBattles).

Output: second_brain_page/
  index.html   the page (Home note inlined so it shows at once)
  notes.json   every note rendered to HTML (fetched by the page)
  assets/      the vault's preview images
Run from the repo root:  python3 tools/build_second_brain_page.py
Needs the 'markdown' package (pip install markdown).
"""
import html, json, os, re, shutil, string

import markdown

VAULT = "obsidian/SpinBattles"
OUT = "second_brain_page"
ORDER = ["Home", "Project", "Install", "Characters", "Systems", "World", "Assets", "Log", "Code"]


def slug(title):
    s = re.sub(r"[^A-Za-z0-9]+", "-", title).strip("-").lower()
    return s or "note"


def read_notes():
    notes = []
    for dp, _, fs in os.walk(VAULT):
        for f in sorted(fs):
            if not f.endswith(".md"):
                continue
            path = os.path.join(dp, f)
            rel = os.path.relpath(path, VAULT)
            parts = rel.split(os.sep)
            folder = "Home" if len(parts) == 1 else parts[0]
            sub = parts[1] if len(parts) > 2 else ""
            notes.append({"path": path, "title": f[:-3], "folder": folder, "sub": sub, "raw": open(path, encoding="utf-8").read()})
    return notes


def frontmatter(raw):
    meta = {}
    if raw.startswith("---"):
        end = raw.find("\n---", 3)
        if end != -1:
            for line in raw[3:end].strip().splitlines():
                if ":" in line:
                    k, v = line.split(":", 1)
                    meta[k.strip()] = v.strip()
            raw = raw[end + 4:]
    return meta, raw.lstrip("\n")

# ---------------------------------------------------------------------------
# The dashboard (the page's start view): the roster by Part, systems, the
# world, and the latest Decision Log entries. Read from the vault and from
# the act registry (src/shared/TuskActRegistry.lua) for names and colours.
# ---------------------------------------------------------------------------
REGISTRY = "src/shared/TuskActRegistry.lua"
PART_NAMES = {
    7: ("Part 7", "Steel Ball Run"), 8: ("Part 8", "JoJolion"), 9: ("Part 9", "The JOJOLands"),
    3: ("Part 3", "Stardust Crusaders"), 4: ("Part 4", "Diamond is Unbreakable"),
    5: ("Part 5", "Golden Wind"), 6: ("Part 6", "Stone Ocean"),
}
PART_ORDER = [7, 8, 9, 3, 4, 5, 6]
# Which vault note is each playable character (registry Character -> note title).
CHAR_NOTE = {
    "Johnny": "Johnny Joestar", "Gyro": "Gyro Zeppeli", "Diego": "Diego Brando", "PorkPie": "Pork Pie Hat Kid",
    "Sandman": "Sandman", "MountainTim": "Mountain Tim", "HotPants": "Hot Pants", "Blackmore": "Blackmore",
    "Axl": "Axl RO", "Valentine": "Funny Valentine", "DiegoAU": "Diego Brando (AU)", "Josuke": "Josuke Higashikata (8)",
    "Tooru": "Tooru", "Jodio": "Jodio Joestar", "JohnRod": "John Rod", "Ringo": "Ringo Roadagain",
    "Jotaro": "Jotaro Kujo", "Dio": "DIO", "Joseph": "Joseph Joestar", "Polnareff": "Jean Pierre Polnareff",
    "Josuke4": "Josuke Higashikata (4)", "Kira": "Yoshikage Kira", "Okuyasu": "Okuyasu Nijimura",
    "Rohan": "Rohan Kishibe", "Giorno": "Giorno Giovanna", "Diavolo": "Diavolo", "Jolyne": "Jolyne Cujoh",
    "WeatherReport": "Weather Report", "Pucci": "Enrico Pucci",
}
PART_OVERRIDE = {"JohnRod": 9}


def esc(s):
    return html.escape(str(s), quote=True)


def read_registry():
    acts, start = {}, {}
    if not os.path.exists(REGISTRY):
        return acts, start
    src = open(REGISTRY, encoding="utf-8").read()
    for m in re.finditer(r"\n\t\[(\d+)\] = \{(.*?)\n\t\},", src, re.S):
        body = m.group(2)

        def field(name):
            f = re.search(r"\b" + name + r' = "([^"]*)"', body)
            return f.group(1) if f else ""

        rgb = re.findall(r"fromRGB\((\d+),\s*(\d+),\s*(\d+)\)", body.split("Theme", 1)[1] if "Theme" in body else "")
        cols = ["#%02x%02x%02x" % tuple(int(v) for v in c) for c in rgb[:2]]
        acts[int(m.group(1))] = {
            "act": int(m.group(1)), "name": field("Name"), "character": field("Character") or "Johnny",
            "tagline": field("Tagline"), "colors": cols or ["#8a7fb0", "#d9b13b"],
            "implemented": "Implemented = true" in body,
        }
    sm = re.search(r"StartAct = \{([^}]*)\}", src)
    if sm:
        for k, v in re.findall(r"(\w+) = (\d+)", sm.group(1)):
            start[k] = int(v)
    return acts, start


def nice_case(name):
    """THE WORLD OVER HEAVEN -> The World Over Heaven; C-MOON -> C-Moon; MADE IN HEAVEN -> Made in Heaven."""
    if not name.isupper():
        return name
    small = {"in", "of", "the", "a", "and", "to", "on"}
    out = []
    for i, w in enumerate(name.lower().split(" ")):
        if i and w in small:
            out.append(w)
        else:
            out.append("-".join(p[:1].upper() + p[1:] for p in w.split("-")))
    return " ".join(out)


def first_image(raw):
    m = re.search(r"!\[\[([^\]|]+?\.(?:png|jpg|jpeg|gif))", raw)
    return m.group(1) if m else ""


def build_dashboard(notes, data):
    acts, start = read_registry()
    # (code notes share titles with characters: prefer the non-code note)
    ranked = sorted(notes, key=lambda n: n["folder"] != "Code", reverse=False)
    by_title = {n["title"]: n for n in ranked}
    by_title_l = {n["title"].lower(): n for n in ranked}
    note_theme = {}
    groups = {}
    roster_count = 0
    for who, base in start.items():
        info = acts.get(base)
        note = by_title.get(CHAR_NOTE.get(who, ""))
        if not info or not note:
            continue
        pm = re.search(r"Part (\d)", note["raw"])
        part = PART_OVERRIDE.get(who) or (int(pm.group(1)) if pm else 7)
        forms = [a for a in sorted(acts.values(), key=lambda a: a["act"]) if a["character"] == who and a["act"] != base and a["implemented"]]
        note_theme[note["id"]] = info["colors"]
        for f in forms:
            fn = by_title_l.get(f["name"].lower())
            if fn:
                note_theme.setdefault(fn["id"], f["colors"])
        groups.setdefault(part, []).append((base, who, info, note, forms))
        roster_count += 1

    def form_chip(f):
        fn = by_title_l.get(f["name"].lower())
        dot = '<i style="background:%s"></i>' % esc(f["colors"][0])
        label = esc(nice_case(f["name"]))
        if fn:
            return '<a class="form" href="#%s">%s%s</a>' % (fn["id"], dot, label)
        return '<span class="form">%s%s</span>' % (dot, label)

    out = []
    total_acts = len([a for a in acts.values() if a["implemented"]])
    code_notes = len([d for d in data if d["folder"] == "Code"])
    updated = max((d["updated"] for d in data if d["updated"]), default="")
    out.append('<section class="hero"><div class="hero-in">')
    out.append('<div class="menace" aria-hidden="true">ゴ<span>ゴ</span>ゴ</div>')
    out.append('<p class="kicker">Roblox battlegrounds · the project\'s memory</p>')
    out.append('<h1 class="mast">Spin<br>Battlegrounds</h1>')
    out.append('<p class="lede">Every character, Stand, system and script in the game, and every decision that shaped them. Read it before a session; update it after.</p>')
    out.append('<dl class="stats"><div><dt>Characters</dt><dd>%d</dd></div><div><dt>Stands &amp; forms</dt><dd>%d</dd></div><div><dt>Scripts</dt><dd>%d</dd></div><div><dt>Notes</dt><dd>%d</dd></div><div><dt>Last update</dt><dd class="date">%s</dd></div></dl>' % (roster_count, total_acts, code_notes, len(data), esc(updated)))
    quick = [("Quick Install", "One file installs everything"), ("Where To Put Code", "Every script and where it lives"),
             ("Decision Log", "Why things are the way they are"), ("Known Issues", "What's still broken"),
             ("Test Checklist", "What to try in Studio"), ("Roadmap", "What comes next")]
    out.append('<nav class="quick" aria-label="Start here">')
    for title, sub in quick:
        n = by_title.get(title)
        if n:
            out.append('<a href="#%s"><b>%s</b><span>%s</span></a>' % (n["id"], esc(title), esc(sub)))
    out.append('</nav></div></section>')

    out.append('<div class="dash-body">')
    out.append('<section class="block"><header class="block-head"><h2>Roster</h2><p>Grouped by Part. The coloured dots are each Stand\'s theme colours in game; arrows lead to the forms it can become.</p></header>')
    for part in PART_ORDER:
        if part not in groups:
            continue
        num, name = PART_NAMES[part]
        items = sorted(groups[part], key=lambda x: x[0])
        out.append('<div class="part"><h3><span class="pnum">%s</span>%s<span class="pcount">%d</span></h3><div class="cards">' % (esc(num), esc(name), len(items)))
        for base, who, info, note, forms in items:
            img = first_image(note["raw"])
            c1, c2 = (info["colors"] + info["colors"])[:2]
            out.append('<article class="card" style="--c1:%s;--c2:%s">' % (esc(c1), esc(c2)))
            out.append('<a class="card-link" href="#%s" aria-label="%s"></a>' % (note["id"], esc(note["title"])))
            if img:
                out.append('<div class="shot"><img src="assets/%s" alt="" loading="lazy"></div>' % esc(img.replace(" ", "%20")))
            else:
                out.append('<div class="shot none"><span>%s</span></div>' % esc(info["name"][:1]))
            stand = nice_case(info["name"])
            out.append('<div class="card-body"><div class="act"><i style="background:var(--c1)"></i><i style="background:var(--c2)"></i>Act %d</div>' % base)
            out.append('<h4>%s</h4><p class="stand">%s</p>' % (esc(note["title"]), esc(stand)))
            if info["tagline"]:
                out.append('<p class="tag">%s</p>' % esc(info["tagline"]))
            if forms:
                out.append('<div class="forms">' + "".join(form_chip(f) for f in forms) + '</div>')
            out.append('</div></article>')
        out.append('</div></div>')
    out.append('</section>')

    def link_list(folder, heading, blurb):
        items = [n for n in notes if n["folder"] == folder]
        items.sort(key=lambda n: n["title"].lower())
        s = ['<section class="block"><header class="block-head"><h2>%s</h2><p>%s</p></header><div class="links">' % (heading, blurb)]
        for n in items:
            meta, _ = frontmatter(n["raw"])
            s.append('<a href="#%s"><b>%s</b><span>Updated %s</span></a>' % (n["id"], esc(n["title"]), esc(meta.get("updated", "") or "–")))
        s.append('</div></section>')
        return "".join(s)

    # Latest decisions.
    log = by_title.get("Decision Log")
    if log:
        entries = re.findall(r"^## (\d{4}-\d\d-\d\d): (.+)\n((?:(?!^## ).*\n?)*)", log["raw"], re.M)
        out.append('<section class="block"><header class="block-head"><h2>Latest decisions</h2><p>The newest entries from the <a href="#%s">Decision Log</a>.</p></header><ol class="log">' % log["id"])
        for date, title, body in reversed(entries[-6:]):
            first = re.search(r"^- (.+)$", body, re.M)
            line = re.sub(r"[*`]", "", first.group(1)) if first else ""
            line = re.sub(r"\[\[([^\]|]+)(?:\|([^\]]+))?\]\]", lambda m: m.group(2) or m.group(1), line)
            if len(line) > 220:
                line = line[:219].rsplit(" ", 1)[0] + "…"
            out.append('<li><time>%s</time><div><b>%s</b><p>%s</p></div></li>' % (esc(date), esc(title), esc(line)))
        out.append('</ol></section>')
    out.append('<div class="two">')
    out.append(link_list("Systems", "Systems", "How the game works under the fights."))
    out.append(link_list("World", "World", "The map and what lives on it."))
    out.append('</div>')
    out.append('</div>')
    return "".join(out), note_theme



def main():
    notes = read_notes()
    by_title = {}
    for n in notes:
        n["id"] = slug(n["title"])
        by_title[n["title"].lower()] = n
    # Unique ids.
    seen = {}
    for n in notes:
        if n["id"] in seen:
            n["id"] = n["id"] + "-" + slug(n["folder"])
        seen[n["id"]] = True

    md = markdown.Markdown(extensions=["tables", "fenced_code", "sane_lists", "nl2br"])
    links_in = {n["id"]: set() for n in notes}

    for n in notes:
        meta, body = frontmatter(n["raw"])
        n["updated"] = meta.get("updated", "")
        n["tags"] = meta.get("tags", "").strip("[]")
        # Drop a leading "# Title" (the page shows its own).
        body = re.sub(r"\A# .*\n", "", body)
        def convert(body):
            # Image embeds ![[file.png]].
            body = re.sub(r"!\[\[([^\]|]+?\.(?:png|jpg|jpeg|gif))(?:\|[^\]]*)?\]\]", lambda m: '<img class="shot" alt="%s" src="assets/%s" loading="lazy">' % (html.escape(m.group(1)), m.group(1).replace(" ", "%20")), body)

            def wiki(m):
                target, alias = m.group(1), m.group(2)
                t = by_title.get(target.strip().lower())
                label = html.escape(alias or target)
                if t:
                    links_in[t["id"]].add(n["id"])
                    return '<a class="wl" href="#%s">%s</a>' % (t["id"], label)
                return '<span class="wl missing">%s</span>' % label

            body = re.sub(r"\[\[([^\]|#]+)(?:#[^\]|]*)?(?:\|([^\]]+))?\]\]", wiki, body)
            # Task boxes.
            body = re.sub(r"^(\s*)- \[ \] ", r"\1- ☐ ", body, flags=re.M)
            body = re.sub(r"^(\s*)- \[x\] ", r"\1- ☑ ", body, flags=re.M | re.I)
            return body

        # A list straight after a paragraph line needs a blank line for Python-Markdown.
        chunks = re.split(r"(```.*?```)", body, flags=re.S)
        for i in range(0, len(chunks), 2):
            chunks[i] = re.sub(r"^((?![ \t]*(?:[-*+]|\d+\.)[ \t])[ \t]*\S[^\n]*)\n(?=[ \t]*(?:[-*+]|\d+\.)[ \t])", r"\1\n\n", chunks[i], flags=re.M)
        body = "".join(chunks)
        # Only convert links outside code (Lua's --[[ ]] comments look like links).
        pieces = re.split(r"(```.*?```|`[^`\n]*`)", body, flags=re.S)
        for i in range(0, len(pieces), 2):
            pieces[i] = convert(pieces[i])
        body = "".join(pieces)
        md.reset()
        n["html"] = md.convert(body)
        n["text"] = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", n["html"])).lower()[:4000]

    for n in notes:
        n["from"] = sorted(links_in[n["id"]])

    folder_rank = {f: i for i, f in enumerate(ORDER)}
    notes.sort(key=lambda n: (folder_rank.get(n["folder"], 99), n["sub"], n["title"].lower()))
    data = [{k: n[k] for k in ("id", "title", "folder", "sub", "updated", "tags", "html", "text", "from")} for n in notes]

    if os.path.isdir(OUT):
        shutil.rmtree(OUT)
    os.makedirs(os.path.join(OUT, "assets"))
    for f in os.listdir(os.path.join(VAULT, "Assets")):
        if f.lower().endswith((".png", ".jpg", ".jpeg", ".gif")):
            shutil.copy(os.path.join(VAULT, "Assets", f), os.path.join(OUT, "assets", f))
    with open(os.path.join(OUT, "notes.json"), "w", encoding="utf-8") as fh:
        fh.write("[\n" + ",\n".join(json.dumps(d, ensure_ascii=False) for d in data) + "\n]\n")

    home = next(d for d in data if d["folder"] == "Home")
    nav = [{k: d[k] for k in ("id", "title", "folder", "sub")} for d in data]
    dash_html, note_theme = build_dashboard(notes, data)
    page = open("tools/second_brain_page_template.html", encoding="utf-8").read()
    page = page.replace("__NAV__", json.dumps(nav, ensure_ascii=False))
    page = page.replace("__NOTE_THEME__", json.dumps(note_theme))
    page = page.replace("__HOME_ID__", home["id"])
    page = page.replace("__COUNT__", str(len(data)))
    page = page.replace("__DASH_HTML__", dash_html)
    with open(os.path.join(OUT, "index.html"), "w", encoding="utf-8") as fh:
        fh.write(page)
    print(len(data), "notes;", len(os.listdir(os.path.join(OUT, "assets"))), "images")


if __name__ == "__main__":
    main()
