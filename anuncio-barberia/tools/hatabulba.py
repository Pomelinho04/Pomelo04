"""Anuncio de HATABULBA (barbería): clips grabados + clips animados propios (logo, servicios, precios, ventajas, cierre).

Uso:  python3 hatabulba.py /ruta/al/video.mp4 [--preview]
Todos los datos del negocio están en el bloque NEGOCIO: cámbialos y vuelve a ejecutar.
"""
import hashlib
import math
import os
import random
import subprocess
import sys

import numpy as np
import soundfile as sf
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from engine import *  # noqa
from engine import _weight

# ------------------------------------------------------------------ NEGOCIO (edita aquí)
NEGOCIO = dict(
    nombre="HATABULBA",
    voz_nombre="Atabúlba",            # cómo lo pronuncia la voz
    tipo="BARBER SHOP",
    lema="Tu estilo, en buenas manos",
    instagram="@hatabulba",
    telefono="",                      # p. ej. "600 123 456" (vacío = no se muestra)
    direccion="",                     # p. ej. "C/ Mayor 12 · Madrid"
    horario=[("LUN – VIE", "10:00 – 21:00"), ("SÁBADO", "10:00 – 15:00")],
    servicios=[("Corte", "12 €"), ("Degradado / fade", "14 €"), ("Barba", "8 €"),
               ("Corte + barba", "18 €"), ("Cejas", "4 €"), ("Masaje capilar", "GRATIS*")],
    nota_precios="*con cualquier corte",
)

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "videos")
CACHE = os.path.join(ROOT, ".cache", "hatabulba")
VOICE_ID, SPEED = "em_alex", 1.04

NEON = (255, 138, 36)       # naranja neón (como las luces del local)
NEON2 = (255, 70, 110)      # rosa neón
CREAM = (248, 238, 220)
GOLD = (226, 182, 100)
INK = (12, 10, 9)
POLE_R, POLE_B = (205, 30, 40), (30, 70, 175)

N = NEGOCIO["voz_nombre"]
# kind, texto en pantalla (subtítulo), texto que lee la voz, opciones
SCENES = [
    dict(kind="logo", cap="Bienvenido a Hatabulba.", vo=f"Bienvenido a {N}.", min=3.0),
    dict(kind="shot", cap="Aquí no vienes solo a cortarte el pelo…", vo="Aquí no vienes solo a cortarte el pelo...",
         src=0.4, focus=(560, 760), label="NO ES SOLO UN CORTE", min=3.0),
    dict(kind="shot", cap="…vienes a desconectar.", vo="vienes a desconectar.", src=13.0, focus=(560, 900),
         label="MASAJE CAPILAR INCLUIDO", freeze=True, min=3.0),
    dict(kind="tools", cap="Degradados, barba, diseños y cejas, a tu manera.",
         vo="Degradados, barba, diseños y cejas, a tu manera.", min=3.6),
    dict(kind="shot", cap="Cuidamos cada detalle…", vo="Cuidamos cada detalle...", src=18.0, focus=(620, 760),
         label="CADA DETALLE CUENTA", min=2.8),
    dict(kind="shot", cap="…para que salgas como nuevo.", vo="para que salgas como nuevo.", src=21.6, focus=(540, 820),
         label="SALES COMO NUEVO", min=3.0),
    dict(kind="menu", cap="Precios claros, sin sorpresas.", vo="Precios claros, sin sorpresas.", min=4.6),
    dict(kind="why", cap="Con cita, sin esperas y con el mejor ambiente.", vo="Con cita, sin esperas, y con el mejor ambiente.",
         min=3.8),
    dict(kind="end", cap=f"Hatabulba. Reserva tu cita por Instagram.", vo=f"{N}. Reserva tu cita por Instagram.", min=5.2),
]
LEAD = 0.25   # la voz entra un poco después del corte


# ------------------------------------------------------------------ utilidades
def fade(lay, a):
    if a >= 1:
        return lay
    arr = np.array(lay)
    arr[:, :, 3] = (arr[:, :, 3] * max(0.0, a)).astype(np.uint8)
    return Image.fromarray(arr)


