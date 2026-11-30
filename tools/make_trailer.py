"""
make_trailer.py: cuts the SPIN BATTLEGROUNDS trailer (obsidian/SpinBattles/Assets/trailer.mp4; the home page plays it)
out of the game's own renders (obsidian/SpinBattles/Assets), with JoJo-style title cards,
camera pushes, speed lines, letterbox bars, and the theme ("SPIN", the vault's
Assets/spin_theme.mp3: its most energetic 40 s) with a punch on every cut (a
synthesized beat if the song isn't there).

    python3 tools/make_trailer.py

Needs Pillow, numpy and ffmpeg.
"""
import math, os, subprocess, wave, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "obsidian", "SpinBattles", "Assets")
OUT_DIR = ASSETS  # (the site build copies the vault's Assets into second_brain_page/assets)
W, H, FPS = 1280, 720, 30
BAR = 56  # letterbox

TITLE = "/usr/share/fonts/opentype/inter/InterDisplay-BlackItalic.otf"
BOLD = "/usr/share/fonts/opentype/inter/Inter-Bold.otf"
JP = "/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc"
def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()

GOLD = (255, 205, 90)
PURPLE = (150, 70, 220)

# ---------------------------------------------------------------- the cut
# (kind, seconds, data)
CHARS = [
    ("johnny_outfit_preview.png", "JOHNNY JOESTAR", "TUSK", (90, 230, 255)),
    ("jotaro_preview.png", "JOTARO KUJO", "STAR PLATINUM", (130, 110, 220)),
    ("dio_preview.png", "DIO", "THE WORLD", (240, 196, 50)),
    ("funny_valentine_preview.png", "FUNNY VALENTINE", "D4C", (120, 170, 255)),
    ("kars_preview.png", "KARS", "LIGHT MODE", (120, 200, 230)),
    ("giorno_gold_experience_preview.png", "GIORNO GIOVANNA", "GOLD EXPERIENCE", (240, 196, 70)),
    ("diavolo_king_crimson_preview.png", "DIAVOLO", "KING CRIMSON", (210, 50, 80)),
    ("kira_killer_queen_preview.png", "YOSHIKAGE KIRA", "KILLER QUEEN", (196, 120, 200)),
    ("pucci_whitesnake_preview.png", "ENRICO PUCCI", "WHITESNAKE", (176, 172, 200)),
    ("jolyne_stone_free_preview.png", "JOLYNE CUJOH", "STONE FREE", (110, 190, 240)),
    ("josuke4_crazy_diamond_preview.png", "JOSUKE HIGASHIKATA", "CRAZY DIAMOND", (236, 120, 190)),
    ("part2_outfits.png", "CAESAR & JOSEPH", "HAMON", (255, 196, 70)),
]
SCENES = [
    ("intro", 3.2, None),
    ("shot", 3.0, ("race_rider_preview.png", "RACE ACROSS AMERICA", "THE STEEL BALL RUN", (240, 150, 70))),
    ("card", 1.6, ("EVERY PART.", "EVERY STAND.", PURPLE)),
] + [("char", 0.62, c) for c in CHARS] + [
    ("card", 1.4, ("UNLEASH", "YOUR ULTIMATE", GOLD)),
    ("shot", 1.6, ("the_world_over_heaven_preview.png", "THE WORLD OVER HEAVEN", "OVERWRITE REALITY", (244, 220, 160))),
    ("shot", 1.6, ("made_in_heaven_preview.png", "MADE IN HEAVEN", "ACCELERATE TIME", (110, 200, 220))),
    ("shot", 1.6, ("d4c_love_train_preview.png", "D4C · LOVE TRAIN", "MISFORTUNE ELSEWHERE", (255, 214, 110))),
    ("shot", 2.0, ("joseph_plane.png", "I'M CRASHING", "THIS PLANE!", (255, 140, 40))),
    ("card", 1.4, ("A WHOLE", "WORLD TO RIDE", (240, 150, 70))),
    ("shot", 1.5, ("map_mansion.png", "DIO'S MANSION", "", (176, 30, 40))),
    ("shot", 1.5, ("map_colosseum.png", "THE COLOSSEUM", "", (214, 156, 84))),
    ("shot", 1.5, ("devils_palm.png", "THE DEVIL'S PALM", "", (190, 120, 70))),
    ("card", 1.4, ("BOSS", "RAIDS", (176, 30, 40))),
    ("shot", 2.0, ("raid_mansion.png", "VAMPIRE DIO", "DIO'S MANSION RAID", (176, 30, 40))),
    ("shot", 2.0, ("raid_train.png", "FUNNY VALENTINE", "THE PRESIDENT'S TRAIN", (120, 170, 255))),
    ("shot", 2.0, ("raid_team_poses.png", "BRING YOUR CREW", "", (255, 205, 90))),
    ("outro", 3.6, None),
]

