"""VÍDEO 1 — El portal secreto a la Vice City de 2002 (easter egg de Tommy Vercetti)."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from engine import *  # noqa

OUT = os.path.join(os.path.dirname(__file__), "..", "videos")
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v1")

PINK, CYAN, ORANGE, YELLOW, PURPLE = (255, 46, 136), (0, 229, 255), (255, 140, 40), (255, 226, 60), (150, 60, 255)

# (texto en pantalla, texto que lee la voz con pronunciación adaptada)
SCENES = [
    dict(kind="hook", chip="EASTER EGG · GTA 6", lines=[
        ("GTA 6 esconde un portal a la Vice City de 2002.",
         "Ge Te A seis esconde un portal a la Vais Siti de dos mil dos."),
        ("Y casi nadie lo ha encontrado.", "Y casi nadie lo ha encontrado."),
    ]),
    dict(kind="tower", chip="PASO 1", lines=[
        ("Todo empieza en la torre de radio Badger, en Key Lento.",
         "Todo empieza en la torre de radio Bádyer, en Ki Lénto."),
        ("Sube a la sala de arriba y activa la corriente.",
         "Sube a la sala de arriba, y activa la corriente."),
    ]),
    dict(kind="substations", chip="PASO 2", lines=[
        ("Ahora toca recorrer las subestaciones eléctricas de LPL.",
         "Ahora toca recorrer las subestaciones eléctricas de ele, pe, ele."),
        ("Hay unas doce repartidas por todo Leonida.",
         "Hay unas doce, repartidas por todo Leonída."),
    ]),
    dict(kind="letters", chip="LA PISTA", lines=[
        ("Fíjate: cada una tiene letras azules pintadas.", "Fíjate: cada una tiene letras azules pintadas."),
        ("Juntas forman una frase: Life is passing me by.",
         "Juntas forman una frase: laif is pásin mi bai."),
    ]),
    dict(kind="crt", chip="¿TE SUENA?", lines=[
        ("No es casualidad: es un truco de GTA Vice City.",
         "No es casualidad: es un truco de Ge Te A Vais Siti."),
        ("El que aceleraba el reloj del juego.", "El que aceleraba el reloj del juego."),
    ]),
    dict(kind="clock", chip="PASO 3", lines=[
        ("Pulsa el botón de cada subestación en el orden correcto…",
         "Pulsa el botón de cada subestación, en el orden correcto."),
        ("…y ve a la central de Turtle Head entre las 19:00 y las 6:00.",
         "Y ve a la central de Tértel Jed, entre las siete de la tarde y las seis de la mañana."),
    ]),
    dict(kind="ps2", chip="EL PORTAL", lines=[
        ("Ahí se abre el portal.", "Ahí se abre el portal."),
        ("Lo cruzas y apareces en el Malibu Club… con gráficos de PS2.",
         "Lo cruzas, y apareces en el Malibú Club, con gráficos de Plei Estéishon dos."),
    ]),
    dict(kind="reward", chip="RECOMPENSA", lines=[
        ("¿El premio? La camisa hawaiana de Tommy Vercetti…",
         "¿El premio? La camisa hawaiana de Tómi Verchéti."),
        ("…y una moto para ti.", "Y una moto para ti."),
    ]),
    dict(kind="cta", chip="GTA 6 · SECRETOS", tail=1.4, lines=[
        ("¿Tú ya lo has encontrado? Te leo en comentarios.",
         "¿Tú ya lo has encontrado? Te leo en comentarios."),
        ("Sígueme para más secretos de GTA 6.", "Sígueme para más secretos de Ge Te A seis."),
    ]),
]

# ------------------------------------------------------------------ fondo
BG = vgradient(W, H, [(0, (14, 0, 34)), (0.45, (52, 0, 78)), (0.63, (120, 20, 90)), (0.66, (20, 0, 40)), (1, (8, 0, 20))])
VIG = vignette_mask(0.5)
HORIZON = 1220


def grid_layer(t):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for k in range(-14, 15):
        x_far = W / 2 + k * 40
        x_near = W / 2 + k * 260
        d.line([(x_far, HORIZON), (x_near, H)], fill=rgba(PINK, 170), width=3)
    off = (t * 0.6) % 1.0
    for j in range(14):
        z = ((j + off) / 14)
        y = HORIZON + (H - HORIZON) * z ** 2.2
        d.line([(0, y), (W, y)], fill=rgba(PINK, int(60 + 150 * z)), width=3)
    d.line([(0, HORIZON), (W, HORIZON)], fill=rgba((255, 120, 200), 255), width=4)
    return neon_glow_layer(lay, 8, 1)


def stars_layer():
    rnd = random.Random(3)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for _ in range(140):
        x, y = rnd.randrange(W), rnd.randrange(HORIZON - 60)
        r = rnd.choice([1, 1, 2, 2, 3])
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, rnd.randrange(80, 230)))
    return lay


STARS = stars_layer()


def sun_layer(cx=540, cy=880, r=330):
    s = 2
    lay = Image.new("RGBA", (W * s, H * s), (0, 0, 0, 0))
    grad = vgradient(2 * r * s, 2 * r * s, [(0, (255, 230, 90)), (0.5, (255, 120, 60)), (1, (255, 30, 140))])
    disc = Image.fromarray(grad).convert("RGBA")
    mask = Image.new("L", disc.size, 0)
    md = ImageDraw.Draw(mask)
    md.ellipse([0, 0, 2 * r * s - 1, 2 * r * s - 1], fill=255)
    # franjas synthwave
    for i in range(7):
        y0 = int((1.08 + i * 0.13) * r * s)
        hgt = int((4 + i * 3.4) * s)
        md.rectangle([0, y0, 2 * r * s, y0 + hgt], fill=0)
    disc.putalpha(mask)
    lay.paste(disc, ((cx - r) * s, (cy - r) * s), disc)
    lay = lay.resize((W, H), Image.LANCZOS)
    glow = lay.filter(ImageFilter.GaussianBlur(40))
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.alpha_composite(glow)
    out.alpha_composite(lay)
    return out


def palm(d, x, y, h, flip=1, col=(10, 0, 20, 255)):
    pts = []
    for i in range(30):
        f = i / 29
        pts.append((x + flip * 60 * f ** 2, y - h * f))
    for i in range(len(pts) - 1):
        d.line([pts[i], pts[i + 1]], fill=col, width=int(26 - 14 * i / 29))
    tx, ty = pts[-1]
    for ang in (-160, -130, -95, -60, -25, 10, 200):
        a = math.radians(ang)
        L = h * 0.42
        leaf = []
        for k in range(12):
            f = k / 11
            px = tx + flip * math.cos(a) * L * f
            py = ty + math.sin(a) * L * f + (L * 0.45) * f ** 2
            leaf.append((px, py))
        for k in range(len(leaf) - 1):
            d.line([leaf[k], leaf[k + 1]], fill=col, width=int(16 * (1 - k / 11)) + 2)


def chip(img, text, t_local):
    a = ease_out(t_local / 0.35)
    f = font(40, "ExtraBold")
    w = f.getlength(text) + 60
    y = 250 - 30 * (1 - a)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([W / 2 - w / 2, y - 34, W / 2 + w / 2, y + 34], radius=34, fill=rgba(PINK, int(235 * a)))
    d.text((W / 2, y), text, font=f, fill=(255, 255, 255, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


def title(img, text, y, size, col=(255, 255, 255), glow=CYAN, appear=1.0, maxw=960):
    f = fit_font(text, maxw, size)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_text(lay, (W / 2, y + 20 * (1 - appear)), text, f, col, glow=glow, glow_radius=16, stroke=4, stroke_fill=(20, 0, 30))
    if appear < 1:
        arr = np.array(lay)
        arr[:, :, 3] = (arr[:, :, 3] * appear).astype(np.uint8)
        lay = Image.fromarray(arr)
    img.alpha_composite(lay)


def line_idx(sc, t):
    k = 0
    for i, (a, _) in enumerate(sc["line_spans"]):
        if t >= a - 0.05:
            k = i
    return k


# ------------------------------------------------------------------ escenas
def portal_layer(t, cx, cy, R, size=None):
    size = size or int(R * 2.3)
    half = size // 2
    size = 2 * half
    ys, xs = np.mgrid[-half:half, -half:half].astype(np.float32)
    r = np.sqrt(xs ** 2 + ys ** 2) / R
    ang = np.arctan2(ys, xs)
    swirl = np.sin(ang * 5 + r * 9 - t * 5) * 0.5 + 0.5
    rings = np.sin(r * 22 - t * 8) * 0.5 + 0.5
    v = np.clip(swirl * 0.65 + rings * 0.35, 0, 1)
    edge = np.exp(-((r - 1.0) ** 2) / 0.006)
    inside = np.clip(1.0 - r, 0, 1) ** 0.6
    col = np.zeros((size, size, 4), dtype=np.float32)
    c1, c2 = np.array(PINK, np.float32), np.array(CYAN, np.float32)
    mixc = c1[None, None] * v[..., None] + c2[None, None] * (1 - v[..., None])
    core = np.clip(1 - r * 2.2, 0, 1)[..., None]
    mixc = mixc * (1 - core) + np.array([255, 255, 255], np.float32) * core
    col[..., :3] = mixc
    alpha = np.clip(inside * (0.55 + 0.45 * v) + edge, 0, 1)
    col[..., :3] = np.clip(col[..., :3] + edge[..., None] * 255, 0, 255)
    col[..., 3] = alpha * 255
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    p = Image.fromarray(col.astype(np.uint8), "RGBA")
    glow = p.filter(ImageFilter.GaussianBlur(30))
    lay.alpha_composite(glow, (int(cx - half), int(cy - half)))
    lay.alpha_composite(p, (int(cx - half), int(cy - half)))
    return lay


def s_hook(img, sc, lt, t):
    pop = ease_back(lt / 0.5)
    R = 300 * (0.6 + 0.4 * pop) * (1 + 0.03 * math.sin(t * 4))
    img.alpha_composite(portal_layer(t, 540, 840, R))
    jitter = 6 if (int(t * 12) % 7 == 0) else 0
    title(img, "PORTAL SECRETO", 400 + jitter, 128, glow=PINK)
    sub = ease_out((lt - 0.3) / 0.4)
    title(img, "A LA VICE CITY DE 2002", 520, 64, col=YELLOW, glow=ORANGE, appear=sub)
    if line_idx(sc, lt + sc["t0"]) == 1:
        a = ease_out((lt + sc["t0"] - sc["line_spans"][1][0]) / 0.3)
        title(img, "CASI NADIE LO HA VISTO", 1160, 58, col=(255, 255, 255), glow=PINK, appear=a)


def tower_static():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    lay.alpha_composite(sun_layer(540, 900, 300))
    d = ImageDraw.Draw(lay)
    base_y, top_y = HORIZON, 470
    col = (12, 0, 22, 255)
    for side in (-1, 1):
        d.line([(540 + side * 150, base_y), (540 + side * 18, top_y)], fill=col, width=14)
    n = 12
    for i in range(n + 1):
        f = i / n
        y = lerp(base_y, top_y, f)
        hw = lerp(150, 18, f)
        d.line([(540 - hw, y), (540 + hw, y)], fill=col, width=7)
        if i < n:
            y2 = lerp(base_y, top_y, (i + 1) / n)
            hw2 = lerp(150, 18, (i + 1) / n)
            d.line([(540 - hw, y), (540 + hw2, y2)], fill=col, width=5)
            d.line([(540 + hw, y), (540 - hw2, y2)], fill=col, width=5)
    d.rectangle([505, 560, 575, 610], fill=col)  # la sala de control
    d.line([(540, top_y), (540, 400)], fill=col, width=8)
    palm(d, 150, HORIZON + 10, 520, flip=1)
    palm(d, 960, HORIZON + 10, 600, flip=-1)
    palm(d, 830, HORIZON + 10, 380, flip=-1)
    return lay


def pin(img, x, y, text, sub, a):
    if a <= 0:
        return
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f1, f2 = font(54, "Black"), font(34, "Bold")
    w = max(f1.getlength(text), f2.getlength(sub)) + 70
    yy = y + 30 * (1 - a)
    d.rounded_rectangle([x - w / 2, yy - 70, x + w / 2, yy + 62], radius=26, fill=(10, 0, 25, int(225 * a)),
                        outline=rgba(CYAN, int(255 * a)), width=4)
    d.text((x, yy - 22), text, font=f1, fill=(255, 255, 255, int(255 * a)), anchor="mm")
    d.text((x, yy + 28), sub, font=f2, fill=rgba(CYAN, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


_static = {}


def cached(key, fn):
    if key not in _static:
        _static[key] = fn()
    return _static[key]


def s_tower(img, sc, lt, t):
    img.alpha_composite(cached("tower", tower_static))
    d = ImageDraw.Draw(img)
    if int(t * 2) % 2 == 0:
        d.ellipse([528, 388, 552, 412], fill=(255, 40, 40, 255))
        g = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(g).ellipse([510, 370, 570, 430], fill=(255, 40, 40, 200))
        img.alpha_composite(g.filter(ImageFilter.GaussianBlur(14)))
    li = line_idx(sc, t)
    if li == 1:
        k = t - sc["line_spans"][1][0]
        # corriente: rayos cian por la torre + sala iluminada
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        dd = ImageDraw.Draw(lay)
        on = k > 1.0
        dd.rectangle([505, 560, 575, 610], fill=rgba(YELLOW if on else (60, 60, 60), 255))
        rnd = random.Random(int(t * 15))
        if on:
            for _ in range(3):
                pts = [(540 + rnd.uniform(-20, 20), 610)]
                for s in range(8):
                    pts.append((540 + rnd.uniform(-90, 90) * (s + 1) / 8, 610 + (HORIZON - 610) * (s + 1) / 8))
                dd.line(pts, fill=rgba(CYAN, 255), width=5)
        img.alpha_composite(neon_glow_layer(lay, 14, 2))
        title(img, "CORRIENTE ACTIVADA" if on else "SUBE A LA SALA DE ARRIBA", 1140, 56,
              col=YELLOW if on else (255, 255, 255), glow=CYAN)
    pin(img, 540, 400 if li == 0 else -999, "KEY LENTO", "TORRE DE RADIO BADGER", ease_out(lt / 0.5))


def bolt(d, cx, cy, s, col):
    pts = [(0.1, -1), (-0.55, 0.1), (-0.05, 0.1), (-0.25, 1), (0.55, -0.15), (0.05, -0.15), (0.3, -1)]
    d.polygon([(cx + x * s, cy + y * s) for x, y in pts], fill=col)


def s_substations(img, sc, lt, t):
    dur = sc["t1"] - sc["t0"]
    lit = int(clamp((lt - 0.3) / (dur - 0.9)) * 12 + 0.0001)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    cols, rows, cw, ch = 4, 3, 210, 210
    x0 = W / 2 - cols * cw / 2
    y0 = 520
    for i in range(12):
        r, c = divmod(i, cols)
        x, y = x0 + c * cw + 15, y0 + r * ch + 15
        on = i < lit
        pop = ease_back((lt - 0.3 - i * (dur - 0.9) / 12) / 0.25) if on else 0
        grow = 8 * (1 - pop) if on else 0
        d.rounded_rectangle([x - grow, y - grow, x + cw - 30 + grow, y + ch - 30 + grow], radius=24,
                            fill=rgba((25, 5, 55) if not on else (0, 70, 90), 235),
                            outline=rgba(CYAN if on else (90, 60, 140), 255), width=5)
        bolt(d, x + (cw - 30) / 2, y + (ch - 30) / 2 - 10, 55, rgba(YELLOW if on else (80, 60, 110), 255))
        d.text((x + (cw - 30) / 2, y + ch - 58), f"{i + 1:02d}", font=font(28, "Bold"),
               fill=(255, 255, 255, 200 if on else 90), anchor="mm")
    img.alpha_composite(neon_glow_layer(lay, 12, 1))
    title(img, f"{lit:02d} / 12", 420, 120, col=YELLOW, glow=ORANGE)
    title(img, "SUBESTACIONES LPL", 1190, 60, glow=PINK)


PHRASE = ["LIFE", "IS", "PASSING", "ME", "BY"]


def brick_wall():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    top, bot = 420, 1180
    d.rectangle([60, top, 1020, bot], fill=(36, 14, 40, 255))
    bh, bw = 48, 120
    for r in range((bot - top) // bh + 1):
        y = top + r * bh
        off = (bw // 2) * (r % 2)
        d.line([(60, y), (1020, y)], fill=(22, 6, 26, 255), width=5)
        for x in range(60 - off, 1020, bw):
            d.line([(x, y), (x, min(bot, y + bh))], fill=(22, 6, 26, 255), width=5)
    return lay


def s_letters(img, sc, lt, t):
    img.alpha_composite(cached("wall", brick_wall))
    letters = [(wi, ci, ch) for wi, w in enumerate(PHRASE) for ci, ch in enumerate(w)]
    n = len(letters)
    t_start = sc["line_spans"][1][0] - sc["t0"] - 0.1
    t_end = sc["t1"] - sc["t0"] - 0.6
    shown = n if lt > t_end else int(clamp((lt - 0.4) / (t_end - 0.4)) * n)
    rows = [["LIFE", "IS"], ["PASSING"], ["ME", "BY"]]
    f = font(150, "Black")
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    k = 0
    for ri, row in enumerate(rows):
        text = " ".join(row)
        total = f.getlength(text)
        x = W / 2 - total / 2
        y = 580 + ri * 210
        for ch in text:
            if ch == " ":
                x += f.getlength(" ")
                continue
            if k < shown:
                jit = random.Random(k).uniform(-6, 6)
                d.text((x, y + jit), ch, font=f, fill=(40, 120, 255, 255), anchor="lm")
            k += 1
            x += f.getlength(ch)
    img.alpha_composite(neon_glow_layer(lay, 18, 2))
    if lt > t_start:
        title(img, "“LA VIDA SE ME ESCAPA”", 1240 - 90, 46, col=(220, 220, 255), glow=(40, 120, 255),
              appear=ease_out((lt - t_start) / 0.4))


def s_crt(img, sc, lt, t):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([90, 430, 990, 1130], radius=60, fill=(30, 26, 34, 255), outline=(70, 60, 80, 255), width=8)
    d.rounded_rectangle([150, 480, 930, 1030], radius=50, fill=(8, 22, 30, 255))
    d.ellipse([850, 1060, 890, 1100], fill=(200, 40, 40, 255))
    code = "LIFEISPASSINGMEBY"
    n = int(clamp((lt - 0.4) / 1.6) * len(code))
    fm = mono(62)
    d.text((540, 600), "GTA VICE CITY · 2002", font=mono(40), fill=(120, 255, 200, 255), anchor="mm")
    d.text((540, 720), code[:n] + ("_" if int(t * 3) % 2 else " "), font=fm, fill=(255, 255, 255, 255), anchor="mm")
    if n == len(code):
        d.text((540, 820), "TRUCO ACTIVADO", font=mono(54), fill=(255, 226, 60, 255), anchor="mm")
    # reloj acelerado
    if line_idx(sc, t) == 1:
        cx, cy, r = 540, 940, 56
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(255, 255, 255, 255), width=6)
        a1 = t * 9
        a2 = t * 0.75
        d.line([(cx, cy), (cx + math.cos(a1) * 44, cy + math.sin(a1) * 44)], fill=(255, 255, 255, 255), width=5)
        d.line([(cx, cy), (cx + math.cos(a2) * 28, cy + math.sin(a2) * 28)], fill=(255, 226, 60, 255), width=8)
        d.text((660, 940), "x60", font=mono(48), fill=(255, 226, 60, 255), anchor="lm")
    arr = np.array(lay).astype(np.float32)
    arr[480:1030:4, 150:930, :3] *= 0.6
    lay = Image.fromarray(arr.clip(0, 255).astype(np.uint8))
    img.alpha_composite(neon_glow_layer(lay, 6, 1))


def station_static():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    col = (10, 0, 22, 255)
    for cx, w, h in ((300, 300, 380), (640, 260, 330)):
        top = HORIZON - h
        d.polygon([(cx - w / 2, HORIZON), (cx - w * 0.32, top + h * 0.45), (cx - w * 0.38, top),
                   (cx + w * 0.38, top), (cx + w * 0.32, top + h * 0.45), (cx + w / 2, HORIZON)], fill=col)
    for x in (840, 920):
        d.rectangle([x - 16, HORIZON - 560, x + 16, HORIZON], fill=col)
    d.rectangle([760, HORIZON - 200, 1020, HORIZON], fill=col)
    # luna
    m = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    md = ImageDraw.Draw(m)
    md.ellipse([140, 330, 300, 490], fill=(255, 240, 220, 255))
    md.ellipse([180, 310, 340, 470], fill=(0, 0, 0, 0))
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.alpha_composite(m.filter(ImageFilter.GaussianBlur(10)))
    out.alpha_composite(m)
    out.alpha_composite(lay)
    return out


def s_clock(img, sc, lt, t):
    img.alpha_composite(cached("station", station_static))
    d = ImageDraw.Draw(img)
    for x in (840, 920):
        if int(t * 2 + x) % 2 == 0:
            d.ellipse([x - 9, HORIZON - 575, x + 9, HORIZON - 557], fill=(255, 40, 40, 255))
    li = line_idx(sc, t)
    if li == 0:
        # botones numerados que se pulsan en orden
        k = int(((t - sc["line_spans"][0][0]) * 4)) % 13
        for i in range(12):
            r, c = divmod(i, 6)
            x, y = 165 + c * 150, 560 + r * 150
            on = i < k
            d.ellipse([x - 52, y - 52, x + 52, y + 52], fill=rgba(PINK if on else (60, 20, 80), 255),
                      outline=rgba((255, 255, 255), 255), width=4)
            d.text((x, y), str(i + 1), font=font(46, "Black"), fill=(255, 255, 255, 255), anchor="mm")
        title(img, "EN EL ORDEN CORRECTO", 420, 66, col=YELLOW, glow=PINK)
    else:
        k = clamp((t - sc["line_spans"][1][0]) / 2.6)
        mins = int(19 * 60 + k * 11 * 60) % (24 * 60)
        hh, mm = divmod(mins, 60)
        title(img, f"{hh:02d}:{mm:02d}", 560, 190, col=(255, 255, 255), glow=CYAN)
        title(img, "19:00 → 06:00", 720, 72, col=YELLOW, glow=ORANGE)
        title(img, "CENTRAL DE TURTLE HEAD", 1150, 60, glow=PINK)


def club_scene():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([0, 380, W, 1200], fill=(40, 10, 70, 255))
    d.rectangle([140, 560, 940, 1200], fill=(250, 200, 220, 255))
    d.rectangle([140, 560, 940, 620], fill=(255, 120, 180, 255))
    for i in range(4):
        d.rectangle([190 + i * 190, 700, 300 + i * 190, 880], fill=(60, 220, 230, 255))
    d.rectangle([450, 960, 630, 1200], fill=(30, 10, 40, 255))
    d.text((540, 470), "MALIBU", font=font(150, "Black"), fill=(255, 60, 170, 255), anchor="mm")
    palm(d, 70, 1200, 600, flip=1, col=(20, 120, 60, 255))
    palm(d, 1010, 1200, 640, flip=-1, col=(20, 120, 60, 255))
    d.rectangle([0, 1200, W, 1240], fill=(90, 90, 100, 255))
    return lay


def s_ps2(img, sc, lt, t):
    li = line_idx(sc, t)
    k1 = t - sc["line_spans"][1][0]
    if li == 0 or k1 < 0.6:
        g = ease_out(lt / 1.2) if li == 0 else 1 + ease_in_out(k1 / 0.6) * 2.5
        img.alpha_composite(portal_layer(t, 540, 800, 120 + 260 * g, size=int(min(1900, (120 + 260 * g) * 2.4))))
        title(img, "EL PORTAL SE ABRE", 420, 90, col=(255, 255, 255), glow=CYAN)
    else:
        club = cached("club", club_scene)
        px = 14
        small = club.resize((W // px, H // px), Image.BILINEAR)
        pix = small.resize((W, H), Image.NEAREST)
        img.alpha_composite(pix)
        if k1 < 0.8:
            fl = Image.new("RGBA", (W, H), (255, 255, 255, int(255 * (1 - k1 / 0.8))))
            img.alpha_composite(fl)
        title(img, "MODO PS2 ACTIVADO", 1150, 70, col=YELLOW, glow=PINK)


def shirt_layer():
    s = 2
    lay = Image.new("RGBA", (W * s, H * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    cx, top = 540 * s, 470 * s
    body = [(-260, 60), (-110, 0), (-50, 40), (50, 40), (110, 0), (260, 60), (330, 230), (210, 280), (190, 200),
            (190, 560), (-190, 560), (-190, 200), (-210, 280), (-330, 230)]
    pts = [(cx + x * s, top + y * s) for x, y in body]
    mask = Image.new("L", lay.size, 0)
    ImageDraw.Draw(mask).polygon(pts, fill=255)
    pat = Image.new("RGBA", lay.size, (0, 150, 180, 255))
    pd = ImageDraw.Draw(pat)
    rnd = random.Random(5)
    for _ in range(70):
        x, y = rnd.randrange(cx - 340 * s, cx + 340 * s), rnd.randrange(top, top + 580 * s)
        r = rnd.randrange(22, 40) * s
        colp = rnd.choice([(255, 255, 255, 255), (255, 200, 60, 255), (255, 90, 150, 255)])
        for a in range(5):
            ang = a * 2 * math.pi / 5
            px_, py_ = x + math.cos(ang) * r * 0.6, y + math.sin(ang) * r * 0.6
            pd.ellipse([px_ - r * 0.45, py_ - r * 0.45, px_ + r * 0.45, py_ + r * 0.45], fill=colp)
        pd.ellipse([x - r * 0.25, y - r * 0.25, x + r * 0.25, y + r * 0.25], fill=(255, 230, 0, 255))
    lay.paste(pat, (0, 0), mask)
    d.line([pts[2], (cx, top + 160 * s), pts[3]], fill=(0, 60, 80, 255), width=8 * s)
    d.line([(cx, top + 160 * s), (cx, top + 560 * s)], fill=(0, 60, 80, 255), width=5 * s)
    d.polygon(pts, outline=(0, 40, 60, 255))
    return lay.resize((W, H), Image.LANCZOS)


def bike(d, cx, cy, col):
    for x in (cx - 190, cx + 190):
        d.ellipse([x - 95, cy - 95, x + 95, cy + 95], outline=col, width=26)
        d.ellipse([x - 18, cy - 18, x + 18, cy + 18], fill=col)
    # bastidor, motor y depósito
    d.line([(cx - 190, cy), (cx - 60, cy - 20)], fill=col, width=20)
    d.polygon([(cx - 80, cy - 70), (cx + 60, cy - 70), (cx + 40, cy + 20), (cx - 60, cy + 20)], fill=col)
    d.line([(cx + 40, cy - 60), (cx + 130, cy - 190), (cx + 190, cy)], fill=col, width=20)
    d.ellipse([cx - 40, cy - 175, cx + 130, cy - 85], fill=col)
    d.rounded_rectangle([cx - 170, cy - 150, cx - 20, cy - 105], radius=20, fill=col)
    d.line([(cx + 130, cy - 190), (cx + 100, cy - 240), (cx + 175, cy - 255)], fill=col, width=14)
    d.line([(cx - 80, cy + 30), (cx - 250, cy - 30)], fill=col, width=16)
    d.arc([cx - 300, cy - 125, cx - 80, cy + 95], 200, 300, fill=col, width=14)


def s_reward(img, sc, lt, t):
    li = line_idx(sc, t)
    rays = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    for i in range(16):
        a = i * math.pi / 8 + t * 0.4
        rd.polygon([(540, 780), (540 + math.cos(a) * 1300, 780 + math.sin(a) * 1300),
                    (540 + math.cos(a + 0.12) * 1300, 780 + math.sin(a + 0.12) * 1300)], fill=(255, 200, 80, 40))
    img.alpha_composite(rays)
    if li == 0:
        sh = cached("shirt", shirt_layer)
        s = ease_back(lt / 0.5)
        if s < 0.999:
            tmp = sh.resize((max(1, int(W * s)), max(1, int(H * s))), Image.BILINEAR)
            img.alpha_composite(tmp, (int(W / 2 - W * s / 2), int(780 - 780 * s)))
        else:
            img.alpha_composite(sh)
        title(img, "CAMISA DE TOMMY", 380, 88, col=YELLOW, glow=PINK)
    else:
        k = ease_out((t - sc["line_spans"][1][0]) / 0.5)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bike(ImageDraw.Draw(lay), int(540 + 600 * (1 - k)), 860, rgba(CYAN, 255))
        img.alpha_composite(neon_glow_layer(lay, 16, 2))
        title(img, "+ UNA MOTO", 380, 110, col=YELLOW, glow=PINK)
    # chispas
    d = ImageDraw.Draw(img)
    rnd = random.Random(int(t * 10))
    for _ in range(18):
        x, y = rnd.randrange(80, 1000), rnd.randrange(400, 1180)
        r = rnd.randrange(3, 9)
        d.line([(x - r * 2, y), (x + r * 2, y)], fill=(255, 255, 220, 220), width=3)
        d.line([(x, y - r * 2), (x, y + r * 2)], fill=(255, 255, 220, 220), width=3)


def s_cta(img, sc, lt, t):
    img.alpha_composite(portal_layer(t, 540, 820, 210))
    title(img, "¿LO HAS ENCONTRADO?", 420, 84, col=(255, 255, 255), glow=PINK)
    if line_idx(sc, t) == 1:
        k = t - sc["line_spans"][1][0]
        s = 1 + 0.06 * math.sin(k * 8)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        w, h = 520 * s, 130 * s
        d.rounded_rectangle([540 - w / 2, 1120 - h / 2, 540 + w / 2, 1120 + h / 2], radius=65, fill=rgba(PINK, 255))
        d.text((540, 1120), "SÍGUEME  +", font=font(int(70 * s), "Black"), fill=(255, 255, 255, 255), anchor="mm")
        img.alpha_composite(neon_glow_layer(lay, 20, 1))


DRAW = dict(hook=s_hook, tower=s_tower, substations=s_substations, letters=s_letters, crt=s_crt,
            clock=s_clock, ps2=s_ps2, reward=s_reward, cta=s_cta)


# ------------------------------------------------------------------ fotograma
def make_frame_fn(scenes, groups, total):
    def frame(t):
        sc = scenes[-1]
        si = len(scenes) - 1
        for i, s in enumerate(scenes):
            if s["t0"] <= t < s["t1"]:
                sc, si = s, i
                break
        lt = t - sc["t0"]
        img = Image.fromarray(BG).convert("RGBA")
        img.alpha_composite(STARS)
        img.alpha_composite(grid_layer(t))
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        DRAW[sc["kind"]](stage, sc, lt, t)
        # entrada de escena: pequeño zoom
        if lt < 0.25 and si > 0:
            s = 1.06 - 0.06 * ease_out(lt / 0.25)
            stage = stage.resize((int(W * s), int(H * s)), Image.BILINEAR).crop(
                (int((W * s - W) / 2), int((H * s - H) / 2), int((W * s - W) / 2) + W, int((H * s - H) / 2) + H))
        img.alpha_composite(stage)
        chip(img, sc["chip"], lt)
        draw_captions(img, groups, t, y=1330)
        # barra de progreso
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 14, int(W * t / total), H], fill=rgba(YELLOW, 255))
        arr = np.asarray(img.convert("RGB")).astype(np.float32) * VIG
        # transición glitch
        if si > 0 and lt < 0.12:
            arr = rgb_split(arr.astype(np.uint8), 18).astype(np.float32)
            arr = arr * 0.7 + 255 * 0.3 * (1 - lt / 0.12)
        arr = scanlines(arr, 0.06)
        return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    return frame


# ------------------------------------------------------------------ música
def synthwave(total):
    n = int(total * MSR) + MSR
    out = np.zeros(n, dtype=np.float32)
    bpm = 100
    beat = 60 / bpm
    chords = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]  # Am F C G
    bar = beat * 4
    t = 0.0
    bi = 0
    while t < total:
        ch = chords[bi % 4]
        nb = int(bar * MSR)
        pad = np.zeros(nb, dtype=np.float32)
        for m in ch:
            for dt in (-0.006, 0.0, 0.006):
                pad += osc_saw(note_hz(m), nb, dt) * 0.035
        pad = lowpass(pad, 1400) * adsr(nb, 0.3, 0.2, 0.8, 0.3)
        place(out, pad, t)
        for k in range(8):  # bajo en corcheas
            nn = int(beat / 2 * MSR)
            b = osc_saw(note_hz(ch[0] - 24), nn) * 0.16
            place(out, lowpass(b, 600) * adsr(nn, 0.005, 0.1, 0.5, 0.05), t + k * beat / 2)
        arp = [ch[0] + 12, ch[1] + 12, ch[2] + 12, ch[1] + 24]
        for k in range(16):
            nn = int(beat / 4 * MSR)
            a = np.sign(np.sin(2 * np.pi * note_hz(arp[k % 4]) * np.arange(nn) / MSR)) * 0.03
            place(out, lowpass(a.astype(np.float32), 3000) * adsr(nn, 0.002, 0.05, 0.3, 0.03), t + k * beat / 4)
        for k in range(4):  # batería
            kk = int(0.3 * MSR)
            tt = np.arange(kk) / MSR
            kick = np.sin(2 * np.pi * np.cumsum(50 + 120 * np.exp(-tt * 30)) / MSR) * np.exp(-tt * 9) * 0.35
            place(out, kick.astype(np.float32), t + k * beat)
            if k % 2 == 1:
                sn = lowpass(np.random.randn(int(0.25 * MSR)).astype(np.float32), 5000)
                place(out, sn * np.exp(-np.arange(len(sn)) / MSR * 14) * 0.16, t + k * beat)
            hh = np.random.randn(int(0.05 * MSR)).astype(np.float32)
            hh = hh - lowpass(hh, 7000)
            place(out, hh * np.exp(-np.arange(len(hh)) / MSR * 80) * 0.12, t + k * beat + beat / 2)
        t += bar
        bi += 1
    return out[: int(total * MSR)] * 0.55


def main():
    random.seed(1)
    np.random.seed(1)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.12, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = synthwave(total)
    sfx = np.zeros_like(music)
    place(sfx, sfx_boom(), 0.0, 0.9)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.4), max(0, sc["t0"] - 0.25), 0.55)
        place(sfx, sfx_glitch(), sc["t0"], 0.5)
    ps2 = next(s for s in SCENES if s["kind"] == "ps2")
    place(sfx, sfx_riser(1.2), ps2["t0"], 0.6)
    place(sfx, sfx_boom(), ps2["line_spans"][1][0] + 0.6, 0.7)
    sub = next(s for s in SCENES if s["kind"] == "substations")
    dur = sub["t1"] - sub["t0"]
    for i in range(12):
        place(sfx, sfx_blip(900 + 60 * i), sub["t0"] + 0.3 + (i + 1) * (dur - 0.9) / 12 - 0.02, 0.6)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music, sfx, wav, duck=0.4)
    frame = make_frame_fn(SCENES, groups, total)
    out = os.path.join(OUT, "video1_portal_vice_city_2002.mp4")
    if len(sys.argv) > 1 and sys.argv[1] == "--preview":
        for sc in SCENES:
            tt = (sc["line_spans"][-1][0] + sc["line_spans"][-1][1]) / 2
            frame(tt).save(os.path.join(CACHE, f"prev_{sc['kind']}.png"))
        frame(0.5).save(os.path.join(CACHE, "prev_0.png"))
        return
    render_video(frame, total, wav, out)
    frame(1.0).save(os.path.join(OUT, "video1_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
