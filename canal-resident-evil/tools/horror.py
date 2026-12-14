"""Estética común del canal de Resident Evil: survival horror.

Niebla, grano, parpadeo, expedientes a máquina, siluetas y escenarios dibujados por código.
No se usa ningún logo, captura, modelo ni arte oficial de Capcom: los personajes son siluetas genéricas.
"""
import math
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from engine import *  # noqa

RED = (220, 30, 30)
BLOOD = (140, 8, 10)
GREEN = (90, 220, 120)
PURPLE = (170, 80, 255)
PAPER = (226, 214, 186)
INK = (40, 30, 24)
WHITE = (255, 255, 255)
AMBER = (255, 170, 60)
COLD = (150, 190, 230)
SKIN = (20, 20, 24, 255)  # relleno de siluetas

TYPE = "/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-Bold.ttf"


def typefont(size):
    return font(size, path=TYPE)


_static = {}


def cached(key, fn):
    if key not in _static:
        _static[key] = fn()
    return _static[key]


def line_idx(sc, t):
    k = 0
    for i, (a, _) in enumerate(sc["line_spans"]):
        if t >= a - 0.05:
            k = i
    return k


def ltime(sc, t, i):
    return t - sc["line_spans"][i][0]


def fade(lay, a):
    if a >= 1:
        return lay
    arr = np.array(lay)
    arr[:, :, 3] = (arr[:, :, 3] * max(0.0, a)).astype(np.uint8)
    return Image.fromarray(arr)


def title(img, text, y, size, col=WHITE, glow=RED, appear=1.0, maxw=960, shake=0, x=None):
    if appear <= 0:
        return
    f = fit_font(text, maxw, size)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_text(lay, ((x or W / 2) + shake, y + 22 * (1 - appear)), text, f, col, glow=glow, glow_radius=14,
              stroke=4, stroke_fill=(10, 0, 0))
    img.alpha_composite(fade(lay, appear))


# ---------------------------------------------------------------- fondo
def bg_gradient(top, mid, bottom):
    return vgradient(W, H, [(0, top), (0.55, mid), (1, bottom)])


def backlight(col, cx=540, cy=900, rx=620, ry=760, strength=0.55):
    """resplandor radial detrás de las siluetas para que se lean contra el fondo"""
    key = ("bl", col, cx, cy, rx, ry, strength)
    if key not in _static:
        ys, xs = np.mgrid[0:H, 0:W].astype(np.float32)
        d = np.sqrt(((xs - cx) / rx) ** 2 + ((ys - cy) / ry) ** 2)
        a = np.clip(1 - d, 0, 1) ** 1.6 * strength
        arr = np.zeros((H, W, 4), dtype=np.uint8)
        arr[..., :3] = col
        arr[..., 3] = (a * 255).astype(np.uint8)
        _static[key] = Image.fromarray(arr, "RGBA")
    return _static[key]


def make_fog(seed=7):
    rnd = np.random.RandomState(seed)
    small = rnd.rand(40, 18).astype(np.float32)
    img = Image.fromarray((small * 255).astype(np.uint8)).resize((W * 2, H), Image.BICUBIC)
    img = img.filter(ImageFilter.GaussianBlur(60))
    a = np.asarray(img).astype(np.float32) / 255
    return np.clip((a - 0.35) * 1.6, 0, 1)


FOG = make_fog()
GRAIN = [np.random.RandomState(i).normal(0, 10, (H // 2, W // 2)).astype(np.float32) for i in range(6)]
VIG = vignette_mask(0.7)


def fog_layer(t, col=(120, 130, 140), alpha=70):
    off = int(t * 40) % W
    fog = FOG[:, off:off + W]
    fa = np.zeros((H, W, 4), dtype=np.uint8)
    fa[..., :3] = col
    fa[..., 3] = (fog * alpha).astype(np.uint8)
    return Image.fromarray(fa, "RGBA")


def moon(cx, cy, r, col=(235, 230, 215)):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*col, 255))
    rnd = random.Random(2)
    for _ in range(8):
        x, y, rr = cx + rnd.uniform(-0.6, 0.6) * r, cy + rnd.uniform(-0.6, 0.6) * r, rnd.uniform(0.06, 0.18) * r
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=(col[0] - 30, col[1] - 30, col[2] - 30, 255))
    return neon_glow_layer(lay, 50, 2)