_cache = {}
def image(name):
    if name not in _cache:
        im = Image.open(os.path.join(ASSETS, name)).convert("RGB")
        _cache[name] = im
    return _cache[name]

def ease(a):
    return 1 - (1 - a) ** 3

# ------------------------------------------------------------- backgrounds
def background(t, color, seed=0):
    # Deep purple gradient with a coloured glow and drifting speed lines.
    y = np.linspace(0, 1, H)[:, None]
    x = np.linspace(0, 1, W)[None, :]
    base = np.zeros((H, W, 3), np.float32)
    top = np.array([18, 9, 31], np.float32)
    bot = np.array([42, 20, 64], np.float32)
    base[:] = top + (bot - top) * y[..., None]
    d = np.sqrt((x - 0.5) ** 2 * 1.8 + (y - 0.55) ** 2)
    glow = np.clip(1 - d * 1.6, 0, 1)[..., None] ** 2
    base += glow * np.array(color, np.float32) * 0.45
    im = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8))
    dr = ImageDraw.Draw(im, "RGBA")
    rnd = random.Random(seed)
    for k in range(26):
        yy = rnd.uniform(0, H)
        speed = rnd.uniform(500, 1400)
        length = rnd.uniform(80, 260)
        xx = (rnd.uniform(0, W + 400) - t * speed) % (W + 400) - 200
        a = int(rnd.uniform(25, 70))
        dr.line([(xx, yy), (xx + length, yy - length * 0.12)], fill=color + (a,), width=2)
    return im

def letterbox(im):
    dr = ImageDraw.Draw(im)
    dr.rectangle([0, 0, W, BAR], fill=(0, 0, 0))
    dr.rectangle([0, H - BAR, W, H], fill=(0, 0, 0))
    return im

def shadow_text(dr, xy, text, f, fill, shadow=(0, 0, 0), off=4, anchor="la"):
    dr.text((xy[0] + off, xy[1] + off), text, font=f, fill=shadow, anchor=anchor)
    dr.text(xy, text, font=f, fill=fill, anchor=anchor)

def menacing(dr, t, color, count=7, seed=3):
    # ゴゴゴ floating and throbbing round the frame.
    rnd = random.Random(seed)
    for k in range(count):
        # (Down the sides, clear of the titles in the middle.)
        x = rnd.uniform(30, W * 0.2) if k % 2 == 0 else rnd.uniform(W * 0.76, W - 130)
        y = rnd.uniform(BAR + 30, H - BAR - 140)
        s = int(rnd.uniform(60, 120) * (1 + 0.08 * math.sin(t * 9 + k)))
        f = font(JP, s)
        a = int(110 + 80 * (0.5 + 0.5 * math.sin(t * 6 + k * 1.7)))
        dr.text((x + math.sin(t * 3 + k) * 6, y - t * 12), "ゴ", font=f, fill=color + (a,))