_static = {}


def cached(key, fn):
    if key not in _static:
        _static[key] = fn()
    return _static[key]


def pole_stripe(w, h, t, speed=140, period=90, ang=True):
    img = Image.new("RGBA", (max(1, w), max(1, h)), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    off = (t * speed) % period
    cols = [POLE_R, (250, 250, 250), POLE_B, (250, 250, 250)]
    x = -h - period + off
    k = 0
    while x < w + h:
        d.polygon([(x, h), (x + h, 0), (x + h + period / 4, 0), (x + period / 4, h)], fill=(*cols[k % 4], 255))
        x += period / 4
        k += 1
    return img


def neon_text(img, xy, text, size, col=NEON, weight="Black", flicker=1.0, anchor="mm", maxw=980):
    f = fit_font(text, maxw, size, weight)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_text(lay, xy, text, f, (255, 250, 240), glow=col, glow_radius=16, anchor=anchor, stroke=2, stroke_fill=col)
    img.alpha_composite(fade(lay, flicker))


# ------------------------------------------------------------------ vídeo original
class Source:
    def __init__(self, path):
        self.path = path
        cmd = ["ffmpeg", "-v", "error", "-i", path, "-vf",
               f"fps={FPS},scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}",
               "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
        self.p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.idx, self.cur = -1, None

    def frame(self, i):
        n = W * H * 3
        while self.idx < i:
            buf = self.p.stdout.read(n)
            if len(buf) < n:
                break
            self.cur = np.frombuffer(buf, dtype=np.uint8).reshape(H, W, 3)
            self.idx += 1
        return self.cur


def still(path, t):
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-ss", str(t), "-i", path, "-frames:v", "1", "-vf",
                                   f"scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}",
                                   "-f", "rawvideo", "-pix_fmt", "rgb24", "-"])
    return np.frombuffer(raw, dtype=np.uint8).reshape(H, W, 3)


def grade(arr):
    a = arr.astype(np.float32) / 255
    a = np.clip((a - 0.5) * 1.14 + 0.5, 0, 1) ** 1.06
    a[..., 0] *= 1.06
    a[..., 2] *= 0.92
    lum = a.mean(axis=2, keepdims=True)
    a = lum + (a - lum) * 0.95
    return np.clip(a * 255, 0, 255)


VIG = vignette_mask(0.5)


