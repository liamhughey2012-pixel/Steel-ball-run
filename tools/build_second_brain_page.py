"""Builds the Second Brain web page from the Obsidian vault (obsidian/SpinBattles).

Output: second_brain_page/
  index.html   the page (Home note inlined so it shows at once)
  notes.json   every note rendered to HTML (fetched by the page)
  assets/      the vault's preview images
Run from the repo root:  python3 tools/build_second_brain_page.py
Needs the 'markdown' package (pip install markdown).
"""
import html, json, os, re, shutil, string, subprocess

import markdown

VAULT = "obsidian/SpinBattles"
OUT = "second_brain_page"
ORDER = ["Home", "Project", "Install", "Characters", "Ideas", "Systems", "World", "Assets", "Log", "Searchblox", "Code"]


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
    5: ("Part 5", "Golden Wind"), 6: ("Part 6", "Stone Ocean"), 2: ("Part 2", "Battle Tendency"),
}
PART_ORDER = [7, 8, 9, 2, 3, 4, 5, 6]
# Which vault note is each playable character (registry Character -> note title).
CHAR_NOTE = {
    "Johnny": "Johnny Joestar", "Gyro": "Gyro Zeppeli", "Diego": "Diego Brando", "PorkPie": "Pork Pie Hat Kid",
    "Sandman": "Sandman", "MountainTim": "Mountain Tim", "HotPants": "Hot Pants", "Blackmore": "Blackmore",
    "Axl": "Axl RO", "Valentine": "Funny Valentine", "DiegoAU": "Diego Brando (AU)", "Josuke": "Josuke Higashikata (8)",
    "Tooru": "Tooru", "Jodio": "Jodio Joestar", "JohnRod": "John Rod", "Ringo": "Ringo Roadagain",
    "Jotaro": "Jotaro Kujo", "Dio": "DIO", "Joseph": "Joseph Joestar", "Polnareff": "Jean Pierre Polnareff",
    "Josuke4": "Josuke Higashikata (4)", "Kira": "Yoshikage Kira", "Okuyasu": "Okuyasu Nijimura",
    "Rohan": "Rohan Kishibe", "Giorno": "Giorno Giovanna", "Diavolo": "Diavolo", "Jolyne": "Jolyne Cujoh",
    "WeatherReport": "Weather Report", "Pucci": "Enrico Pucci", "Kars": "Kars", "YoungJoseph": "Joseph Joestar (Part 2)", "Caesar": "Caesar Antonio Zeppeli", "Yasuho": "Yasuho Hirose", "Ojiro": "Ojiro Sasame", "Dragona": "Dragona Joestar", "Paco": "Paco Laburantes",
}
PART_OVERRIDE = {"JohnRod": 9}


def norm_title(s):
    """Note titles and act names compared without case or punctuation ("Killer Queen: Bites the Dust" = "Killer Queen Bites the Dust")."""
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9 ]", " ", str(s).lower())).strip()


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
            "module": field("Module"), "client": field("ClientModule"),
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


# ---------------------------------------------------------------------------
# Part banners: one themed strip per Part above its roster cards. All art is
# inline SVG (viewBox 640x170, anchored right) over a CSS gradient set by the
# .pb-N class in the template.
# ---------------------------------------------------------------------------
def _stars(n, seed, w=640, h=120, r=(0.6, 1.6), fill="#fff", op=0.8):
    import random
    rnd = random.Random(seed)
    s = []
    for _ in range(n):
        s.append('<circle cx="%.1f" cy="%.1f" r="%.2f" fill="%s" opacity="%.2f"/>' % (rnd.uniform(0, w), rnd.uniform(0, h), rnd.uniform(*r), fill, rnd.uniform(op * 0.4, op)))
    return "".join(s)