# ---------------------------------------------------------------- piezas de interfaz
def chip(img, text, lt, col=RED):
    a = ease_out(lt / 0.35)
    f = typefont(40)
    w = f.getlength(text) + 64
    y = 250 - 30 * (1 - a)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([W / 2 - w / 2, y - 34, W / 2 + w / 2, y + 34], fill=rgba(col, int(235 * a)))
    d.text((W / 2, y), text, font=f, fill=(255, 255, 255, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


def stamp(img, text, x, y, col=RED, appear=1.0, size=56, rot=-8):
    """sello de goma (CLASIFICADO, INFECTADO…)"""
    if appear <= 0:
        return
    f = font(size, "Black")
    w, h = int(f.getlength(text) + 60), size + 40
    lay = Image.new("RGBA", (w + 40, h + 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([20, 20, 20 + w, 20 + h], outline=rgba(col, 255), width=8)
    d.text((20 + w / 2, 20 + h / 2), text, font=f, fill=rgba(col, 255), anchor="mm")
    # textura gastada
    rnd = random.Random(len(text))
    for _ in range(60):
        px, py = rnd.uniform(20, 20 + w), rnd.uniform(20, 20 + h)
        d.ellipse([px - 3, py - 3, px + 3, py + 3], fill=(0, 0, 0, 0))
    s = 1.6 - 0.6 * ease_out(clamp(appear))
    lay = lay.rotate(rot, resample=Image.BICUBIC, expand=True)
    lay = lay.resize((max(1, int(lay.width * s)), max(1, int(lay.height * s))), Image.BICUBIC)
    lay = fade(lay, clamp(appear * 3))
    img.alpha_composite(lay, (int(x - lay.width / 2), int(y - lay.height / 2)))


def dossier(img, name, role, k, y=520, accent=RED, sil=None, extra=None):
    """expediente de personaje: papel, foto (silueta), nombre a máquina"""
    if k <= 0:
        return
    a = ease_out(k / 0.4)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    x0 = 90 + 120 * (1 - a)
    d.rectangle([x0, y - 190, x0 + 900, y + 190], fill=(*PAPER, 255))
    d.rectangle([x0, y - 190, x0 + 900, y - 150], fill=(196, 182, 150, 255))
    d.text((x0 + 24, y - 170), "EXPEDIENTE", font=typefont(28), fill=(*INK, 255), anchor="lm")
    d.rectangle([x0 + 30, y - 130, x0 + 290, y + 160], fill=(150, 146, 136, 255))
    if sil:
        p = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sil(ImageDraw.Draw(p), x0 + 160, y + 160, 0.62, (18, 18, 20, 255))
        p = p.crop((int(x0 + 30), int(y - 130), int(x0 + 290), int(y + 160)))
        lay.alpha_composite(p, (int(x0 + 30), int(y - 130)))
    # nombre tecleado
    n = int(len(name) * clamp((k - 0.2) / 0.6))
    d.text((x0 + 320, y - 70), name[:n], font=fit_font(name, 560, 64), fill=(*INK, 255), anchor="lm")
    d.line([(x0 + 320, y - 25), (x0 + 870, y - 25)], fill=(*INK, 120), width=2)
    rf = typefont(32)
    words = role.split()
    lines, cur = [], ""
    for wd in words:
        if rf.getlength(cur + " " + wd) > 540:
            lines.append(cur)
            cur = wd
        else:
            cur = (cur + " " + wd).strip()
    lines.append(cur)
    for i, ln in enumerate(lines[:4]):
        d.text((x0 + 320, y + 15 + i * 42), ln, font=rf, fill=(*INK, 255), anchor="lm")
    d.rectangle([x0 + 860, y - 140, x0 + 880, y + 160], fill=rgba(accent, 255))
    lay = lay.rotate(-2 + 2 * a, resample=Image.BICUBIC, center=(540, y))
    img.alpha_composite(fade(lay, clamp(k / 0.2)))
    if extra and k > 1.0:
        stamp(img, extra[0], x0 + 700, y + 120, extra[1], appear=(k - 1.0) / 0.3, size=44)


def typewriter(img, text, k, y, size=60, col=WHITE, cps=22):
    n = int(len(text) * clamp(k * cps / max(1, len(text))))
    f = fit_font(text, 960, size, "Black")
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    tf = typefont(size)
    if tf.getlength(text) > 960:
        tf = typefont(int(size * 960 / tf.getlength(text)))
    shown = text[:n] + ("_" if (int(k * 3) % 2 == 0) else " ")
    d.text((W / 2 - tf.getlength(text) / 2, y), shown, font=tf, fill=rgba(col, 255), anchor="lm",
           stroke_width=3, stroke_fill=(0, 0, 0, 255))
    img.alpha_composite(lay)


def follow_button(img, k, y=1150, text="SÍGUEME  +", col=RED):
    s = 1 + 0.05 * math.sin(k * 8)
    b = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(b)
    w, h = 540 * s, 130 * s
    bd.rectangle([540 - w / 2, y - h / 2, 540 + w / 2, y + h / 2], fill=rgba(col, 255))
    bd.text((540, y), text, font=font(int(68 * s), "Black"), fill=(255, 255, 255, 255), anchor="mm")
    img.alpha_composite(neon_glow_layer(b, 20, 1))


# ---------------------------------------------------------------- siluetas (genéricas)
def person(d, cx, by, s, col=SKIN, kind="man", arm=0.0):
    """silueta de pie con los pies en (cx, by). kind: man, woman, girl, dress, coat, robe"""
    h = {"girl": 300, "coat": 640}.get(kind, 520) * s
    head = h * 0.075
    top = by - h
    hx, hy = cx, top + head
    d.ellipse([hx - head, hy - head, hx + head, hy + head], fill=col)
    sh = h * (0.17 if kind not in ("coat",) else 0.21)
    torso_t, torso_b = top + head * 2.2, top + h * 0.52
    if kind in ("dress",):
        d.polygon([(cx - sh * 0.7, torso_t), (cx + sh * 0.7, torso_t), (cx + sh * 0.45, torso_b),
                   (cx + sh * 1.2, by - h * 0.18), (cx - sh * 1.2, by - h * 0.18), (cx - sh * 0.45, torso_b)], fill=col)
        for side in (-1, 1):
            d.line([(cx + side * sh * 0.35, by - h * 0.18), (cx + side * sh * 0.3, by)], fill=col, width=int(14 * s))
        # pelo corto en melena
        d.rectangle([hx - head * 1.05, hy - head * 0.3, hx + head * 1.05, hy + head * 0.9], fill=col)
    elif kind == "robe":
        d.polygon([(cx - sh * 0.9, torso_t), (cx + sh * 0.9, torso_t), (cx + sh * 1.3, by), (cx - sh * 1.3, by)], fill=col)
        d.polygon([(hx - head * 1.4, hy + head * 0.8), (hx, hy - head * 1.9), (hx + head * 1.4, hy + head * 0.8)], fill=col)
    elif kind == "coat":
        d.polygon([(cx - sh, torso_t), (cx + sh, torso_t), (cx + sh * 1.05, by - h * 0.12), (cx - sh * 1.05, by - h * 0.12)], fill=col)
        for side in (-1, 1):
            d.line([(cx + side * sh * 0.4, by - h * 0.14), (cx + side * sh * 0.45, by)], fill=col, width=int(40 * s))
            d.line([(cx + side * sh, torso_t + 10 * s), (cx + side * sh * 1.15, torso_b + 40 * s)], fill=col, width=int(44 * s))
        # sombrero
        d.rectangle([hx - head * 1.7, hy - head * 0.75, hx + head * 1.7, hy - head * 0.45], fill=col)
        d.rectangle([hx - head * 1.0, hy - head * 1.7, hx + head * 1.0, hy - head * 0.5], fill=col)
    else:
        d.polygon([(cx - sh, torso_t), (cx + sh, torso_t), (cx + sh * 0.7, torso_b), (cx - sh * 0.7, torso_b)], fill=col)
        for side in (-1, 1):
            d.line([(cx + side * sh * 0.45, torso_b - 5), (cx + side * sh * 0.5, by)], fill=col, width=int(30 * s * (0.8 if kind == "girl" else 1)))
            ang = arm if side == 1 else 0
            ex = cx + side * sh * 1.05 + math.sin(ang) * h * 0.25
            ey = torso_t + 10 * s + math.cos(ang) * h * 0.33
            d.line([(cx + side * sh * 0.95, torso_t + 8 * s), (ex, ey)], fill=col, width=int(24 * s))
        if kind in ("woman", "girl"):
            # coleta / pelo
            d.polygon([(hx + head * 0.6, hy - head * 0.6), (hx + head * 1.9, hy + head * 1.6), (hx + head * 0.9, hy + head * 0.5)], fill=col)
    return h


def zombie(d, cx, by, s, t, col=(24, 26, 24, 255), ph=0.0):
    sway = math.sin(t * 2 + ph) * 0.15
    h = 500 * s
    top = by - h
    head = h * 0.075
    hx = cx + sway * 60 * s
    d.ellipse([hx - head, top + head * 0.3 - head, hx + head, top + head * 0.3 + head], fill=col)
    d.polygon([(cx - 80 * s, top + head * 1.6), (cx + 80 * s, top + head * 1.6), (cx + 60 * s, top + h * 0.52), (cx - 60 * s, top + h * 0.52)],
              fill=col)
    for side in (-1, 1):
        d.line([(cx + side * 30 * s, top + h * 0.5), (cx + side * 45 * s, by)], fill=col, width=int(28 * s))
        d.line([(cx + side * 70 * s, top + head * 2), (cx + side * 40 * s + 150 * s, top + h * 0.3 + side * 10 * s)], fill=col,
               width=int(22 * s))


def crowd(t, n=7, seed=3, base=1260, s=0.55, col=(22, 24, 22, 255), eyes=None):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(seed)
    for i in range(n):
        x = 60 + i * (960 / max(1, n - 1)) + rnd.uniform(-30, 30)
        ss = s * rnd.uniform(0.8, 1.15)
        zombie(d, x, base + rnd.uniform(-20, 30), ss, t, col, ph=i)
        if eyes:
            hy = base - 500 * ss + 500 * ss * 0.075 * 0.3
            for ex in (-9, 9):
                d.ellipse([x + ex * ss * 1.5 - 5, hy - 4, x + ex * ss * 1.5 + 5, hy + 4], fill=(*eyes, 255))
    return lay


# ---------------------------------------------------------------- escenarios
def skyline(t, fire=0.0, seed=5, base=1240):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(seed)
    x = -20
    while x < W:
        w = rnd.randrange(90, 190)
        h = rnd.randrange(240, 620)
        d.rectangle([x, base - h, x + w, base], fill=(10, 10, 14, 255), outline=(40, 40, 50, 255))
        for wy in range(base - h + 30, base - 20, 44):
            for wx in range(x + 16, x + w - 20, 34):
                if rnd.random() < 0.25:
                    fl = 0.6 + 0.4 * math.sin(t * 7 + wx * 0.3 + wy)
                    d.rectangle([wx, wy, wx + 14, wy + 20], fill=(255, 190, 90, int(200 * fl)))
        x += w + rnd.randrange(4, 20)
    d.rectangle([0, base, W, H], fill=(8, 8, 10, 255))
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    if fire > 0:
        g = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        gd = ImageDraw.Draw(g)
        for i in range(6):
            fx = 90 + i * 180 + 30 * math.sin(t + i)
            r = (160 + 40 * math.sin(t * 5 + i)) * fire
            gd.ellipse([fx - r, base - r * 0.9, fx + r, base + r * 0.4], fill=(255, 90, 20, 150))
        out.alpha_composite(g.filter(ImageFilter.GaussianBlur(50)))
    out.alpha_composite(lay)
    return out


def police_station():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    c = (18, 18, 22, 255)
    cl = (40, 40, 48, 255)
    d.polygon([(110, 640), (540, 470), (970, 640)], fill=c)                  # frontón
    d.rectangle([140, 640, 940, 680], fill=c)
    d.rectangle([140, 680, 940, 1160], fill=(14, 14, 18, 255))
    for i in range(6):                                                         # columnas
        x = 190 + i * 140
        d.rectangle([x, 690, x + 50, 1120], fill=cl)
    d.rectangle([450, 920, 630, 1120], fill=(4, 4, 6, 255))                    # puerta
    for i in range(4):                                                         # escalinata
        d.rectangle([140 - i * 30, 1120 + i * 30, 940 + i * 30, 1150 + i * 30], fill=(22 + i * 3, 22 + i * 3, 26, 255))
    d.text((540, 600), "R . P . D .", font=font(54, "Black"), fill=(70, 70, 80, 255), anchor="mm")
    for wx in (230, 790):
        d.rectangle([wx - 50, 760, wx + 50, 880], fill=(255, 200, 110, 70))
    return lay


def rats(t, n=9, y=1300, seed=4):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(seed)
    for i in range(n):
        sp = rnd.uniform(220, 420)
        x = (rnd.uniform(0, W + 300) + t * sp) % (W + 300) - 150
        yy = y + rnd.uniform(-60, 60)
        s = rnd.uniform(0.7, 1.2)
        d.ellipse([x - 46 * s, yy - 20 * s, x + 30 * s, yy + 16 * s], fill=(10, 10, 12, 255))
        d.ellipse([x + 18 * s, yy - 16 * s, x + 52 * s, yy + 8 * s], fill=(10, 10, 12, 255))
        d.line([(x - 44 * s, yy), (x - 110 * s, yy - 14 * s + 10 * math.sin(t * 12 + i))], fill=(10, 10, 12, 255), width=int(5 * s))
        d.ellipse([x + 40 * s, yy - 10 * s, x + 46 * s, yy - 4 * s], fill=(255, 40, 40, 255))
    return lay


def virus(t, cx, cy, r, col, spikes=14):
    """partícula vírica animada"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    pts = []
    for k in range(64):
        a = k / 64 * 2 * math.pi
        rr = r * (1 + 0.07 * math.sin(a * 5 + t * 3))
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    for k in range(spikes):
        a = k / spikes * 2 * math.pi + t * 0.4
        x1, y1 = cx + math.cos(a) * r, cy + math.sin(a) * r
        x2, y2 = cx + math.cos(a) * r * 1.35, cy + math.sin(a) * r * 1.35
        d.line([(x1, y1), (x2, y2)], fill=(*col, 255), width=max(2, int(r * 0.06)))
        d.ellipse([x2 - r * 0.09, y2 - r * 0.09, x2 + r * 0.09, y2 + r * 0.09], fill=(*col, 255))
    d.polygon(pts, fill=(*[int(c * 0.45) for c in col], 255), outline=(*col, 255))
    for k in range(5):
        a = k * 1.3 + t
        d.ellipse([cx + math.cos(a) * r * 0.4 - r * 0.12, cy + math.sin(a) * r * 0.4 - r * 0.12,
                   cx + math.cos(a) * r * 0.4 + r * 0.12, cy + math.sin(a) * r * 0.4 + r * 0.12], fill=(*col, 200))
    return neon_glow_layer(lay, 16, 1)


def syringe(cx, cy, s, liquid, fill=1.0, ang=0.0):
    lay = Image.new("RGBA", (700, 700), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    ox, oy = 350, 350
    d.rectangle([ox - 220 * s, oy - 40 * s, ox + 140 * s, oy + 40 * s], outline=(220, 230, 240, 255), width=int(6 * s), fill=(200, 220, 240, 50))
    d.rectangle([ox - 214 * s, oy - 34 * s, ox - 214 * s + 348 * s * fill, oy + 34 * s], fill=(*liquid, 230))
    d.rectangle([ox - 300 * s, oy - 10 * s, ox - 220 * s, oy + 10 * s], fill=(200, 200, 210, 255))
    d.rectangle([ox - 320 * s, oy - 50 * s, ox - 300 * s, oy + 50 * s], fill=(200, 200, 210, 255))
    d.line([(ox + 140 * s, oy), (ox + 290 * s, oy)], fill=(230, 230, 240, 255), width=int(5 * s))
    lay = lay.rotate(ang, resample=Image.BICUBIC)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.alpha_composite(lay, (int(cx - 350), int(cy - 350)))
    return neon_glow_layer(out, 10, 1)


def giant_eye(t, cx, cy, r, open_=1.0, col=(200, 40, 30)):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    hh = r * 0.55 * open_
    d.ellipse([cx - r, cy - hh, cx + r, cy + hh], fill=(230, 210, 190, 255))
    for k in range(10):
        a = k * 0.6
        d.line([(cx + math.cos(a) * r * 0.9, cy + math.sin(a) * hh * 0.8), (cx + math.cos(a) * r * 0.4, cy + math.sin(a) * hh * 0.3)],
               fill=(190, 40, 40, 200), width=3)
    px = cx + math.sin(t * 1.3) * r * 0.25
    ir = min(hh, r * 0.42)
    d.ellipse([px - ir, cy - ir, px + ir, cy + ir], fill=(*col, 255))
    d.ellipse([px - ir * 0.25, cy - ir * 0.8, px + ir * 0.25, cy + ir * 0.8], fill=(10, 0, 0, 255))
    return lay


def train(t, cx, cy, s=1.0, lights=True):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([cx - 420 * s, cy - 130 * s, cx + 420 * s, cy + 110 * s], radius=30 * s, fill=(30, 32, 38, 255))
    for i in range(6):
        wx = cx - 360 * s + i * 130 * s
        d.rectangle([wx, cy - 90 * s, wx + 90 * s, cy - 20 * s], fill=(255, 220, 140, 200 if lights else 40))
    d.rectangle([cx - 440 * s, cy + 110 * s, cx + 440 * s, cy + 125 * s], fill=(60, 60, 66, 255))
    return lay


def explosion(k, cx, cy, maxr=900):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    r = maxr * ease_out(k)
    a = int(255 * (1 - clamp(k)))
    d.ellipse([cx - r, cy - r * 0.7, cx + r, cy + r * 0.7], fill=(255, 220, 140, a))
    d.ellipse([cx - r * 0.6, cy - r * 0.45, cx + r * 0.6, cy + r * 0.45], fill=(255, 255, 230, a))
    return lay.filter(ImageFilter.GaussianBlur(30))


def missile(k, x0=900, y0=-100, x1=540, y1=1150):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    p = clamp(k)
    x, y = lerp(x0, x1, p), lerp(y0, y1, p)
    d.line([(x0, y0), (x, y)], fill=(255, 255, 255, 90), width=18)
    ang = math.atan2(y1 - y0, x1 - x0)
    dx, dy = math.cos(ang), math.sin(ang)
    d.line([(x - dx * 90, y - dy * 90), (x, y)], fill=(200, 200, 210, 255), width=24)
    d.ellipse([x - dx * 110 - 22, y - dy * 110 - 22, x - dx * 110 + 22, y - dy * 110 + 22], fill=(255, 180, 60, 255))
    return lay


# ---------------------------------------------------------------- RE4
def village(t, base=1220):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    c = (16, 14, 12, 255)
    d.rectangle([700, base - 560, 800, base], fill=c)                      # campanario
    d.polygon([(680, base - 560), (750, base - 690), (820, base - 560)], fill=c)
    d.line([(750, base - 690), (750, base - 760)], fill=c, width=10)
    d.line([(722, base - 735), (778, base - 735)], fill=c, width=10)
    d.rectangle([724, base - 520, 776, base - 450], fill=(255, 170, 60, 160))
    for x, w, h in ((40, 220, 260), (270, 200, 320), (470, 180, 240), (830, 230, 280)):
        d.rectangle([x, base - h, x + w, base], fill=c)
        d.polygon([(x - 20, base - h), (x + w / 2, base - h - 110), (x + w + 20, base - h)], fill=c)
        d.rectangle([x + w * 0.3, base - h * 0.6, x + w * 0.3 + 40, base - h * 0.6 + 50], fill=(255, 160, 60, 120))
    d.rectangle([0, base, W, H], fill=(10, 8, 6, 255))
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    g = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(g)
    r = 170 + 30 * math.sin(t * 6)
    gd.ellipse([540 - r, base - 40 - r * 0.6, 540 + r, base - 40 + r * 0.6], fill=(255, 110, 30, 170))
    out.alpha_composite(g.filter(ImageFilter.GaussianBlur(40)))
    out.alpha_composite(lay)
    od = ImageDraw.Draw(out)
    for k in range(6):                                                      # hoguera
        fl = 1 - k / 6
        w = 70 * fl
        hh = (190 + 30 * math.sin(t * 9 + k)) * fl
        od.polygon([(540 - w, base + 10), (540 + w, base + 10), (540 + 15 * math.sin(t * 7 + k), base + 10 - hh)],
                   fill=(255, 90 + 25 * k, 20 + 20 * k, 200))
    return out


def tentacle(t, cx, cy, s=1.0, n=5, col=(200, 60, 70)):
    """la plaga: tentáculos que salen y se retuercen"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for k in range(n):
        a0 = -math.pi / 2 + (k - (n - 1) / 2) * 0.45
        pts = []
        for j in range(24):
            f = j / 23
            a = a0 + 0.5 * math.sin(t * 3 + k + f * 4) * f
            r = f * 360 * s
            pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
        for j in range(len(pts) - 1):
            w = int((26 - 22 * j / 23) * s) + 2
            d.line([pts[j], pts[j + 1]], fill=(*col, 255), width=w)
        ex, ey = pts[-1]
        d.ellipse([ex - 10 * s, ey - 10 * s, ex + 10 * s, ey + 10 * s], fill=(255, 220, 120, 255))
    d.ellipse([cx - 70 * s, cy - 50 * s, cx + 70 * s, cy + 50 * s], fill=(*col, 255))
    return neon_glow_layer(lay, 10, 1)


def castle(base=1220):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    c = (14, 12, 18, 255)
    d.rectangle([140, base - 420, 940, base], fill=c)
    for x in range(140, 940, 60):
        d.rectangle([x, base - 460, x + 34, base - 420], fill=c)
    for tx, th in ((140, 680), (480, 820), (820, 640)):
        d.rectangle([tx, base - th, tx + 120, base], fill=c)
        d.polygon([(tx - 20, base - th), (tx + 60, base - th - 170), (tx + 140, base - th)], fill=c)
        for wy in range(base - th + 60, base - 120, 120):
            d.rectangle([tx + 46, wy, tx + 74, wy + 50], fill=(255, 170, 70, 140))
    d.rectangle([0, base, W, H], fill=(8, 6, 10, 255))
    return lay


def island(t, base=1150):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    c = (14, 16, 18, 255)
    d.polygon([(60, base), (220, base - 200), (420, base - 260), (700, base - 240), (900, base - 160), (1040, base)], fill=c)
    d.rectangle([380, base - 420, 560, base - 250], fill=c)
    d.rectangle([600, base - 380, 760, base - 240], fill=c)
    d.line([(470, base - 420), (470, base - 560)], fill=c, width=10)
    on = int(t * 2) % 2 == 0
    d.ellipse([458, base - 580, 482, base - 556], fill=(255, 40, 40, 255 if on else 60))
    for i in range(14):  # olas
        y = base + 20 + i * 36
        pts = [(x, y + 8 * math.sin(x * 0.02 + t * 2 + i)) for x in range(0, W + 20, 20)]
        d.line(pts, fill=(40, 70, 90, 160 - i * 8), width=3)
    return lay


def helicopter(t, cx, cy, s=1.0):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    c = (16, 16, 20, 255)
    d.ellipse([cx - 150 * s, cy - 60 * s, cx + 90 * s, cy + 60 * s], fill=c)
    d.polygon([(cx + 60 * s, cy - 20 * s), (cx + 300 * s, cy - 10 * s), (cx + 300 * s, cy + 10 * s), (cx + 60 * s, cy + 20 * s)], fill=c)
    d.rectangle([cx + 280 * s, cy - 50 * s, cx + 300 * s, cy + 10 * s], fill=c)
    b = 260 * s * abs(math.cos(t * 30))
    d.line([(cx - 20 * s - b, cy - 80 * s), (cx - 20 * s + b, cy - 80 * s)], fill=(60, 60, 70, 255), width=int(8 * s))
    d.line([(cx - 20 * s, cy - 60 * s), (cx - 20 * s, cy - 80 * s)], fill=c, width=int(10 * s))
    d.line([(cx - 120 * s, cy + 80 * s), (cx + 40 * s, cy + 80 * s)], fill=c, width=int(8 * s))
    return lay


def jetski(t, cx, cy, s=1.0):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    c = (20, 20, 24, 255)
    bob = 8 * math.sin(t * 6)
    d.polygon([(cx - 200 * s, cy + bob), (cx + 220 * s, cy - 20 * s + bob), (cx + 180 * s, cy + 50 * s + bob), (cx - 180 * s, cy + 50 * s + bob)], fill=c)
    person(d, cx - 20 * s, cy + bob, 0.27 * s, c, "man")
    person(d, cx - 90 * s, cy + bob, 0.24 * s, c, "woman")
    for k in range(12):  # estela
        x = cx - 200 * s - k * 40
        r = 10 + k * 4
        d.ellipse([x - r, cy + 40 * s - r * 0.4, x + r, cy + 40 * s + r * 0.4], fill=(220, 235, 255, max(0, 200 - k * 16)))
    return lay


def knife(cx, cy, ang, s=1.0, col=(220, 225, 235)):
    lay = Image.new("RGBA", (600, 600), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.polygon([(300, 300 - 14 * s), (300 + 220 * s, 300), (300, 300 + 14 * s)], fill=(*col, 255))
    d.rectangle([300 - 110 * s, 300 - 12 * s, 300, 300 + 12 * s], fill=(30, 30, 34, 255))
    d.rectangle([300 - 6 * s, 300 - 30 * s, 300 + 6 * s, 300 + 30 * s], fill=(80, 80, 90, 255))
    lay = lay.rotate(ang, resample=Image.BICUBIC)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.alpha_composite(lay, (int(cx - 300), int(cy - 300)))
    return out


# ---------------------------------------------------------------- audio
def horror_bed(total, seed=1, root=41.2):
    """dron, viento y latido + piano de «sala segura» (melodía original)"""
    rng = np.random.RandomState(seed)
    n = int(total * MSR) + MSR
    tt = np.arange(n) / MSR
    drone = np.zeros(n, dtype=np.float32)
    for f, dt in ((root, 0.0), (root, 0.004), (root * 1.498, -0.003), (root * 2, 0.002)):
        drone += osc_saw(f, n, dt) * 0.05
    drone = lowpass(drone, 280) * (0.75 + 0.25 * np.sin(2 * np.pi * 0.07 * tt))
    wind = lowpass(rng.randn(n).astype(np.float32), 600) * 0.09 * (0.5 + 0.5 * np.sin(2 * np.pi * 0.11 * tt + 1))
    out = drone + wind
    # piano: notas largas en menor, con eco
    melody = [69, 72, 76, 74, 72, 71, 69, 64, 65, 69, 72, 71, 69, 68, 69, 0]
    step = 0.9
    k = 0
    tt0 = 0.4
    while tt0 < total:
        m = melody[k % len(melody)]
        if m:
            L = int(2.2 * MSR)
            lt = np.arange(L) / MSR
            f = note_hz(m)
            tone = (np.sin(2 * np.pi * f * lt) + 0.35 * np.sin(2 * np.pi * 2 * f * lt) + 0.12 * np.sin(2 * np.pi * 3 * f * lt))
            tone = (tone * np.exp(-lt * 2.4) * 0.045).astype(np.float32)
            place(out, tone, tt0)
            place(out, tone * 0.35, tt0 + 0.33)
            if k % 4 == 0:
                bass = (np.sin(2 * np.pi * note_hz(m - 24) * lt) * np.exp(-lt * 1.5) * 0.06).astype(np.float32)
                place(out, bass, tt0)
        tt0 += step
        k += 1
    # latido
    for b in np.arange(0.0, total, 1.1):
        for off, g in ((0, 1.0), (0.22, 0.7)):
            kk = int(0.25 * MSR)
            kt = np.arange(kk) / MSR
            beat = np.sin(2 * np.pi * 48 * kt) * np.exp(-kt * 18) * 0.28 * g
            place(out, beat.astype(np.float32), b + off)
    return out[: int(total * MSR)].astype(np.float32)


def sfx_type(n=10, gap=0.06):
    """tecleo de máquina de escribir"""
    out = np.zeros(int((n * gap + 0.2) * MSR), dtype=np.float32)
    for i in range(n):
        m = int(0.03 * MSR)
        click = np.random.randn(m).astype(np.float32) * np.exp(-np.arange(m) / MSR * 160) * 0.25
        place(out, click, i * gap + random.uniform(0, 0.015))
    return out


def sfx_gunshot():
    n = int(0.6 * MSR)
    t = np.arange(n) / MSR
    s = np.random.randn(n).astype(np.float32) * np.exp(-t * 14) * 0.8
    s = lowpass(s, 3500) + np.sin(2 * np.pi * 70 * t).astype(np.float32) * np.exp(-t * 10) * 0.6
    return s.astype(np.float32)


# ---------------------------------------------------------------- composición
def current_scene(scenes, t):
    for i, s in enumerate(scenes):
        if s["t0"] <= t < s["t1"]:
            return s, i
    return scenes[-1], len(scenes) - 1


def compose(scenes, groups, total, draw, bg, fog_col=(110, 120, 130)):
    def frame(t):
        sc, si = current_scene(scenes, t)
        lt = t - sc["t0"]
        img = Image.fromarray(bg).convert("RGBA")
        img.alpha_composite(backlight(sc.get("glow", (120, 30, 30))))
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        draw[sc["kind"]](stage, sc, lt, t)
        if lt < 0.3 and si > 0:
            s = 1.1 - 0.1 * ease_out(lt / 0.3)
            stage = stage.resize((int(W * s), int(H * s)), Image.BILINEAR).crop(
                (int((W * s - W) / 2), int((H * s - H) / 2), int((W * s - W) / 2) + W, int((H * s - H) / 2) + H))
        img.alpha_composite(stage)
        img.alpha_composite(fog_layer(t, sc.get("fog", fog_col), sc.get("fog_a", 60)))
        chip(img, sc["chip"], lt, sc.get("chip_col", RED))
        draw_captions(img, groups, t, y=1360, hi=(255, 70, 60))
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 14, int(W * t / total), H], fill=rgba(RED, 255))
        arr = np.asarray(img.convert("RGB")).astype(np.float32) * VIG
        g = GRAIN[int(t * FPS) % len(GRAIN)]
        arr += np.repeat(np.repeat(g, 2, 0), 2, 1)[..., None]
        arr *= 1.0 - (0.1 if random.Random(int(t * FPS)).random() < 0.05 else 0)
        if si > 0 and lt < 0.14:
            arr = rgb_split(np.clip(arr, 0, 255).astype(np.uint8), 20).astype(np.float32)
            arr = arr * (0.35 + 0.65 * lt / 0.14)
        return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    return frame


def preview_or_render(scenes, frame, total, wav, out, cover_t, cache):
    import os
    import sys
    if len(sys.argv) > 1 and sys.argv[1] == "--preview":
        k = 0
        for sc in scenes:
            for a, b in sc["line_spans"]:
                frame(a + (b - a) * 0.8).save(os.path.join(cache, f"prev_{k:02d}.png"))
                k += 1
        return
    render_video(frame, total, wav, out)
    frame(cover_t).save(out.replace(".mp4", "_portada.png"))
    print("OK", out)