# ------------------------------------------------------------------ piezas de marca
def logo(t, cx, cy, s=1.0, k=10.0):
    """insignia: anillo, H con tijeras cruzadas y franja de barbero"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    R = 230 * s
    p = clamp(k / 0.8)
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(*INK, int(235 * clamp(k / 0.3))))
    if p > 0:
        d.arc([cx - R, cy - R, cx + R, cy + R], -90, -90 + 360 * ease_out(p), fill=(*NEON, 255), width=int(12 * s))
        d.arc([cx - R + 26 * s, cy - R + 26 * s, cx + R - 26 * s, cy + R - 26 * s], 90, 90 + 360 * ease_out(p),
              fill=(*GOLD, 255), width=int(4 * s))
    hk = ease_back((k - 0.3) / 0.5)
    if hk > 0:
        f = font(int(300 * s * hk) + 1, "Black")
        d.text((cx, cy - 6 * s), "H", font=f, fill=(*CREAM, 255), anchor="mm")
    # tijeras cruzando la H
    sk = clamp((k - 0.6) / 0.4)
    if sk > 0:
        op = 0.12 + 0.28 * abs(math.sin(min(k, 2.0) * 9)) * (1 - clamp((k - 1.6) / 0.4))
        for side in (-1, 1):
            a = math.pi / 4 + side * op
            dx, dy = math.cos(a), math.sin(a)
            L = 190 * s * sk
            px, py = -dy * 22 * s * side, dx * 22 * s * side
            d.polygon([(cx + px, cy + py), (cx - px * 0.3, cy - py * 0.3), (cx + dx * L, cy + dy * L)], fill=(*NEON, 255))
            hx, hy = cx - dx * 95 * s * sk, cy - dy * 95 * s * sk
            d.line([(cx, cy), (hx, hy)], fill=(*NEON, 255), width=int(14 * s))
            r = 30 * s * sk
            d.ellipse([hx - r, hy - r, hx + r, hy + r], outline=(*NEON, 255), width=int(12 * s))
        d.ellipse([cx - 10 * s, cy - 10 * s, cx + 10 * s, cy + 10 * s], fill=(*GOLD, 255))
    out = neon_glow_layer(lay, int(18 * s), 1)
    return out


def chip(img, text, x, y, k, col=NEON, size=46):
    if k <= 0:
        return
    a = ease_back(k / 0.35)
    f = font(size, "Black")
    w = f.getlength(text) + 56
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    hw, hh = w / 2 * a, 46 * a
    d.rounded_rectangle([x - hw, y - hh, x + hw, y + hh], radius=int(hh) + 1, fill=(*INK, 235), outline=(*col, 255), width=5)
    if a > 0.7:
        d.text((x, y), text, font=f, fill=(*CREAM, 255), anchor="mm")
    img.alpha_composite(neon_glow_layer(lay, 10, 1))


def label(img, text, k, y=1500):
    if k <= 0:
        return
    a = ease_out(k / 0.35)
    f = fit_font(text, 820, 78)
    tw = f.getlength(text)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    x = W / 2 - 160 * (1 - a)
    pad = 36
    d.rectangle([x - tw / 2 - pad, y - 66, x + tw / 2 + pad, y + 66], fill=(*INK, int(228 * a)))
    d.rectangle([x - tw / 2 - pad, y - 66, x - tw / 2 - pad + 10, y + 66], fill=(*NEON, int(255 * a)))
    lay.alpha_composite(pole_stripe(int(tw + 2 * pad), 14, k), (int(x - tw / 2 - pad), int(y + 66)))
    d.text((x, y), text, font=f, fill=(*CREAM, int(255 * a)), anchor="mm")
    img.alpha_composite(fade(lay, clamp(k / 0.15)))


def corner_badge(img, t):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([60, 120, 150, 210], fill=(*INK, 220), outline=(*NEON, 255), width=4)
    d.text((105, 163), "H", font=font(56, "Black"), fill=(*CREAM, 255), anchor="mm")
    d.text((170, 152), NEGOCIO["nombre"], font=font(38, "Black"), fill=(*CREAM, 255), anchor="lm",
           stroke_width=3, stroke_fill=(0, 0, 0, 200))
    d.text((170, 190), NEGOCIO["tipo"], font=font(24, "Bold"), fill=(*NEON, 255), anchor="lm",
           stroke_width=2, stroke_fill=(0, 0, 0, 200))
    img.alpha_composite(lay)


def stripe_wipe(img, k):
    """transición: banda diagonal de barbero que barre la pantalla"""
    if not (0 <= k < 1):
        return
    band = pole_stripe(W * 2, 300, k * 3, speed=400, period=140)
    band = band.rotate(28, expand=True, resample=Image.BICUBIC)
    x = int(-band.width + (W + band.width) * ease_in_out(k))
    img.alpha_composite(band, (x, int(H / 2 - band.height / 2)))


# ------------------------------------------------------------------ iconos
def icon_clipper(d, cx, cy, s, col):
    d.rounded_rectangle([cx - 55 * s, cy - 150 * s, cx + 55 * s, cy + 140 * s], radius=int(45 * s), fill=col)
    d.rectangle([cx - 62 * s, cy - 175 * s, cx + 62 * s, cy - 145 * s], fill=(*CREAM, 255))
    for i in range(9):
        x = cx - 56 * s + i * 14 * s
        d.line([(x, cy - 175 * s), (x, cy - 190 * s)], fill=(*CREAM, 255), width=max(2, int(5 * s)))
    d.ellipse([cx - 16 * s, cy - 40 * s, cx + 16 * s, cy - 8 * s], fill=(*INK, 255))


def icon_razor(d, cx, cy, s, col):
    d.rounded_rectangle([cx - 25 * s, cy - 10 * s, cx + 25 * s, cy + 190 * s], radius=int(20 * s), fill=col)
    d.polygon([(cx - 22 * s, cy - 10 * s), (cx + 22 * s, cy - 10 * s), (cx + 80 * s, cy - 180 * s), (cx + 10 * s, cy - 190 * s)],
              fill=(*CREAM, 255))
    d.ellipse([cx - 8 * s, cy - 2 * s, cx + 8 * s, cy + 14 * s], fill=(*INK, 255))


def icon_comb(d, cx, cy, s, col):
    d.rounded_rectangle([cx - 160 * s, cy - 40 * s, cx + 160 * s, cy], radius=int(14 * s), fill=col)
    for i in range(18):
        x = cx - 150 * s + i * 17.5 * s
        d.rectangle([x, cy, x + 8 * s, cy + (90 if i % 3 else 70) * s], fill=col)


def icon_clock(d, cx, cy, s, col, t):
    d.ellipse([cx - 80 * s, cy - 80 * s, cx + 80 * s, cy + 80 * s], outline=col, width=int(12 * s))
    a = t * 4
    d.line([(cx, cy), (cx + math.cos(a) * 55 * s, cy + math.sin(a) * 55 * s)], fill=col, width=int(10 * s))
    d.line([(cx, cy), (cx, cy - 40 * s)], fill=col, width=int(10 * s))


def icon_hand(d, cx, cy, s, col):
    d.rounded_rectangle([cx - 60 * s, cy - 20 * s, cx + 60 * s, cy + 90 * s], radius=int(30 * s), fill=col)
    for i, h in enumerate((90, 115, 110, 90)):
        x = cx - 55 * s + i * 30 * s
        d.rounded_rectangle([x, cy - h * s, x + 24 * s, cy], radius=int(12 * s), fill=col)
    d.rounded_rectangle([cx + 50 * s, cy - 10 * s, cx + 100 * s, cy + 20 * s], radius=int(14 * s), fill=col)


def icon_star(d, cx, cy, s, col):
    pts = []
    for k in range(10):
        r = (90 if k % 2 == 0 else 38) * s
        a = -math.pi / 2 + k * math.pi / 5
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    d.polygon(pts, fill=col)


# ------------------------------------------------------------------ escenas generadas
def bg_place(img, t, dark=0.72):
    """fondo de las escenas animadas: el local desenfocado + tono oscuro"""
    img.alpha_composite(cached("bgimg", lambda: Image.fromarray(BG_STILL).filter(ImageFilter.GaussianBlur(26)).convert("RGBA")))
    img.alpha_composite(Image.new("RGBA", (W, H), (*INK, int(255 * dark))))
    # destellos de neón que respiran
    lay = Image.new("RGBA", (W // 4, H // 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (x, y, c) in enumerate(((60, 90, NEON), (220, 380, NEON2), (40, 420, NEON))):
        r = 70 + 12 * math.sin(t * 1.3 + i * 2)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(*c, 55))
    img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(20)).resize((W, H), Image.BICUBIC))


def s_logo(img, sc, lt, t):
    bg_place(img, t, 0.8)
    img.alpha_composite(logo(t, 540, 760, 1.25, lt))
    fl = 1.0 if lt > 1.2 else (0.3 if int(lt * 20) % 3 == 0 else 1.0)
    name = NEGOCIO["nombre"]
    n = int(len(name) * clamp((lt - 0.8) / 0.6))
    if n:
        neon_text(img, (540, 1130), name[:n], 150, NEON, flicker=fl if lt > 0.8 else 0)
    if lt > 1.4:
        a = ease_out((lt - 1.4) / 0.4)
        w = int(700 * a)
        img.alpha_composite(pole_stripe(w, 16, t), (540 - w // 2, 1225))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(lay).text((540, 1300), NEGOCIO["tipo"], font=font(54, "Bold"), fill=(*CREAM, int(255 * a)), anchor="mm")
        img.alpha_composite(lay)


def s_tools(img, sc, lt, t):
    bg_place(img, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    items = [(icon_clipper, 250), (icon_razor, 540), (icon_comb, 830)]
    for i, (fn, x) in enumerate(items):
        a = ease_back((lt - 0.1 - i * 0.18) / 0.45)
        if a <= 0:
            continue
        y = 720 + 14 * math.sin(t * 2 + i) + 120 * (1 - a)
        fn(d, x, y, 0.95 * a, (*NEON, 255))
    img.alpha_composite(neon_glow_layer(lay, 14, 1))
    neon_text(img, (540, 430), "SERVICIOS", 96, NEON2, flicker=clamp(lt / 0.3))
    words = ["DEGRADADOS", "BARBA", "DISEÑOS", "CEJAS"]
    a0, a1 = sc["vo_span"]
    for i, wd in enumerate(words):
        k = t - (a0 + (a1 - a0) * i * 0.2)
        x = 300 if i % 2 == 0 else 780
        y = 1040 + (i // 2) * 120
        chip(img, wd, x, y, k, col=NEON if i % 2 == 0 else NEON2, size=44)


def s_menu(img, sc, lt, t):
    bg_place(img, t, 0.78)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    a = ease_out(lt / 0.4)
    top, bot = 330, 1440
    d.rounded_rectangle([80, top + 60 * (1 - a), 1000, bot + 60 * (1 - a)], radius=36, fill=(*INK, int(240 * a)),
                        outline=(*NEON, int(255 * a)), width=6)
    img.alpha_composite(neon_glow_layer(lay, 14, 1))
    neon_text(img, (540, 430), "PRECIOS", 104, NEON, flicker=a)
    img.alpha_composite(pole_stripe(600, 12, t), (240, 500))
    rows = NEGOCIO["servicios"]
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    fn, fp = font(52, "Bold"), font(56, "Black")
    for i, (srv, price) in enumerate(rows):
        k = ease_out((lt - 0.4 - i * 0.22) / 0.35)
        if k <= 0:
            continue
        y = 600 + i * 120
        x = 140 - 60 * (1 - k)
        al = int(255 * k)
        d.text((x, y), srv, font=fn, fill=(*CREAM, al), anchor="lm")
        pw = fp.getlength(price)
        tw = fn.getlength(srv)
        for dx in range(int(x + tw + 24), int(940 - pw - 24), 22):
            d.ellipse([dx, y + 14, dx + 6, y + 20], fill=(*GOLD, al // 2))
        hi = "GRATIS" in price
        d.text((940, y), price, font=fp, fill=(*(NEON2 if hi else NEON), al), anchor="rm")
    if lt > 0.4 + len(rows) * 0.22 and NEGOCIO["nota_precios"]:
        d.text((540, 1370), NEGOCIO["nota_precios"], font=font(34, "Medium"), fill=(*CREAM, 190), anchor="mm")
    img.alpha_composite(lay)


def s_why(img, sc, lt, t):
    bg_place(img, t)
    neon_text(img, (540, 430), "¿POR QUÉ NOSOTROS?", 80, NEON2, flicker=clamp(lt / 0.3))
    cards = [("CON CITA", "Sin esperas", icon_clock), ("MASAJE", "Incluido", icon_hand), ("AMBIENTE", "El mejor", icon_star)]
    for i, (t1, t2, ic) in enumerate(cards):
        k = ease_back((lt - 0.2 - i * 0.35) / 0.45)
        if k <= 0:
            continue
        y = 640 + i * 250
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        x0 = 110 + 300 * (1 - k)
        d.rounded_rectangle([x0, y - 100, x0 + 860, y + 100], radius=30, fill=(*INK, 235), outline=(*(NEON if i != 1 else NEON2), 255), width=5)
        if ic is icon_clock:
            ic(d, x0 + 120, y, 0.8, (*NEON, 255), t)
        else:
            ic(d, x0 + 120, y + (20 if ic is icon_hand else 0), 0.8, (*(NEON2 if i == 1 else NEON), 255))
        d.text((x0 + 240, y - 30), t1, font=font(64, "Black"), fill=(*CREAM, 255), anchor="lm")
        d.text((x0 + 240, y + 38), t2, font=font(44, "SemiBold"), fill=(*GOLD, 255), anchor="lm")
        img.alpha_composite(neon_glow_layer(lay, 8, 1))


def s_end(img, sc, lt, t):
    bg_place(img, t, 0.8)
    img.alpha_composite(logo(t, 540, 560, 0.85, 10 if lt > 0 else 0))
    neon_text(img, (540, 860), NEGOCIO["nombre"], 130, NEON, flicker=clamp(lt / 0.3))
    img.alpha_composite(pole_stripe(640, 14, t), (220, 940))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    a = ease_out((lt - 0.3) / 0.4)
    d.text((540, 1010), NEGOCIO["lema"], font=fit_font(NEGOCIO["lema"], 900, 50, "SemiBold"), fill=(*GOLD, int(255 * a)), anchor="mm")
    b = ease_back((lt - 0.7) / 0.4)
    if b > 0:
        s = 1 + 0.04 * math.sin(t * 7)
        bw, bh = 700 * s * b, 130 * s * b
        d.rounded_rectangle([540 - bw / 2, 1150 - bh / 2, 540 + bw / 2, 1150 + bh / 2], radius=int(65 * b) + 1, fill=(*NEON, 255))
        if b > 0.6:
            d.text((540, 1150), "RESERVA TU CITA", font=font(int(64 * s), "Black"), fill=(*INK, 255), anchor="mm")
    c = ease_out((lt - 1.1) / 0.4)
    if c > 0:
        al = int(255 * c)
        d.text((540, 1280), NEGOCIO["instagram"], font=font(58, "Black"), fill=(*CREAM, al), anchor="mm")
        y = 1350
        for dia, hora in NEGOCIO["horario"]:
            d.text((520, y), dia, font=font(36, "Bold"), fill=(*GOLD, al), anchor="rm")
            d.text((560, y), hora, font=font(36, "Medium"), fill=(*CREAM, al), anchor="lm")
            y += 48
        extra = " · ".join(x for x in (NEGOCIO["telefono"], NEGOCIO["direccion"]) if x)
        if extra:
            d.text((540, y + 10), extra, font=fit_font(extra, 900, 36, "Medium"), fill=(*CREAM, al), anchor="mm")
    img.alpha_composite(lay)


DRAW = dict(logo=s_logo, tools=s_tools, menu=s_menu, why=s_why, end=s_end)


# ------------------------------------------------------------------ audio
def beat(total, bpm=94, seed=5):
    rng = np.random.RandomState(seed)
    n = int(total * MSR) + MSR
    out = np.zeros(n, dtype=np.float32)
    b4 = 60 / bpm
    prog = [(57, 60, 64, 67), (53, 57, 60, 64), (50, 53, 57, 60), (52, 56, 59, 62)]
    kt = np.arange(int(0.35 * MSR)) / MSR
    kick = (np.sin(2 * np.pi * np.cumsum(48 + 120 * np.exp(-kt * 28)) / MSR) * np.exp(-kt * 7) * 0.75).astype(np.float32)
    sn = int(0.25 * MSR)
    snare = lowpass(rng.randn(sn).astype(np.float32), 4500) * np.exp(-np.arange(sn) / MSR * 15) * 0.36
    clap = snare * 0.6
    hh = int(0.04 * MSR)
    hat = rng.randn(hh).astype(np.float32) * np.exp(-np.arange(hh) / MSR * 90) * 0.09
    hat = hat - lowpass(hat, 7000)
    b, j = 0.0, 0
    while b < total + b4:
        bar, pos = divmod(j, 4)
        chord = prog[bar % 4]
        if pos == 0:
            L = int(b4 * 4 * MSR)
            lt = np.arange(L) / MSR
            ep = np.zeros(L, dtype=np.float32)
            for m in chord:
                f = note_hz(m)
                ep += (np.sin(2 * np.pi * f * lt) * (0.6 + 0.4 * np.sin(2 * np.pi * 4.5 * lt)) * np.exp(-lt * 0.8) * 0.05).astype(np.float32)
            place(out, ep, b)
            bl = int(b4 * 1.6 * MSR)
            blt = np.arange(bl) / MSR
            place(out, (np.sin(2 * np.pi * note_hz(chord[0] - 24) * blt) * np.exp(-blt * 1.4) * 0.34).astype(np.float32), b)
            place(out, kick, b)
        if pos == 2:
            bl = int(b4 * 0.9 * MSR)
            blt = np.arange(bl) / MSR
            place(out, (np.sin(2 * np.pi * note_hz(chord[0] - 24) * blt) * np.exp(-blt * 2.5) * 0.26).astype(np.float32), b + b4 * 0.5)
            place(out, kick, b + b4 * 0.5, 0.8)
        if pos in (1, 3):
            place(out, snare, b)
            place(out, clap, b + 0.012)
        for h8 in range(2):
            place(out, hat, b + h8 * b4 / 2 + (0.08 * b4 if h8 else 0), 0.8 if h8 == 0 else 0.5)
        b += b4
        j += 1
    return out[: int(total * MSR)]


def sfx_snip():
    n = int(0.12 * MSR)
    t = np.arange(n) / MSR
    s = np.random.randn(n).astype(np.float32) * np.exp(-t * 60) * 0.4
    s += (np.sin(2 * np.pi * 3200 * t) * np.exp(-t * 50) * 0.2).astype(np.float32)
    return s - lowpass(s, 2000)


def sfx_neon_buzz(dur=0.8):
    n = int(dur * MSR)
    t = np.arange(n) / MSR
    s = np.sign(np.sin(2 * np.pi * 100 * t)) * 0.05 * (np.random.rand(n) > 0.4)
    return lowpass(s.astype(np.float32), 1500) * np.linspace(1, 0, n).astype(np.float32)


# ------------------------------------------------------------------ montaje
def tts_cached(text):
    os.makedirs(CACHE, exist_ok=True)
    fn = os.path.join(CACHE, hashlib.md5(f"{text}|{VOICE_ID}|{SPEED}".encode()).hexdigest()[:16] + ".wav")
    if os.path.exists(fn):
        a, _ = sf.read(fn, dtype="float32")
        return a
    a = tts(text, VOICE_ID, SPEED)
    sf.write(fn, a, SR)
    return a


BG_STILL = None


def main():
    global BG_STILL
    if len(sys.argv) < 2:
        sys.exit("uso: python3 hatabulba.py video.mp4 [--preview]")
    src_path = sys.argv[1]
    preview = "--preview" in sys.argv
    random.seed(1)
    np.random.seed(1)
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(CACHE, exist_ok=True)
    BG_STILL = still(src_path, 10.0)

    # línea de tiempo: cada escena dura lo que su frase (+ margen), con un mínimo
    t = 0.0
    clips, words = [], []
    for li, sc in enumerate(SCENES):
        a = tts_cached(sc["vo"])
        d = len(a) / SR
        sc["T0"] = t
        sc["dur"] = max(sc["min"], LEAD + d + 0.45)
        v0 = t + LEAD
        sc["vo_span"] = (v0, v0 + d)
        clips.append((v0, a))
        cw = sc["cap"].split()
        ws = [_weight(w) for w in cw]
        acc = v0
        for w, wt in zip(cw, ws):
            dd = d * wt / sum(ws)
            words.append((w, acc, acc + dd, li))
            acc += dd
        t += sc["dur"]
        sc["T1"] = t
    total = t + 0.6
    SCENES[-1]["T1"] = total
    voice = np.zeros(int(total * SR) + SR, dtype=np.float32)
    for v0, a in clips:
        i = int(v0 * SR)
        voice[i:i + len(a)] += a
    voice = voice[: int(total * SR)]
    groups = caption_groups(words)

    last = 0.0
    for sc in SCENES:
        if sc["kind"] == "shot":
            sc["s0"] = max(sc["src"], last)
            last = sc["s0"] + sc["dur"]
    print(f"duración: {total:.1f}s")

    music = beat(total)
    sfx = np.zeros_like(music)
    place(sfx, sfx_neon_buzz(), 0.8, 0.8)
    for k in range(3):
        place(sfx, sfx_snip(), 0.6 + k * 0.12, 0.7)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.35, up=True), max(0, sc["T0"] - 0.2), 0.5)
    for sc in SCENES:
        if sc["kind"] == "shot" and sc.get("freeze"):
            place(sfx, sfx_snip(), sc["T0"], 0.9)
        if sc["kind"] == "menu":
            for i in range(len(NEGOCIO["servicios"])):
                place(sfx, sfx_blip(900 + 90 * i, 0.07), sc["T0"] + 0.4 + i * 0.22, 0.5)
        if sc["kind"] in ("tools", "why"):
            for i in range(4 if sc["kind"] == "tools" else 3):
                place(sfx, sfx_blip(1200, 0.06), sc["T0"] + 0.1 + i * 0.25, 0.4)
    place(sfx, sfx_boom(1.0), SCENES[-1]["T0"], 0.5)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music * 0.85, sfx, wav, duck=0.42)

    src = Source(src_path)
    last_arr = [None]

    def frame(ti):
        si = next((i for i, s in enumerate(SCENES) if s["T0"] <= ti < s["T1"]), len(SCENES) - 1)
        sc = SCENES[si]
        lt = ti - sc["T0"]
        if sc["kind"] == "shot":
            freeze = sc.get("freeze") and lt < 0.5
            fi = int((sc["s0"] + (0 if freeze else lt - (0.5 if sc.get("freeze") else 0))) * FPS)
            arr = src.frame(fi)
            last_arr[0] = arr
            fx, fy = sc["focus"]
            z = 1.0 + 0.10 * clamp(lt / sc["dur"])
            if freeze:
                z = 1.0 + 0.18 * ease_out(lt / 0.5)
            im = Image.fromarray(arr)
            cw, ch = W / z, H / z
            x0 = clamp(fx - cw / 2, 0, W - cw)
            y0 = clamp(fy - ch / 2, 0, H - ch)
            im = im.crop((int(x0), int(y0), int(x0 + cw), int(y0 + ch))).resize((W, H), Image.BILINEAR)
            img = Image.fromarray((grade(np.asarray(im)) * VIG).astype(np.uint8)).convert("RGBA")
            if freeze:
                img.alpha_composite(Image.new("RGBA", (W, H), (255, 255, 255, int(90 * (1 - lt / 0.5)))))
            corner_badge(img, ti)
            label(img, sc["label"], lt - 0.15)
            draw_captions(img, groups, ti, y=1330, hi=NEON)
        else:
            img = Image.new("RGBA", (W, H), (*INK, 255))
            DRAW[sc["kind"]](img, sc, lt, ti)
            if sc["kind"] in ("tools", "why"):
                draw_captions(img, groups, ti, y=1400 if sc["kind"] == "why" else 1330, hi=NEON)
        if si > 0:
            stripe_wipe(img, (lt + 0.18) / 0.42)
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 12, int(W * ti / total), H], fill=(*NEON, 255))
        return img.convert("RGB")

    if preview:
        for k, sc in enumerate(SCENES):
            frame(sc["T0"] + sc["dur"] * 0.75).save(os.path.join(CACHE, f"prev_{k:02d}.png"))
        src.p.kill()
        return
    out = os.path.join(OUT, "anuncio_hatabulba.mp4")
    n = int(math.ceil(total * FPS))
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-i", wav, "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-maxrate", "10M", "-bufsize", "20M",
           "-pix_fmt", "yuv420p", "-profile:v", "high", "-movflags", "+faststart",
           "-af", "loudnorm=I=-14:TP=-1.5:LRA=11", "-c:a", "aac", "-b:a", "192k", "-ar", "44100", "-shortest", out]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    cover = None
    for i in range(n):
        im = frame(i / FPS)
        if cover is None and i / FPS >= 2.4:
            cover = im
        p.stdin.write(im.tobytes())
    p.stdin.close()
    p.wait()
    src.p.kill()
    assert p.returncode == 0
    cover.save(os.path.join(OUT, "anuncio_hatabulba_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