PART_ART = {
    7: ('<circle cx="470" cy="118" r="62" fill="#ffd88a" opacity=".55"/><circle cx="470" cy="118" r="40" fill="#ffe7b0" opacity=".8"/>'
        '<path d="M0 170V128l40-6 18-30h70l16 30 60 4 30-22h64l14 26 120 2 24-34h88l20 32 76-2v40z" fill="#7a2f1d" opacity=".55"/>'
        '<path d="M0 170v-22c80-10 160 6 240-2s170-14 250-4 110 8 150 4v24z" fill="#4a1a10" opacity=".75"/>'
        '<path d="M-10 150 C 160 132, 330 160, 650 138" stroke="#fff3d6" stroke-width="2" stroke-dasharray="10 9" fill="none" opacity=".7"/>'
        '<g transform="translate(560 58)" opacity=".9"><path d="M-26 22 A30 30 0 1 1 26 22" fill="none" stroke="#fff3d6" stroke-width="9" stroke-linecap="round"/>'
        '<g fill="#7a2f1d">' + "".join('<circle cx="%.1f" cy="%.1f" r="2.4"/>' % (30 * __import__("math").cos(a), 30 * __import__("math").sin(a)) for a in [3.0, 3.6, 4.2, 4.71, 5.2, 5.8, 6.4]) + '</g></g>'
        '<g transform="translate(395 50)"><circle r="21" fill="#e9eef5"/><path d="M-15-8c9-6 22-3 27 6M-17 4c11-8 26-5 32 4M-12 14c8-4 17-3 22 1" stroke="#7d8796" stroke-width="2.2" fill="none"/>'
        '<circle r="21" fill="none" stroke="#fff" stroke-width="1.5" opacity=".7"/><circle cx="-7" cy="-8" r="5" fill="#fff" opacity=".8"/></g>'),
    8: ('<g opacity=".18" stroke="#fff" stroke-width="10">' + "".join('<line x1="%d" y1="0" x2="%d" y2="170"/>' % (x, x - 60) for x in range(260, 720, 34)) + '</g>'
        '<path d="M300 170c30-18 60-18 90 0s60 18 90 0 60-18 90 0 60 18 90 0v0z" fill="#9db7e0" opacity=".4"/>'
        '<path d="M250 150c30-14 60-14 90 0s60 14 90 0 60-14 90 0 60 14 90 0 60-14 90 0V170H250z" fill="#fff" opacity=".22"/>'
        + "".join('<path transform="translate(%d %d) scale(%.2f)" d="M0-20 5.9-6.2 21-6.2 8.6 2.4 13 17 0 8.3-13 17-8.6 2.4-21-6.2-5.9-6.2z" fill="%s"/>' % (x, y, sc, c)
                  for x, y, sc, c in [(560, 60, 1.9, "#f4d03f"), (470, 40, 1.0, "#fff"), (610, 128, 0.9, "#fff"), (420, 104, 0.7, "#f4d03f")])
        + '<g transform="translate(360 70)" fill="#c7a77c" opacity=".9"><ellipse rx="22" ry="20"/><circle cx="-10" cy="-6" r="4" fill="#9a7a50"/><circle cx="8" cy="4" r="5" fill="#9a7a50"/><circle cx="2" cy="-12" r="3" fill="#9a7a50"/></g>'),
    9: ('<circle cx="500" cy="96" r="54" fill="#ffcf6b" opacity=".85"/>'
        '<path d="M330 170c40-22 80-22 120 0s80 22 120 0 80-22 120 0v0z" fill="#ffa25a" opacity=".5"/>'
        '<path d="M250 170v-26c32-14 64-14 96 0s64 14 96 0 64-14 96 0 64 14 96 0 64-14 96 0v26z" fill="#0b6d73" opacity=".85"/>'
        '<path d="M250 160c32-10 64-10 96 0s64 10 96 0 64-10 96 0 64 10 96 0 64-10 96 0" stroke="#bff3ef" stroke-width="2.5" fill="none" opacity=".8"/>'
        + "".join('<g transform="translate(%d 170) scale(%.2f)"><path d="M0 0c4-40 2-80-8-120" stroke="#0b3b3f" stroke-width="7" fill="none"/>'
                  '<g fill="#0b3b3f" transform="translate(-8 -120)"><path d="M0 0c-20-14-44-12-60 4 22-6 40-2 60-4z"/><path d="M0 0c22-16 48-12 62 6-22-8-42-4-62-6z"/><path d="M0 0c-8-22-28-32-48-30 20 6 34 16 48 30z"/><path d="M0 0c10-22 30-30 50-26-20 4-36 12-50 26z"/><path d="M0 0c-24-2-40 12-46 30 12-16 28-24 46-30z"/></g></g>' % (x, sc)
                  for x, sc in [(400, 1.0), (590, 0.82), (628, 0.6)])),
    3: (_stars(40, 3, op=.9)
        + '<circle cx="520" cy="112" r="50" fill="#ffb347" opacity=".85"/><circle cx="520" cy="112" r="72" fill="#ffb347" opacity=".18"/>'
        '<path d="M300 170 405 64 510 170z" fill="#2b2252"/><path d="M405 64 510 170h-40z" fill="#1a1440"/>'
        '<path d="M470 170 545 94 620 170z" fill="#2b2252"/><path d="M545 94 620 170h-28z" fill="#1a1440"/>'
        '<path d="M590 170 630 128 670 170z" fill="#2b2252"/>'
        '<path d="M250 170c60-16 140-20 220-10s130 6 170 0v10z" fill="#c98a3a" opacity=".85"/>'
        '<path d="M405 64l2 2" stroke="#ffd88a" stroke-width="4" stroke-linecap="round"/>'),
    4: ('<g opacity=".95">'
        + "".join('<g transform="translate(%d %d)"><rect width="%d" height="%d" fill="%s"/><path d="M-6 0 %d -%d %d 0z" fill="%s"/>%s</g>' % (
            x, 170 - h, w, h, c, w / 2, w * 0.45, w + 6, r,
            "".join('<rect x="%d" y="%d" width="7" height="9" fill="#fff" opacity=".75"/>' % (wx, wy) for wx in range(7, w - 9, 15) for wy in range(12, h - 14, 20)))
            for x, h, w, c, r in [(300, 70, 52, "#ffd3e2", "#e66a9a"), (360, 96, 46, "#c7f0f4", "#3fa7b8"), (414, 62, 60, "#fff1c4", "#e0a640"),
                                  (482, 108, 50, "#e6dcff", "#8a6ad8"), (540, 80, 56, "#ffd3e2", "#e66a9a"), (604, 58, 50, "#c7f0f4", "#3fa7b8")])
        + '</g>'
        + "".join('<path transform="translate(%d %d) scale(%.2f)" d="M0-18 14 0 0 18-14 0z" fill="%s" stroke="#fff" stroke-width="2"/>' % (x, y, sc, c)
                  for x, y, sc, c in [(330, 34, 1.3, "#7fe3f0"), (450, 26, 0.9, "#ff9ec3"), (580, 30, 1.5, "#b6f3ff"), (628, 76, 0.7, "#ff9ec3")])),
    5: ('<g fill="#fff" opacity=".7">' + "".join('<path d="M%d 170V84a26 26 0 0 1 52 0v86h-8V86a18 18 0 0 0-36 0v84z"/>' % x for x in range(280, 660, 60)) + '</g>'
        '<rect x="270" y="52" width="400" height="10" fill="#fff" opacity=".75"/><rect x="270" y="40" width="400" height="6" fill="#fff" opacity=".55"/>'
        '<g transform="translate(520 92)"><ellipse rx="34" ry="30" fill="#d8323b"/><path d="M0-30V30" stroke="#2a1010" stroke-width="3"/>'
        '<circle cx="-24" cy="-26" r="10" fill="#2a1010"/><circle cx="-14" cy="-4" r="6" fill="#2a1010"/><circle cx="14" cy="-8" r="6" fill="#2a1010"/><circle cx="-16" cy="14" r="5" fill="#2a1010"/><circle cx="16" cy="14" r="5" fill="#2a1010"/>'
        '<ellipse rx="34" ry="30" fill="none" stroke="#f6d36b" stroke-width="5"/></g>'
        + "".join('<path transform="translate(%d %d) scale(%.2f)" d="M0-12 3-3 12 0 3 3 0 12-3 3-12 0-3-3z" fill="#fff8d0"/>' % (x, y, sc) for x, y, sc in [(440, 30, 1.2), (600, 40, 0.9), (380, 120, 0.8), (620, 130, 1.1)])),
    6: (_stars(30, 6, op=.8)
        + '<g stroke="#bff5df" stroke-width="3" opacity=".22">' + "".join('<line x1="%d" y1="0" x2="%d" y2="170"/>' % (x, x) for x in range(300, 660, 22)) + '</g>'
        '<path d="M250 170v-34c30-12 60-12 90 0s60 12 90 0 60-12 90 0 60 12 90 0 60-12 90 0v34z" fill="#0b5a4e" opacity=".85"/>'
        '<path d="M250 150c30-10 60-10 90 0s60 10 90 0 60-10 90 0 60 10 90 0 60-10 90 0" stroke="#c9ffe8" stroke-width="2.5" fill="none" opacity=".75"/>'
        '<g transform="translate(520 70) rotate(-12)"><path d="M0 0C-10-30-46-38-52-14-56 6-24 12 0 0z" fill="#7cf0c1"/><path d="M0 0C10-30 46-38 52-14 56 6 24 12 0 0z" fill="#7cf0c1"/>'
        '<path d="M0 0C-8 18-34 30-40 16-44 4-20 0 0 0z" fill="#3fd39a"/><path d="M0 0C8 18 34 30 40 16 44 4 20 0 0 0z" fill="#3fd39a"/>'
        '<path d="M0-14V22" stroke="#0b3b33" stroke-width="4" stroke-linecap="round"/><path d="M0-14-8-28M0-14 8-28" stroke="#0b3b33" stroke-width="2"/></g>'),
}
PART_ART[2] = (
    '<path d="M260 170 330 92 380 120 440 60 500 104 560 70 640 120V170z" fill="#e8eef6" opacity=".35"/>'
    '<path d="M300 170 360 112 410 136 470 90 530 126 600 100 660 140V170z" fill="#cfd8e6" opacity=".45"/>'
    '<g fill="#efe6d2" opacity=".92"><rect x="360" y="58" width="250" height="12"/><path d="M350 58h270l-135-30z"/>'
    + "".join('<rect x="%d" y="70" width="18" height="86" rx="2"/>' % x for x in range(372, 612, 44))
    + '<rect x="350" y="154" width="270" height="10"/></g>'
    '<g fill="#bfae8e" opacity=".55">' + "".join('<rect x="%d" y="70" width="3" height="86"/>' % (x + 7) for x in range(372, 612, 44)) + '</g>'
    '<g transform="translate(485 112)"><path d="M0-22 14-6 8 18H-8L-14-6z" fill="#d61f2c"/><path d="M0-22 14-6 0 0z" fill="#ff6b6b" opacity=".8"/>'
    '<circle r="34" fill="#ff3b3b" opacity=".18"/></g>'
    '<g stroke="#fff3c2" stroke-width="2" opacity=".55">' + "".join('<line x1="485" y1="112" x2="%d" y2="%d"/>' % (485 + int(70 * __import__("math").cos(a)), 112 + int(70 * __import__("math").sin(a))) for a in [3.6, 4.1, 4.7, 5.3, 5.8]) + '</g>')