# ------------------------------------------------------------------ scenes
def framed(img, t, dur, push=0.07, box=(1100, 520), cy=None):
    # Fit the render into a framed "screen" with a slow push-in.
    bw, bh = box
    iw, ih = img.size
    s = min(bw / iw, bh / ih)
    z = 1 + push * (t / dur)
    w, h = int(iw * s), int(ih * s)
    zoomed = img.resize((max(1, int(w * z)), max(1, int(h * z))), Image.LANCZOS)
    zx, zy = (zoomed.width - w) // 2, (zoomed.height - h) // 2
    crop = zoomed.crop((zx, zy, zx + w, zy + h))
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, w - 1, h - 1], 18, fill=255)
    return crop, mask

def scene_shot(t, dur, data, seed):
    name, title, sub, color = data
    im = background(t, color, seed)
    img = image(name)
    crop, mask = framed(img, t, dur, box=(1060, 430))
    x = (W - crop.width) // 2
    y = BAR + 26 + (430 - crop.height) // 2
    a = ease(min(1, t / 0.25))
    x += int((1 - a) * 80)
    glow = Image.new("RGBA", (crop.width + 40, crop.height + 40), color + (0,))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle([0, 0, glow.width - 1, glow.height - 1], 28, fill=color + (120,))
    glow = glow.filter(ImageFilter.GaussianBlur(16))
    im.paste(glow, (x - 20, y - 20), glow)
    im.paste(crop, (x, y), mask)
    dr = ImageDraw.Draw(im, "RGBA")
    dr.rounded_rectangle([x, y, x + crop.width - 1, y + crop.height - 1], 18, outline=color + (255,), width=4)
    # The caption.
    ta = ease(min(1, max(0, (t - 0.1) / 0.3)))
    tx = 70 - int((1 - ta) * 60)
    dr.rectangle([tx - 22, H - BAR - 118, tx - 12, H - BAR - 30], fill=color + (255,))
    shadow_text(dr, (tx, H - BAR - 124), title, font(TITLE, 58), (255, 255, 255, int(255 * ta)))
    if sub:
        shadow_text(dr, (tx + 4, H - BAR - 58), sub, font(BOLD, 24), color + (int(255 * ta),), off=2)
    return letterbox(im)

def scene_char(t, dur, data, seed):
    name, who, stand, color = data
    im = background(t * 2, color, seed)
    img = image(name)
    crop, mask = framed(img, t, dur, push=0.12, box=(820, 470))
    a = ease(min(1, t / 0.18))
    x = W - crop.width - 50 + int((1 - a) * 260)
    y = BAR + 30
    im.paste(crop, (x, y), mask)
    dr = ImageDraw.Draw(im, "RGBA")
    dr.rounded_rectangle([x, y, x + crop.width - 1, y + crop.height - 1], 18, outline=color + (255,), width=5)
    # A slash of colour, the name and Stand.
    dr.polygon([(0, H - BAR - 170), (520, H - BAR - 170), (470, H - BAR - 20), (0, H - BAR - 20)], fill=color + (230,))
    shadow_text(dr, (40, H - BAR - 158), who, font(TITLE, 50 if len(who) < 16 else 40), (255, 255, 255), off=3)
    shadow_text(dr, (44, H - BAR - 78), stand, font(BOLD, 28), (20, 12, 30), shadow=(255, 255, 255, 90), off=1)
    # A white flash at each cut.
    if t < 0.06:
        flash = Image.new("RGB", (W, H), (255, 255, 255))
        im = Image.blend(im, flash, 0.6 * (1 - t / 0.06))
    return letterbox(im)

