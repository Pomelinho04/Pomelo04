"""Estética común del canal: escenario de gala, focos, partículas doradas, tarjetas, iconos y música.

Todo se dibuja por código: no se usa ningún logo, captura ni arte oficial de los juegos ni de la gala.
"""
import math
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from engine import *  # noqa

GOLD = (255, 200, 70)
GOLD2 = (255, 228, 140)
DEEP = (120, 70, 10)
WHITE = (255, 255, 255)
RED = (255, 60, 70)
GREEN = (70, 230, 130)
ORANGE = (255, 150, 40)
CYAN = (80, 220, 255)
PURPLE = (170, 90, 255)

BG = vgradient(W, H, [(0, (6, 4, 14)), (0.45, (14, 9, 26)), (0.78, (26, 16, 20)), (1, (4, 3, 6))])
VIG = vignette_mask(0.55)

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


def title(img, text, y, size, col=WHITE, glow=GOLD, appear=1.0, maxw=960, shake=0):
    if appear <= 0:
        return
    f = fit_font(text, maxw, size)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_text(lay, (W / 2 + shake, y + 24 * (1 - appear)), text, f, col, glow=glow, glow_radius=16,
              stroke=4, stroke_fill=(18, 8, 0))
    img.alpha_composite(fade(lay, appear))