PART_LINE = {
    2: "The Pillar Men awaken · Rome to the Swiss Alps, 1938",
    7: "San Diego to New York · 6,000 km on horseback",
    8: "Morioh · the wall eyes and the Rokakaka",
    9: "Hawaii · a crew, a mountain, a fortune",
    3: "Tokyo to Cairo · fifty days to save a life",
    4: "Morioh, 1999 · a quiet town with a killer",
    5: "Naples · a dream to take the city",
    6: "Green Dolphin Street Prison · Florida, 2011",
}


def part_banner(part, num, name, count):
    art = PART_ART.get(part, _stars(50, part))
    return ('<div class="pbanner pb-%d"><svg class="pb-art" viewBox="0 0 640 170" preserveAspectRatio="xMaxYMax slice" aria-hidden="true">%s</svg>'
            '<div class="pb-text"><div class="pb-pills"><span class="pb-num">%s</span><span class="pb-count">%d fighter%s</span></div><h3>%s</h3><p>%s</p></div></div>') % (
                part, art, esc(num), count, "" if count == 1 else "s", esc(name), esc(PART_LINE.get(part, "")))


def build_dashboard(notes, data):
    acts, start = read_registry()
    # (code notes share titles with characters: prefer the non-code note)
    ranked = sorted(notes, key=lambda n: n["folder"] != "Code", reverse=False)
    by_title = {n["title"]: n for n in ranked}
    by_title_l = {norm_title(n["title"]): n for n in ranked}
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
            fn = by_title_l.get(norm_title(f["name"]))
            if fn:
                note_theme.setdefault(fn["id"], f["colors"])
        groups.setdefault(part, []).append((base, who, info, note, forms))
        roster_count += 1

    def form_chip(f):
        fn = by_title_l.get(norm_title(f["name"]))
        dot = '<i style="background:%s"></i>' % esc(f["colors"][0])
        label = esc(nice_case(f["name"]))
        if fn:
            return '<a class="form" href="#%s">%s%s</a>' % (fn["id"], dot, label)
        return '<span class="form">%s%s</span>' % (dot, label)

    out = []
    total_acts = len([a for a in acts.values() if a["implemented"]])
    code_notes = len([d for d in data if d["folder"] == "Code"])
    updated = max((d["updated"] for d in data if d["updated"]), default="")
    # Spotlight: the newest implemented form/character with a note.
    spot = None
    for a in sorted(acts.values(), key=lambda a: -a["act"]):
        n = by_title_l.get(norm_title(a["name"])) or by_title.get(CHAR_NOTE.get(a["character"], ""))
        if a["implemented"] and n and first_image(n["raw"]):
            spot = (a, n)
            break
    ticker = [nice_case(a["name"]) for a in sorted(acts.values(), key=lambda a: a["act"]) if a["implemented"]]
    out.append('<section class="hero">')
    out.append('<div class="hero-bg" aria-hidden="true"><div class="hl hl-sun"></div><div class="hl hl-rays"></div><div class="hl hl-floor"></div>'
               '<div class="hl hl-dust"></div><div class="menace">ゴ<span>ゴ</span>ゴ</div></div>')
    out.append('<div class="hero-in"><div class="hero-copy">')
    out.append('<p class="kicker"><span class="pip"></span>Roblox battlegrounds · the project\'s memory</p>')
    out.append('<h1 class="mast"><span class="m1">Spin</span><span class="m2">Battle<span class="out">grounds</span></span></h1>')
    out.append('<p class="lede">Every character, Stand, system and script in the game, and every decision that shaped them. Read it before a session; update it after.</p>')
    out.append('<div class="ctas"><button type="button" class="cta" data-scroll="roster">Browse the roster <span aria-hidden="true">→</span></button>')
    qi = by_title.get("Quick Install")
    if qi:
        out.append('<a class="cta ghost" href="#%s">Quick install</a>' % qi["id"])
    out.append('</div></div>')
    if spot:
        a, n = spot
        c1, c2 = (a["colors"] + a["colors"])[:2]
        # (only Johnny's Tusk forms are "Acts"; everyone else is a fighter or a form)
        if a["character"] == "Johnny":
            spot_label = "Newest · Tusk Act %d" % a["act"]
        elif start.get(a["character"]) == a["act"]:
            spot_label = "Newest fighter"
        else:
            spot_label = "Newest form"
        img = first_image(n["raw"])
        out.append('<a class="spot" href="#%s" style="--c1:%s;--c2:%s"><span class="spot-tag">%s</span>'
                   '<span class="spot-frame"><img src="assets/%s" alt=""></span>'
                   '<span class="spot-body"><b>%s</b><em>%s</em><span class="spot-go">Read the note →</span></span></a>' % (
                       n["id"], esc(c1), esc(c2), esc(spot_label), esc(img.replace(" ", "%20")), esc(nice_case(a["name"])), esc(a["tagline"] or n["title"])))
    out.append('</div>')
    out.append('<div class="hero-foot"><dl class="stats"><div><dt>Characters</dt><dd>%d</dd></div><div><dt>Stands &amp; forms</dt><dd>%d</dd></div><div><dt>Scripts</dt><dd>%d</dd></div><div><dt>Notes</dt><dd>%d</dd></div><div><dt>Last update</dt><dd class="date">%s</dd></div></dl>' % (roster_count, total_acts, code_notes, len(data), esc(updated)))
    quick = [("Quick Install", "One file installs everything"), ("Where To Put Code", "Every script and where it lives"),
             ("Decision Log", "Why things are the way they are"), ("Known Issues", "What's still broken"),
             ("Test Checklist", "What to try in Studio"), ("Roadmap", "What comes next")]
    out.append('<nav class="quick" aria-label="Start here">')
    for k, (title, sub) in enumerate(quick, 1):
        n = by_title.get(title)
        if n:
            out.append('<a href="#%s"><i>%02d</i><b>%s</b><span>%s</span></a>' % (n["id"], k, esc(title), esc(sub)))
    out.append('</nav></div>')
    out.append('<div class="ticker" aria-hidden="true"><div class="ticker-in">%s</div></div>' % ("".join('<span>%s</span>' % esc(x) for x in ticker) * 2))
    out.append('</section>')

    out.append('<div class="dash-body">')
    out.append('<section class="block"><header class="block-head" id="roster"><span class="idx">01</span><h2>Roster</h2><p>Grouped by Part. The coloured dots are each Stand\'s theme colours in game; arrows lead to the forms it can become.</p></header>')
    for part in PART_ORDER:
        if part not in groups:
            continue
        num, name = PART_NAMES[part]
        items = sorted(groups[part], key=lambda x: x[0])
        out.append('<div class="part">' + part_banner(part, num, name, len(items)) + '<div class="cards">')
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
            out.append('<div class="card-body"><div class="act"><i style="background:var(--c1)"></i><i style="background:var(--c2)"></i>%s</div>' % esc(("Tusk Act %d" % base) if who == "Johnny" else num))
            out.append('<h4>%s</h4><p class="stand">%s</p>' % (esc(note["title"]), esc(stand)))
            if info["tagline"]:
                out.append('<p class="tag">%s</p>' % esc(info["tagline"]))
            if forms:
                out.append('<div class="forms">' + "".join(form_chip(f) for f in forms) + '</div>')
            out.append('</div></article>')
        out.append('</div></div>')
    out.append('</section>')

    def link_list(folder, heading, blurb, idx=""):
        items = [n for n in notes if n["folder"] == folder]
        items.sort(key=lambda n: n["title"].lower())
        s = ['<section class="block"><header class="block-head"><span class="idx">%s</span><h2>%s</h2><p>%s</p></header><div class="links">' % (idx, heading, blurb)]
        for n in items:
            meta, _ = frontmatter(n["raw"])
            s.append('<a href="#%s"><b>%s</b><span>Updated %s</span></a>' % (n["id"], esc(n["title"]), esc(meta.get("updated", "") or "–")))
        s.append('</div></section>')
        return "".join(s)

    # Latest decisions.
    log = by_title.get("Decision Log")
    if log:
        entries = re.findall(r"^## (\d{4}-\d\d-\d\d): (.+)\n((?:(?!^## ).*\n?)*)", log["raw"], re.M)
        out.append('<section class="block"><header class="block-head"><span class="idx">02</span><h2>Latest decisions</h2><p>The newest entries from the <a href="#%s">Decision Log</a>.</p></header><ol class="log">' % log["id"])
        for date, title, body in reversed(entries[-6:]):
            first = re.search(r"^- (.+)$", body, re.M)
            line = re.sub(r"[*`]", "", first.group(1)) if first else ""
            line = re.sub(r"\[\[([^\]|]+)(?:\|([^\]]+))?\]\]", lambda m: m.group(2) or m.group(1), line)
            if len(line) > 220:
                line = line[:219].rsplit(" ", 1)[0] + "…"
            out.append('<li><time>%s</time><div><b>%s</b><p>%s</p></div></li>' % (esc(date), esc(title), esc(line)))
        out.append('</ol></section>')
    # Upcoming ideas: cards with the pitch, kind, effort and impact.
    ideas = [n for n in notes if n["folder"] == "Ideas" and n["title"] != "Upcoming Ideas"]
    if ideas:
        hub = by_title.get("Upcoming Ideas")
        rank = {"High": 0, "Medium": 1, "Low": 2}
        size = {"S": 0, "M": 1, "L": 2}
        def ikey(n):
            m, _ = frontmatter(n["raw"])
            return (m.get("status", "") == "built", rank.get(m.get("impact", ""), 3), size.get(m.get("effort", ""), 3), n["title"].lower())
        ideas.sort(key=ikey)
        out.append('<section class="block ideas-block"><header class="block-head"><span class="idx">03</span><h2>Upcoming ideas</h2><p>%d ideas for what comes next, best bets first. %s</p></header><div class="ideas">' % (len(ideas), ('<a href="#%s">See them all &rarr;</a>' % hub["id"]) if hub else ""))
        for i, n in enumerate(ideas, 1):
            m, _ = frontmatter(n["raw"])
            kind = m.get("kind", "idea")
            effort = {"S": "Small", "M": "Medium", "L": "Large"}.get(m.get("effort", ""), "?")
            impact = m.get("impact", "?")
            pitch = m.get("pitch", "").strip('"').replace('\\"', '"')
            built = m.get("status", "") == "built"
            out.append('<a class="idea%s" data-kind="%s" href="#%s"><span class="idea-n">%02d</span><span class="idea-kind">%s</span><b>%s</b><p>%s</p><span class="idea-meta">%s<i class="imp imp-%s">%s impact</i><i>%s effort</i></span></a>' % (" is-built" if built else "", esc(kind), n["id"], i, esc(kind), esc(n["title"]), esc(pitch), '<i class="imp built">&#10003; Built</i>' if built else "", esc(impact.lower()), esc(impact), esc(effort)))
        out.append('</div></section>')
    out.append('<div class="two">')
    out.append(link_list("Systems", "Systems", "How the game works under the fights.", "04"))
    out.append(link_list("World", "World", "The map and what lives on it.", "05"))
    out.append('</div>')
    out.append('</div>')
    return "".join(out), note_theme