def scene_card(t, dur, data, seed):
    a1, a2, color = data
    im = background(t, color, seed)
    dr = ImageDraw.Draw(im, "RGBA")
    menacing(dr, t, color, 6, seed)
    s = 1 + 0.06 * (t / dur)
    f1 = font(TITLE, int(96 * s))
    f2 = font(TITLE, int(110 * s))
    p = ease(min(1, t / 0.3))
    shadow_text(dr, (W // 2 - int((1 - p) * 200), H // 2 - 70), a1, f1, (255, 255, 255), off=6, anchor="mm")
    q = ease(min(1, max(0, (t - 0.15) / 0.3)))
    shadow_text(dr, (W // 2 + int((1 - q) * 200), H // 2 + 60), a2, f2, color, off=6, anchor="mm")
    return letterbox(im)

def logo(dr, cx, cy, s, a=255):
    shadow_text(dr, (cx, cy - 40 * s), "SPIN", font(TITLE, int(120 * s)), (255, 255, 255, a), off=7, anchor="mm")
    shadow_text(dr, (cx, cy + 70 * s), "BATTLEGROUNDS", font(TITLE, int(96 * s)), GOLD + (a,), off=7, anchor="mm")

def scene_intro(t, dur, data, seed):
    im = Image.new("RGB", (W, H), (6, 3, 12))
    dr = ImageDraw.Draw(im, "RGBA")
    menacing(dr, t, PURPLE, 9, 11)
    if t < 1.6:
        a = int(255 * min(1, t / 0.5) * (1 - max(0, (t - 1.2) / 0.4)))
        shadow_text(dr, (W // 2, H // 2), "FROM THE DESERTS OF THE STEEL BALL RUN...", font(BOLD, 34), (230, 220, 255, a), anchor="mm", off=2)
    else:
        k = (t - 1.6) / (dur - 1.6)
        s = 1.25 - 0.2 * ease(min(1, k * 2))
        logo(dr, W // 2, H // 2 - 20, s, int(255 * min(1, k * 4)))
        if t < 1.7:
            flash = Image.new("RGB", (W, H), (255, 255, 255))
            im = Image.blend(im, flash, 0.8)
    return letterbox(im)

def scene_outro(t, dur, data, seed):
    im = background(t, PURPLE, 99)
    dr = ImageDraw.Draw(im, "RGBA")
    menacing(dr, t, GOLD, 7, 21)
    s = 1.0 + 0.04 * (t / dur)
    logo(dr, W // 2, H // 2 - 60, s)
    a = int(255 * min(1, max(0, (t - 0.5) / 0.5)))
    shadow_text(dr, (W // 2, H // 2 + 110), "45 FIGHTERS  ·  BOSS RAIDS  ·  THE RACE  ·  CREWS", font(BOLD, 28), (255, 255, 255, a), anchor="mm", off=2)
    shadow_text(dr, (W // 2, H // 2 + 160), "A ROBLOX GAME", font(TITLE, 34), GOLD + (a,), anchor="mm", off=3)
    if t < 0.08:
        flash = Image.new("RGB", (W, H), (255, 255, 255))
        im = Image.blend(im, flash, 0.7)
    fade = max(0, (t - (dur - 0.5)) / 0.5)
    if fade > 0:
        im = Image.blend(im, Image.new("RGB", (W, H), (0, 0, 0)), fade)
    return letterbox(im)

RENDER = {"intro": scene_intro, "shot": scene_shot, "char": scene_char, "card": scene_card, "outro": scene_outro}

# ------------------------------------------------------------------- audio
THEME = os.path.join(ASSETS, "spin_theme.mp3")

def theme_section(total, sr):
    # The song (if it's in the vault's Assets): its most energetic stretch,
    # starting a few seconds early so the intro is calmer, faded in and out.
    if not os.path.exists(THEME):
        return None
    raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", THEME, "-ac", "1", "-ar", str(sr), "-f", "s16le", "-"], capture_output=True).stdout
    song = np.frombuffer(raw, np.int16).astype(np.float32) / 32768
    n = int(total * sr)
    if len(song) < n:
        return None
    sec = sr
    energy = np.array([np.sqrt(np.mean(song[i:i + sec] ** 2)) for i in range(0, len(song) - sec, sec)])
    window = int(total)
    best = max(range(0, max(1, len(energy) - window)), key=lambda i: energy[i:i + window].mean())
    start = max(0, best - 3) * sr
    part = song[start:start + n].copy()
    fade_in, fade_out = int(1.2 * sr), int(2.0 * sr)
    part[:fade_in] *= np.linspace(0, 1, fade_in)
    part[-fade_out:] *= np.linspace(1, 0, fade_out)
    return part

def soundtrack(path, total, cuts):
    sr = 44100
    n = int(total * sr)
    t = np.arange(n) / sr
    bpm = 120
    beat = 60 / bpm
    out = np.zeros(n, np.float32)
    song = theme_section(total, sr)
    # A low menacing drone that swells.
    drone = 0.10 * np.sin(2 * np.pi * 55 * t) + 0.05 * np.sin(2 * np.pi * 82.5 * t + np.sin(t * 0.7))
    out += drone * np.clip(t / 3, 0, 1)
    def hit(at, kind):
        i = int(at * sr)
        if i >= n:
            return
        m = min(n - i, int(0.5 * sr))
        tt = np.arange(m) / sr
        if kind == "kick":
            f = 120 * np.exp(-tt * 18) + 40
            s = np.sin(2 * np.pi * np.cumsum(f) / sr) * np.exp(-tt * 9) * 0.55
        elif kind == "snare":
            s = (np.random.RandomState(i).randn(m) * 0.25) * np.exp(-tt * 22) + 0.15 * np.sin(2 * np.pi * 190 * tt) * np.exp(-tt * 18)
        else:  # impact on a cut
            s = (np.random.RandomState(i).randn(m) * 0.18) * np.exp(-tt * 6) + 0.4 * np.sin(2 * np.pi * (60 + 30 * np.exp(-tt * 5)) * tt) * np.exp(-tt * 4)
        out[i:i + m] += s.astype(np.float32)
    start = 3.2  # the beat drops after the intro
    k = 0
    if song is not None:
        # With the theme: the song carries it; just a punch on each cut.
        out[:] = 0
        for c in cuts:
            hit(c, "impact")
        out = song * 0.9 + out * 0.35
        out = np.clip(out / max(1e-6, np.abs(out).max()) * 0.85, -1, 1)
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(sr)
            w.writeframes((out * 32767).astype(np.int16).tobytes())
        return
    while start + k * beat < total - 1:
        hit(start + k * beat, "kick")
        if k % 2 == 1:
            hit(start + k * beat, "snare")
        k += 1
    for c in cuts:
        hit(c, "impact")
    # A riser into the drop and a fade out.
    rise = np.clip((t - 1.6) / 1.6, 0, 1) * (t < 3.2)
    out += (np.random.RandomState(1).randn(n) * 0.06 * rise).astype(np.float32)
    out *= np.clip((total - t) / 1.0, 0, 1)
    out = np.clip(out / max(1e-6, np.abs(out).max()) * 0.8, -1, 1)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes((out * 32767).astype(np.int16).tobytes())

# -------------------------------------------------------------------- main
def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    total = sum(d for _, d, _ in SCENES)
    cuts, acc = [], 0.0
    for kind, d, _ in SCENES:
        if kind in ("shot", "card", "outro") or (kind == "char"):
            cuts.append(acc)
        acc += d
    tmp_audio = os.path.join(OUT_DIR, "_trailer.wav")
    soundtrack(tmp_audio, total, cuts[1:])
    out = os.path.join(OUT_DIR, "trailer.mp4")
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-i", tmp_audio, "-c:v", "libx264", "-preset", "slow", "-crf", "27", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "96k",
           "-shortest", "-movflags", "+faststart", out]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    poster = None
    for si, (kind, dur, data) in enumerate(SCENES):
        frames = int(round(dur * FPS))
        for f in range(frames):
            t = f / FPS
            im = RENDER[kind](t, dur, data, si)
            # (The poster: Funny Valentine's shot in the character montage.)
            if kind == "char" and data[1] == "FUNNY VALENTINE" and f == int(0.45 * FPS):
                poster = im.copy()
            proc.stdin.write(im.tobytes())
    proc.stdin.close()
    proc.wait()
    os.remove(tmp_audio)
    if poster:
        poster.save(os.path.join(OUT_DIR, "trailer_poster.jpg"), quality=86)
    print("trailer %.1fs -> %s (%d KB)" % (total, out, os.path.getsize(out) // 1024))

if __name__ == "__main__":
    main()