# ---------------------------------------------------------------- escenario
def spotlights(t, n_beams=3, col=(255, 230, 170), alpha=55):
    """focos que barren el escenario (dibujados a 1/4 y escalados: barato)"""
    s = 4
    lay = Image.new("RGBA", (W // s, H // s), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i in range(n_beams):
        ox = (W / (n_beams + 1)) * (i + 1) / s
        ang = math.sin(t * 0.6 + i * 2.1) * 0.45 + (i - (n_beams - 1) / 2) * 0.12
        L = 2100 / s
        wdt = 170 / s
        tx, ty = ox + math.sin(ang) * L, -20 / s + math.cos(ang) * L
        px, py = math.cos(ang) * wdt, -math.sin(ang) * wdt
        d.polygon([(ox - 6, -10), (ox + 6, -10), (tx + px, ty + py), (tx - px, ty - py)], fill=(*col, alpha))
    lay = lay.filter(ImageFilter.GaussianBlur(12))
    return lay.resize((W, H), Image.BICUBIC)


def particles(t, n=70, seed=3, col=GOLD2):
    """polvo dorado que sube"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(seed)
    for _ in range(n):
        x0, sp, ph, r = rnd.uniform(0, W), rnd.uniform(40, 140), rnd.uniform(0, 1), rnd.uniform(2, 6)
        y = H - ((ph * H + t * sp) % (H + 100))
        x = x0 + 30 * math.sin(t * 0.8 + ph * 9)
        a = int(200 * (0.5 + 0.5 * math.sin(t * 3 + ph * 20)))
        d.ellipse([x - r, y - r, x + r, y + r], fill=(*col, a))
    return lay


def stage_floor():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([-300, 1560, W + 300, 2300], fill=(60, 36, 12, 200))
    d.ellipse([60, 1600, W - 60, 1900], fill=(140, 90, 30, 110))
    return lay.filter(ImageFilter.GaussianBlur(40))


def trophy(cx, cy, s=1.0):
    """trofeo genérico: estrella dorada sobre columna (no es la estatuilla de ninguna gala)"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    pts = []
    for k in range(10):
        r = (150 if k % 2 == 0 else 62) * s
        a = -math.pi / 2 + k * math.pi / 5
        pts.append((cx + r * math.cos(a), cy - 170 * s + r * math.sin(a)))
    d.polygon(pts, fill=(*GOLD, 255))
    inner = [(cx + (p[0] - cx) * 0.62, cy - 170 * s + (p[1] - (cy - 170 * s)) * 0.62) for p in pts]
    d.polygon(inner, fill=(*GOLD2, 255))
    d.polygon([(cx - 26 * s, cy - 40 * s), (cx + 26 * s, cy - 40 * s), (cx + 40 * s, cy + 150 * s), (cx - 40 * s, cy + 150 * s)],
              fill=(210, 150, 40, 255))
    d.rounded_rectangle([cx - 110 * s, cy + 150 * s, cx + 110 * s, cy + 210 * s], radius=10 * s, fill=(40, 26, 10, 255))
    d.rounded_rectangle([cx - 140 * s, cy + 205 * s, cx + 140 * s, cy + 260 * s], radius=10 * s, fill=(28, 18, 8, 255))
    d.line([(cx - 90 * s, cy + 180 * s), (cx + 90 * s, cy + 180 * s)], fill=(*GOLD, 255), width=max(2, int(4 * s)))
    return neon_glow_layer(lay, 30, 1)


def base_frame(t, beams=3, beam_col=(255, 230, 170), particles_on=True):
    img = Image.fromarray(BG).convert("RGBA")
    img.alpha_composite(spotlights(t, beams, beam_col))
    img.alpha_composite(cached("floor", stage_floor))
    if particles_on:
        img.alpha_composite(particles(t))
    return img


# ---------------------------------------------------------------- piezas de interfaz
def chip(img, text, lt, col=GOLD, fg=(20, 12, 0)):
    a = ease_out(lt / 0.35)
    f = font(40, "ExtraBold")
    w = f.getlength(text) + 64
    y = 250 - 30 * (1 - a)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([W / 2 - w / 2, y - 34, W / 2 + w / 2, y + 34], radius=34, fill=rgba(col, int(240 * a)))
    d.text((W / 2, y), text, font=f, fill=(*fg, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


def badge(img, text, x, y, col, appear=1.0, size=40, rot=-6):
    """sello tipo «CONFIRMADO» / «RUMOR» con rebote"""
    if appear <= 0:
        return
    f = font(size, "Black")
    w, h = int(f.getlength(text) + 60), size + 44
    lay = Image.new("RGBA", (w + 40, h + 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([20, 20, 20 + w, 20 + h], radius=14, fill=(10, 8, 12, 230), outline=rgba(col, 255), width=6)
    d.text((20 + w / 2, 20 + h / 2), text, font=f, fill=rgba(col, 255), anchor="mm")
    sc = 0.4 + 0.6 * ease_back(appear)
    lay = lay.rotate(rot, resample=Image.BICUBIC, expand=True)
    lay = lay.resize((max(1, int(lay.width * sc)), max(1, int(lay.height * sc))), Image.BICUBIC)
    lay = fade(lay, clamp(appear * 3))
    img.alpha_composite(lay, (int(x - lay.width / 2), int(y - lay.height / 2)))


def big_number(img, n, lt, col=GOLD):
    """«#5» gigante que cae con rebote y se queda arriba a la izquierda"""
    a = ease_back(lt / 0.5)
    f = font(int(150 + 30 * (1 - clamp(lt / 0.5))), "Black")
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_text(lay, (190, 410 - 80 * (1 - a)), f"#{n}", f, WHITE, glow=col, glow_radius=20, stroke=6, stroke_fill=(30, 15, 0))
    img.alpha_composite(fade(lay, clamp(lt / 0.2)))


def follow_button(img, k, col=GOLD, y=1150, text="SÍGUEME  +"):
    s = 1 + 0.06 * math.sin(k * 8)
    b = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(b)
    w, h = 540 * s, 130 * s
    bd.rounded_rectangle([540 - w / 2, y - h / 2, 540 + w / 2, y + h / 2], radius=65, fill=rgba(col, 255))
    bd.text((540, y), text, font=font(int(68 * s), "Black"), fill=(20, 12, 0, 255), anchor="mm")
    img.alpha_composite(neon_glow_layer(b, 20, 1))


def panel(d, box, col, a=1.0, fill=(12, 9, 16), width=5, radius=28):
    d.rounded_rectangle(box, radius=radius, fill=(*fill, int(235 * a)), outline=rgba(col, int(255 * a)), width=width)


# ---------------------------------------------------------------- iconos (motivos abstractos, sin arte oficial)
def icon_gems(t, cx, cy, s=1.0):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    cols = [(200, 90, 255), (60, 220, 120), (255, 200, 60), (255, 80, 120), (80, 170, 255)]
    rnd = random.Random(5)
    for i in range(9):
        ang = t * 0.9 + i * 2 * math.pi / 9
        r = (210 + 40 * math.sin(t * 2 + i)) * s
        x, y = cx + math.cos(ang) * r, cy + math.sin(ang) * r * 0.55
        g = (36 + rnd.uniform(0, 18)) * s * (0.8 + 0.2 * math.sin(ang))
        c = cols[i % len(cols)]
        d.polygon([(x, y - g * 1.3), (x + g, y - g * 0.2), (x, y + g * 1.3), (x - g, y - g * 0.2)], fill=(*c, 255))
        d.polygon([(x, y - g * 1.3), (x + g * 0.45, y - g * 0.2), (x, y + g * 0.3), (x - g * 0.45, y - g * 0.2)],
                  fill=(255, 255, 255, 120))
    # llama morada en el centro
    for k in range(6):
        fl = 1 - k / 6
        w = 110 * s * fl
        hh = (230 + 30 * math.sin(t * 9 + k)) * s * fl
        d.polygon([(cx - w, cy + 80 * s), (cx + w, cy + 80 * s), (cx + 20 * s * math.sin(t * 7 + k), cy + 80 * s - hh)],
                  fill=(150 + 20 * k, 60 + 25 * k, 255, 120 + 20 * k))
    return neon_glow_layer(lay, 18, 1)


def icon_saber(t, cx, cy, ang, col, length=520, s=1.0, ignite=1.0):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    dx, dy = math.cos(ang), math.sin(ang)
    hx, hy = cx - dx * 90 * s, cy - dy * 90 * s
    L = length * s * ease_out(ignite)
    flick = 1 + 0.06 * math.sin(t * 40)
    d.line([(cx, cy), (cx + dx * L, cy + dy * L)], fill=(*col, 255), width=int(34 * s * flick))
    d.line([(cx, cy), (cx + dx * L, cy + dy * L)], fill=(255, 255, 255, 255), width=int(12 * s))
    glow = neon_glow_layer(lay, 22, 2)
    h = ImageDraw.Draw(glow)
    h.line([(hx, hy), (cx, cy)], fill=(150, 150, 160, 255), width=int(40 * s))
    for k in range(4):
        px, py = hx + dx * (20 + k * 18) * s, hy + dy * (20 + k * 18) * s
        h.line([(px - dy * 22 * s, py + dx * 22 * s), (px + dy * 22 * s, py - dx * 22 * s)], fill=(40, 40, 46, 255), width=int(6 * s))
    return glow


def starfield(t, n=140, seed=9, speed=60):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(seed)
    for _ in range(n):
        x, y0, z = rnd.uniform(0, W), rnd.uniform(0, H), rnd.uniform(0.3, 1)
        y = (y0 + t * speed * z) % H
        r = 1.5 + 2.5 * z
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, int(120 + 135 * z)))
    return lay


def icon_witcher(t, cx, cy, s=1.0):
    """bosque nevado, ojos felinos que brillan y una espada"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(14)
    for i in range(12):
        x = cx - 480 + i * 88 + rnd.uniform(-20, 20)
        hgt = rnd.uniform(260, 420) * s
        base = cy + 260 * s
        d.polygon([(x - 70 * s, base), (x, base - hgt), (x + 70 * s, base)], fill=(16, 22, 30, 255))
    blink = 1.0 if (t % 3.2) > 0.15 else 0.1
    for ex in (-70, 70):
        x, y = cx + ex * s, cy - 40 * s
        d.ellipse([x - 46 * s, y - 20 * s * blink, x + 46 * s, y + 20 * s * blink], fill=(255, 210, 60, 255))
        d.ellipse([x - 7 * s, y - 18 * s * blink, x + 7 * s, y + 18 * s * blink], fill=(10, 6, 0, 255))
    out = neon_glow_layer(lay, 14, 1)
    od = ImageDraw.Draw(out)
    for _ in range(70):  # nieve
        x, y0 = rnd.uniform(0, W), rnd.uniform(0, H)
        y = (y0 + t * 80) % H
        x += 20 * math.sin(t + y0)
        od.ellipse([x - 3, y - 3, x + 3, y + 3], fill=(230, 240, 255, 200))
    return out


def icon_mech(t, cx, cy, s=1.0, lights=1.0):
    """silueta de armadura mecánica con luces fantasmales azules"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    dark = (14, 16, 24, 255)
    edge = (60, 70, 90, 255)
    bob = 8 * math.sin(t * 1.4) * s
    y = cy + bob
    # piernas
    for side in (-1, 1):
        d.polygon([(cx + side * 40 * s, y + 120 * s), (cx + side * 120 * s, y + 120 * s),
                   (cx + side * 150 * s, y + 300 * s), (cx + side * 90 * s, y + 440 * s),
                   (cx + side * 30 * s, y + 440 * s), (cx + side * 60 * s, y + 300 * s)], fill=dark, outline=edge)
    # torso
    d.polygon([(cx - 170 * s, y - 120 * s), (cx + 170 * s, y - 120 * s), (cx + 130 * s, y + 130 * s), (cx - 130 * s, y + 130 * s)],
              fill=dark, outline=edge)
    # hombros
    for side in (-1, 1):
        d.polygon([(cx + side * 150 * s, y - 150 * s), (cx + side * 280 * s, y - 110 * s),
                   (cx + side * 260 * s, y - 10 * s), (cx + side * 150 * s, y - 30 * s)], fill=dark, outline=edge)
        d.polygon([(cx + side * 210 * s, y - 20 * s), (cx + side * 260 * s, y - 20 * s),
                   (cx + side * 250 * s, y + 230 * s), (cx + side * 200 * s, y + 230 * s)], fill=dark, outline=edge)
    # cabeza
    d.polygon([(cx - 55 * s, y - 230 * s), (cx + 55 * s, y - 230 * s), (cx + 70 * s, y - 130 * s), (cx - 70 * s, y - 130 * s)],
              fill=dark, outline=edge)
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    g = ImageDraw.Draw(glow)
    pulse = (0.6 + 0.4 * math.sin(t * 3)) * lights
    c = (120, 220, 255, int(255 * pulse))
    g.rectangle([cx - 48 * s, y - 190 * s, cx + 48 * s, y - 172 * s], fill=c)
    g.ellipse([cx - 34 * s, y - 34 * s, cx + 34 * s, y + 34 * s], fill=c)
    for side in (-1, 1):
        g.ellipse([cx + side * 215 * s - 14 * s, y - 80 * s - 14 * s, cx + side * 215 * s + 14 * s, y - 80 * s + 14 * s], fill=c)
        g.line([(cx + side * 100 * s, y + 320 * s), (cx + side * 80 * s, y + 400 * s)], fill=c, width=int(8 * s))
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.alpha_composite(neon_glow_layer(glow, 26, 2))
    out.alpha_composite(lay)
    out.alpha_composite(neon_glow_layer(glow, 8, 1))
    return out


def icon_iris(t, cx, cy, s=1.0):
    """cañón en espiral estilo cine de espías"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    R = 200 * s
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(30, 30, 34, 255))
    for k in range(10):
        a0 = t * 0.8 + k * 2 * math.pi / 10
        pts = []
        for j in range(12):
            r = R * (1 - j / 12)
            a = a0 + j * 0.12
            pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
        d.line(pts, fill=(80, 80, 90, 255), width=int(6 * s))
    d.ellipse([cx - R * 0.35, cy - R * 0.35, cx + R * 0.35, cy + R * 0.35], fill=(240, 240, 240, 255))
    d.ellipse([cx - R, cy - R, cx + R, cy + R], outline=(200, 200, 210, 255), width=int(8 * s))
    return lay


def icon_rings(t, cx, cy, s=1.0, col=(255, 70, 70)):
    """ondas de resonancia"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for k in range(5):
        ph = (t * 0.6 + k / 5) % 1
        r = 30 * s + ph * 200 * s
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(*col, int(255 * (1 - ph))), width=int(8 * s))
    d.polygon([(cx - 40 * s, cy - 40 * s), (cx + 40 * s, cy - 40 * s), (cx, cy + 40 * s)], fill=(*col, 255))
    return neon_glow_layer(lay, 12, 1)


def icon_sunset(t, cx, cy, s=1.0):
    """sol de atardecer con palmeras (tono «Vice»)"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    R = 170 * s
    for k in range(int(R)):
        f = k / R
        c = (255, int(80 + 120 * f), int(160 - 100 * f), 255)
        yy = cy - R + 2 * k
        hw = math.sqrt(max(0, R * R - (yy - cy) ** 2))
        if (k // int(12 * s + 1)) % 3 != 2 or f < 0.5:
            d.line([(cx - hw, yy), (cx + hw, yy)], fill=c, width=2)
    for side, h in ((-1, 300), (1, 240)):
        bx = cx + side * 170 * s
        sway = math.sin(t * 1.5 + side) * 10 * s
        d.line([(bx, cy + 180 * s), (bx + sway, cy + 180 * s - h * s)], fill=(20, 8, 24, 255), width=int(14 * s))
        tx, ty = bx + sway, cy + 180 * s - h * s
        for a in range(6):
            ang = -math.pi / 2 + (a - 2.5) * 0.55
            d.line([(tx, ty), (tx + math.cos(ang) * 110 * s, ty + math.sin(ang) * 50 * s + 40 * s)], fill=(20, 8, 24, 255),
                   width=int(12 * s))
    return lay


def icon_brush(t, cx, cy, s=1.0, k=1.0):
    """trazo de tinta con hoja (wuxia)"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    n = int(40 * ease_out(k))
    for i in range(n):
        f = i / 40
        x = cx - 240 * s + f * 480 * s
        y = cy + 90 * s - math.sin(f * math.pi) * 150 * s + f * 30 * s
        r = (34 * math.sin(f * math.pi) + 6) * s
        d.ellipse([x - r, y - r, x + r, y + r], fill=(235, 235, 240, 255))
    d.line([(cx - 120 * s, cy + 180 * s), (cx + 180 * s, cy - 160 * s)], fill=(200, 30, 40, 255), width=int(10 * s))
    return neon_glow_layer(lay, 10, 1)


def icon_heartbeat(t, cx, cy, s=1.0, col=(255, 40, 50)):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    pts = []
    for i in range(80):
        f = i / 79
        x = cx - 260 * s + f * 520 * s
        ph = (f * 2 - t * 1.2) % 1
        y = cy
        if 0.40 < ph < 0.44:
            y -= 140 * s
        elif 0.44 < ph < 0.48:
            y += 90 * s
        elif 0.36 < ph < 0.40:
            y += 20 * s
        pts.append((x, y))
    d.line(pts, fill=(*col, 255), width=int(10 * s), joint="curve")
    return neon_glow_layer(lay, 14, 2)


def icon_ocarina(t, cx, cy, s=1.0):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([cx - 190 * s, cy - 110 * s, cx + 170 * s, cy + 110 * s], fill=(60, 120, 230, 255))
    d.polygon([(cx + 140 * s, cy - 40 * s), (cx + 260 * s, cy - 70 * s), (cx + 260 * s, cy - 10 * s), (cx + 150 * s, cy + 20 * s)],
              fill=(60, 120, 230, 255))
    d.ellipse([cx - 150 * s, cy - 90 * s, cx + 40 * s, cy - 10 * s], fill=(140, 190, 255, 160))
    for hx, hy in ((-90, 20), (-30, 40), (30, 40), (90, 20), (-60, -40), (60, -40)):
        d.ellipse([cx + (hx - 14) * s, cy + (hy - 14) * s, cx + (hx + 14) * s, cy + (hy + 14) * s], fill=(10, 20, 50, 255))
    out = neon_glow_layer(lay, 16, 1)
    od = ImageDraw.Draw(out)
    for i in range(3):  # notas que salen
        ph = (t * 0.5 + i / 3) % 1
        x, y = cx + 260 * s + ph * 150 * s, cy - 80 * s - ph * 260 * s + 20 * math.sin(t * 4 + i)
        a = int(255 * (1 - ph))
        od.ellipse([x - 20 * s, y - 14 * s, x + 20 * s, y + 14 * s], fill=(255, 255, 255, a))
        od.line([(x + 18 * s, y), (x + 18 * s, y - 80 * s)], fill=(255, 255, 255, a), width=int(6 * s))
    return out


# ---------------------------------------------------------------- música de gala (original, sintetizada)
def gala_music(total, bpm=116, seed=1):
    rng = np.random.RandomState(seed)
    n = int(total * MSR) + MSR
    out = np.zeros(n, dtype=np.float32)
    beat = 60 / bpm
    bar = beat * 4
    prog = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]  # Am F C G
    # pad de cuerdas (sierras desafinadas, filtradas)
    t0 = 0.0
    i = 0
    while t0 < total + bar:
        chord = prog[i % 4]
        m = int(bar * MSR)
        seg = np.zeros(m, dtype=np.float32)
        for note in chord:
            for dt in (-0.004, 0.0, 0.005):
                seg += osc_saw(note_hz(note), m, dt) * 0.03
        seg += osc_saw(note_hz(chord[0] - 24), m) * 0.06  # bajo
        seg = lowpass(seg, 1500) * adsr(m, 0.25, 0.4, 0.8, 0.3)
        place(out, seg, t0)
        # metales: golpe al inicio de cada compás
        k = int(0.45 * MSR)
        st = np.zeros(k, dtype=np.float32)
        for note in chord:
            st += osc_saw(note_hz(note + 12), k, 0.002) * 0.05
        st = lowpass(st, 2600) * adsr(k, 0.01, 0.15, 0.4, 0.2)
        place(out, st, t0)
        t0 += bar
        i += 1
    # batería
    kt = np.arange(int(0.3 * MSR)) / MSR
    kick = (np.sin(2 * np.pi * np.cumsum(60 + 120 * np.exp(-kt * 30)) / MSR) * np.exp(-kt * 9) * 0.55).astype(np.float32)
    sn_n = int(0.22 * MSR)
    snare = (lowpass(rng.randn(sn_n).astype(np.float32), 5000) * np.exp(-np.arange(sn_n) / MSR * 18) * 0.28)
    hh_n = int(0.05 * MSR)
    hat = (rng.randn(hh_n).astype(np.float32) * np.exp(-np.arange(hh_n) / MSR * 80) * 0.07)
    hat = hat - lowpass(hat, 6000)
    b = 0.0
    j = 0
    while b < total:
        if j % 4 in (0, 2) or (j % 8 == 7):
            place(out, kick, b)
        if j % 4 in (1, 3):
            place(out, snare, b)
        place(out, hat, b)
        place(out, hat, b + beat / 2, 0.6)
        b += beat
        j += 1
    return out[: int(total * MSR)]


def sfx_shimmer(dur=1.2):
    """brillo de campanitas (aparición del trofeo / revelación)"""
    n = int(dur * MSR)
    t = np.arange(n) / MSR
    s = np.zeros(n, dtype=np.float32)
    for k, m in enumerate((84, 88, 91, 96, 100)):
        d0 = k * 0.06
        env = np.where(t > d0, np.exp(-(t - d0) * 4), 0)
        s += (np.sin(2 * np.pi * note_hz(m) * t) * env * 0.09).astype(np.float32)
    return s


def sfx_drumroll(dur=1.4):
    n = int(dur * MSR)
    out = np.zeros(n, dtype=np.float32)
    k = 0.0
    step = 0.06
    while k < dur:
        m = int(0.05 * MSR)
        hit = (np.random.randn(m).astype(np.float32) * np.exp(-np.arange(m) / MSR * 50) * 0.18 * (0.3 + 0.7 * k / dur))
        place(out, lowpass(hit, 3000), k)
        k += step
    return out


def finish(img, t, total, groups, sc, si, lt, chip_col=GOLD):
    """capa final común: chip, subtítulos, barra de progreso, viñeta y transición"""
    chip(img, sc["chip"], lt, col=sc.get("chip_col", chip_col))
    draw_captions(img, groups, t, y=1340, hi=GOLD)
    d = ImageDraw.Draw(img)
    d.rectangle([0, H - 14, int(W * t / total), H], fill=rgba(GOLD, 255))
    arr = np.asarray(img.convert("RGB")).astype(np.float32) * VIG
    if si > 0 and lt < 0.16:
        flash = 1 - lt / 0.16
        arr = rgb_split(np.clip(arr, 0, 255).astype(np.uint8), int(18 * flash)).astype(np.float32)
        arr = arr + 140 * flash
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


def zoom_in(stage, lt, si):
    if lt < 0.25 and si > 0:
        s = 1.1 - 0.1 * ease_out(lt / 0.25)
        stage = stage.resize((int(W * s), int(H * s)), Image.BILINEAR).crop(
            (int((W * s - W) / 2), int((H * s - H) / 2), int((W * s - W) / 2) + W, int((H * s - H) / 2) + H))
    return stage


def current_scene(scenes, t):
    for i, s in enumerate(scenes):
        if s["t0"] <= t < s["t1"]:
            return s, i
    return scenes[-1], len(scenes) - 1