# ---------------------------------------------------------------------------
# Per-note info for the reader's hero headers: characters and forms (from the
# registry), and code files (where they go, which script ships them).
# ---------------------------------------------------------------------------
BUNDLES = "tools/build_bundles.py"


def read_packs():
    packs = {}
    if not os.path.exists(BUNDLES):
        return packs
    src = open(BUNDLES, encoding="utf-8").read()
    for m in re.finditer(r'\(\"(\w+)\", \{"server": \[([^\]]*)\], "client": \[([^\]]*)\]\}', src):
        name = m.group(1)
        for side, lst in (("server", m.group(2)), ("client", m.group(3))):
            for mod in re.findall(r'"(\w+)"', lst):
                packs[mod] = (name, side)
    return packs


def build_info(notes, note_theme):
    acts, start = read_registry()
    packs = read_packs()
    ranked = sorted(notes, key=lambda n: n["folder"] != "Code")
    by_title = {n["title"]: n for n in ranked}
    by_title_l = {norm_title(n["title"]): n for n in ranked}
    info = {}

    def ships(a):
        p = packs.get(a.get("module") or "") or packs.get(a.get("client") or "")
        return ("%s_Server + %s_Client" % (p[0], p[0])) if p else "Spin_Server + Spin_Client"

    for who, base in start.items():
        b = acts.get(base)
        note = by_title.get(CHAR_NOTE.get(who, ""))
        if not b or not note:
            continue
        pm = re.search(r"Part (\d)", note["raw"])
        part = PART_OVERRIDE.get(who) or (int(pm.group(1)) if pm else 7)
        forms = [a for a in sorted(acts.values(), key=lambda a: a["act"]) if a["character"] == who and a["act"] != base and a["implemented"]]

        def chip(a):
            fn = by_title_l.get(norm_title(a["name"]))
            return [nice_case(a["name"]), fn["id"] if fn else "", ("Act %d" % a["act"]) if who == "Johnny" else "Form", a["colors"][0]]

        info[note["id"]] = {"kind": "char", "act": base, "isAct": who == "Johnny", "stand": nice_case(b["name"]), "tagline": b["tagline"], "c": (b["colors"] + b["colors"])[:2],
                            "forms": [chip(a) for a in forms], "part": "%s · %s" % PART_NAMES.get(part, ("Part ?", "")), "ships": ships(b),
                            "img": first_image(note["raw"])}
        for a in forms:
            fn = by_title_l.get(norm_title(a["name"]))
            if fn and fn["id"] not in info:
                info[fn["id"]] = {"kind": "form", "act": a["act"], "isAct": who == "Johnny", "stand": nice_case(a["name"]), "tagline": a["tagline"], "c": (a["colors"] + a["colors"])[:2],
                                  "forms": [chip(x) for x in forms if x is not a] + [[note["title"], note["id"], ("Act %d" % base) if who == "Johnny" else "Base", b["colors"][0]]],
                                  "part": "%s · %s" % PART_NAMES.get(part, ("Part ?", "")), "ships": ships(a), "img": first_image(fn["raw"]),
                                  "user": note["title"]}
    for n in notes:
        if n["folder"] == "Code":
            meta, body = frontmatter(n["raw"])
            code = "".join(re.findall(r"```[^\n]*\n(.*?)```", body, re.S))
            p = packs.get(n["title"])
            if p:
                ship = "%s_%s" % (p[0], "Server" if p[1] == "server" else "Client")
            elif n["title"] == "TuskConfig":
                ship = "TuskConfig"
            elif n["sub"] == "Client":
                ship = "Spin_Client"
            elif n["sub"] == "Shared":
                ship = "Spin_Server + Spin_Client"
            else:
                ship = "Spin_Server"
            info[n["id"]] = {"kind": "code", "type": meta.get("type", "ModuleScript"), "loc": meta.get("location", "").strip('"'),
                             "ships": ship, "lines": code.count("\n"), "side": n["sub"]}
        elif n["id"] not in info:
            img = first_image(n["raw"])
            if img:
                info[n["id"]] = {"kind": "note", "img": img}
    return info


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
        # (Just the date: some notes write "2026-11-29 (matched to art)".)
        um = re.match(r"\d{4}-\d\d-\d\d", meta.get("updated", ""))
        n["updated"] = um.group(0) if um else meta.get("updated", "")
        n["tags"] = meta.get("tags", "").strip("[]")
        # Drop a leading "# Title" (the page shows its own).
        body = re.sub(r"\A# .*\n", "", body)
        def convert(body):
            # Video embeds ![[file.mp4]]: a player with the caption below.
            body = re.sub(r"!\[\[([^\]|]+?\.(?:mp4|webm|mov))(?:\|([^\]]*))?\]\]", lambda m: '<figure class="vid"><video controls playsinline preload="metadata" src="assets/%s"></video><figcaption>%s</figcaption></figure>' % (m.group(1).replace(" ", "%20"), html.escape(m.group(2) or "Reference clip")), body)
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
        if f.lower().endswith((".png", ".jpg", ".jpeg", ".gif", ".mp4", ".webm", ".mov", ".mp3")):
            shutil.copy(os.path.join(VAULT, "Assets", f), os.path.join(OUT, "assets", f))
    with open(os.path.join(OUT, "notes.json"), "w", encoding="utf-8") as fh:
        fh.write("[\n" + ",\n".join(json.dumps(d, ensure_ascii=False) for d in data) + "\n]\n")

    home = next(d for d in data if d["folder"] == "Home")
    # (Each entry also carries a one-line description and its updated date,
    # for the section pages' cards, so they don't wait for notes.json.)
    def desc_of(d):
        m = re.search(r"<p>(.*?)</p>", d["html"], re.S)
        t = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", m.group(1)))).strip() if m else ""
        if len(t) > 170:
            t = t[:169].rsplit(" ", 1)[0] + "…"
        return t
    # When each note first appeared (its first commit), for the Gallery's timeline.
    def births():
        out = {}
        try:
            log = subprocess.run(["git", "log", "--diff-filter=A", "--name-only", "--format=@@%at", "--", os.path.relpath(VAULT)],
                                 capture_output=True, text=True, timeout=60).stdout
            stamp = None
            for line in log.splitlines():
                if line.startswith("@@"):
                    stamp = int(line[2:])
                elif line.strip() and stamp:
                    out[os.path.normpath(line.strip())] = stamp  # (git log is newest first: the last one seen is the oldest)
        except Exception:
            pass
        return out
    born = births()
    def born_of(n):
        rel = os.path.normpath(os.path.relpath(n["path"]))
        if rel in born:
            return born[rel]
        try:
            return int(os.path.getmtime(n["path"]))
        except OSError:
            return 0
    nav = [dict({k: d[k] for k in ("id", "title", "folder", "sub")}, desc=desc_of(d), upd=d["updated"], born=born_of(n)) for n, d in zip(notes, data)]
    dash_html, note_theme = build_dashboard(notes, data)
    note_info = build_info(notes, note_theme)
    page = open("tools/second_brain_page_template.html", encoding="utf-8").read()
    # THE GALLERY (graph view): every link between notes, as [from, to] NAV indexes.
    index_of = {d["id"]: i for i, d in enumerate(data)}
    edges = set()  # (directed: [the page with the link, the page it links to])
    for d in data:
        for src in d["from"]:
            if src in index_of and d["id"] in index_of and src != d["id"]:
                edges.add((index_of[src], index_of[d["id"]]))
    page = page.replace("__GRAPH__", json.dumps(sorted(edges)))
    page = page.replace("__NAV__", json.dumps(nav, ensure_ascii=False))
    page = page.replace("__NOTE_THEME__", json.dumps(note_theme))
    page = page.replace("__NOTE_INFO__", json.dumps(note_info, ensure_ascii=False))
    page = page.replace("__HOME_ID__", home["id"])
    page = page.replace("__COUNT__", str(len(data)))
    page = page.replace("__UPDATED__", max((d["updated"] for d in data if d["updated"]), default=""))
    page = page.replace("__DASH_HTML__", dash_html)
    with open(os.path.join(OUT, "index.html"), "w", encoding="utf-8") as fh:
        fh.write(page)
    print(len(data), "notes;", len(os.listdir(os.path.join(OUT, "assets"))), "images")


if __name__ == "__main__":
    main()
