"""VÍDEO 4 — 4 secretos de GTA 6 que casi nadie ha encontrado."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from engine import *  # noqa
from video1 import title, line_idx  # noqa
from video2 import treeline, moon_layer  # noqa

OUT = os.path.join(os.path.dirname(__file__), "..", "videos")
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v4")

CYAN, JADE, GOLD, PINK, RED, YELLOW = (0, 229, 255), (40, 210, 120), (255, 196, 60), (255, 80, 140), (255, 50, 50), (255, 226, 60)

SCENES = [
    dict(kind="hook", chip="NIVEL: MUY DIFÍCIL", lines=[
        ("4 secretos de GTA 6 tan escondidos que casi nadie los ha encontrado.",
         "Cuatro secretos de Ge Te A seis tan escondidos, que casi nadie los ha encontrado."),
        ("Y el último sigue sin resolverse.", "Y el último... sigue sin resolverse."),
    ]),
    dict(kind="painting", chip="NÚMERO 4", lines=[
        ("Número 4: en Rialto Islands, en el edificio más al norte, hay un garaje abierto.",
         "Número cuatro: en Riálto Áilands, en el edificio más al norte, hay un garaje abierto."),
        ("Dentro hay un cuadro de Ayauhtéotl con la máscara de jade de Undead Nightmare, el DLC zombi de Red Dead.",
         "Dentro hay un cuadro de Ayautéotl, con la máscara de jade de Andéd Náitmer, el de ele ce zombi de Red Ded."),
    ]),
    dict(kind="tree", chip="NÚMERO 3", lines=[
        ("Número 3: el árbol Old Goliath, en Ambrosia.", "Número tres: el árbol Old Golíaz, en Ambrósia."),
        ("Ve con Jason y Lucia juntos y con un cuchillo. Examina las marcas del tronco.",
         "Ve con Yéison y Lucía juntos, y con un cuchillo. Examina las marcas del tronco."),
        ("Grabáis un corazón con J+L… y sube vuestra relación.",
         "Grabáis un corazón con jota más ele... y sube vuestra relación."),
    ]),
    dict(kind="cat", chip="NÚMERO 2", lines=[
        ("Número 2: en Grayson hay un gato negro. Tienes que encontrártelo dos veces.",
         "Número dos: en Gréison hay un gato negro. Tienes que encontrártelo dos veces."),
        ("Vuelve de noche: te estará esperando y te guiará al bosque…",
         "Vuelve de noche: te estará esperando, y te guiará al bosque."),
        ("…hasta un cementerio de mascotas. Un guiño a Stephen King.",
         "Hasta un cementerio de mascotas. Un guiño a Estíven King."),
    ]),
    dict(kind="monument", chip="NÚMERO 1", lines=[
        ("Número 1: el Monumento a la Supremacía Leonidiana, en Manifest Canyon.",
         "Número uno: el Monumento a la Supremacía Leonidiana, en Mánifest Cányon."),
        ("Cerca de la estatua, el mando vibra y pita con un ritmo que parece código morse.",
         "Cerca de la estatua, el mando vibra y pita, con un ritmo que parece código morse."),
        ("Y en las tormentas de noche, los rayos pueden incendiar su globo dorado.",
         "Y en las tormentas de noche, los rayos pueden incendiar su globo dorado."),
        ("¿Un mensaje oculto o solo el escáner WAiNK? Nadie lo ha confirmado.",
         "¿Un mensaje oculto, o solo el escáner Uéink? Nadie lo ha confirmado."),
    ]),
    dict(kind="cta", chip="GTA 6 · SECRETOS", tail=1.4, lines=[
        ("¿Cuál de los cuatro conocías? Te leo en comentarios.",
         "¿Cuál de los cuatro conocías? Te leo en comentarios."),
        ("Sígueme para más secretos de GTA 6.", "Sígueme para más secretos de Ge Te A seis."),
    ]),
]

ACCENT = dict(hook=CYAN, painting=JADE, tree=PINK, cat=YELLOW, monument=GOLD, cta=CYAN)
BG = vgradient(W, H, [(0, (2, 14, 22)), (0.5, (6, 30, 42)), (1, (2, 8, 12))])
VIG = vignette_mask(0.55)
_static = {}


def cached(key, fn):
    if key not in _static:
        _static[key] = fn()
    return _static[key]


def lt_line(sc, t, i):
    return t - sc["line_spans"][i][0]


def grid():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for x in range(0, W, 60):
        d.line([(x, 0), (x, H)], fill=(0, 229, 255, 18), width=1)
    for y in range(0, H, 60):
        d.line([(0, y), (W, y)], fill=(0, 229, 255, 18), width=1)
    return lay


GRID = grid()


def chip(img, text, lt, col):
    a = ease_out(lt / 0.35)
    f = font(40, "ExtraBold")
    w = f.getlength(text) + 60
    y = 250 - 30 * (1 - a)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([W / 2 - w / 2, y - 34, W / 2 + w / 2, y + 34], radius=34, fill=rgba(col, int(235 * a)))
    d.text((W / 2, y), text, font=f, fill=(10, 10, 10, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


def big_number(img, n, lt, col):
    """número gigante semitransparente detrás de la escena"""
    a = ease_out(lt / 0.4)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.text((W / 2, 800), str(n), font=font(900, "Black"), fill=rgba(col, int(28 * a)), anchor="mm")
    img.alpha_composite(lay)


# ------------------------------------------------------------------ escenas
def s_hook(img, sc, lt, t):
    # lupa que barre un mapa difuso
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    cx = 540 + 260 * math.sin(t * 1.3)
    cy = 820 + 120 * math.cos(t * 0.9)
    for r in range(4):
        d.ellipse([540 - 120 - r * 110, 820 - 120 - r * 110, 540 + 120 + r * 110, 820 + 120 + r * 110],
                  outline=(0, 229, 255, 60), width=3)
    ang = t * 2.2
    d.polygon([(540, 820), (540 + math.cos(ang) * 500, 820 + math.sin(ang) * 500),
               (540 + math.cos(ang - 0.35) * 500, 820 + math.sin(ang - 0.35) * 500)], fill=(0, 229, 255, 50))
    rnd = random.Random(1)
    for i in range(7):
        px, py = rnd.randrange(160, 920), rnd.randrange(520, 1120)
        blink = (math.sin(t * 3 + i) + 1) / 2
        d.ellipse([px - 10, py - 10, px + 10, py + 10], fill=(255, 226, 60, int(80 + 175 * blink)))
    d.ellipse([cx - 130, cy - 130, cx + 130, cy + 130], outline=(255, 255, 255, 255), width=16)
    d.line([(cx + 92, cy + 92), (cx + 200, cy + 200)], fill=(255, 255, 255, 255), width=30)
    img.alpha_composite(lay)
    pop = ease_back(lt / 0.45)
    title(img, "4 SECRETOS", 380 - 40 * (1 - pop), 160, col=(255, 255, 255), glow=CYAN)
    title(img, "QUE CASI NADIE HA ENCONTRADO", 510, 56, col=YELLOW, glow=(0, 120, 160), appear=ease_out((lt - 0.4) / 0.4))
    if line_idx(sc, t) == 1:
        k = lt_line(sc, t, 1)
        title(img, "EL ÚLTIMO: SIN RESOLVER", 1160, 62, col=RED, glow=(120, 0, 0), appear=ease_out(k / 0.3))


def garage():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([60, 400, 1020, 1200], fill=(220, 210, 190, 255))
    d.rectangle([140, 520, 940, 1200], fill=(22, 20, 22, 255))
    for y in range(520, 700, 30):  # persiana medio subida
        d.rectangle([140, y, 940, y + 24], fill=(170, 170, 176, 255))
    d.rectangle([60, 1200, W, H], fill=(60, 60, 64, 255))
    return lay


def easel(d, cx, cy, a):
    col = (130, 90, 50, int(255 * a))
    d.line([(cx - 170, cy + 330), (cx, cy - 300)], fill=col, width=18)
    d.line([(cx + 170, cy + 330), (cx, cy - 300)], fill=col, width=18)
    d.line([(cx, cy - 300), (cx, cy + 330)], fill=col, width=14)
    d.rectangle([cx - 230, cy - 250, cx + 230, cy + 170], fill=(60, 40, 30, int(255 * a)))
    d.rectangle([cx - 210, cy - 230, cx + 210, cy + 150], fill=(150, 110, 70, int(255 * a)))
    # figura sujetando la máscara
    d.ellipse([cx - 60, cy - 200, cx + 60, cy - 80], fill=(90, 60, 40, int(255 * a)))
    d.polygon([(cx - 150, cy + 150), (cx - 80, cy - 70), (cx + 80, cy - 70), (cx + 150, cy + 150)], fill=(200, 60, 40, int(255 * a)))
    d.line([(cx + 60, cy - 30), (cx + 130, cy - 40)], fill=(90, 60, 40, int(255 * a)), width=18)


def jade_mask(cx, cy, s, glow_t):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([cx - 50 * s, cy - 62 * s, cx + 50 * s, cy + 62 * s], fill=JADE + (255,))
    for ex in (-20, 20):
        d.ellipse([cx + (ex - 11) * s, cy - 22 * s, cx + (ex + 11) * s, cy - 6 * s], fill=(10, 40, 20, 255))
    d.rectangle([cx - 16 * s, cy + 24 * s, cx + 16 * s, cy + 32 * s], fill=(10, 40, 20, 255))
    return neon_glow_layer(lay, 14 + 6 * math.sin(glow_t * 4), 2)


def s_painting(img, sc, lt, t):
    big_number(img, 4, lt, JADE)
    img.alpha_composite(cached("garage", garage))
    li = line_idx(sc, t)
    if li == 0:
        title(img, "RIALTO ISLANDS", 330 + 30, 84, col=(255, 255, 255), glow=JADE)
        title(img, "EL EDIFICIO MÁS AL NORTE", 1150, 52, col=YELLOW, glow=(0, 100, 60))
    else:
        k = lt_line(sc, t, 1)
        a = ease_out(k / 0.5)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        easel(ImageDraw.Draw(lay), 540, 880, a)
        img.alpha_composite(lay)
        img.alpha_composite(jade_mask(690, 830, 1.0 + 0.4 * ease_out((k - 1.2) / 0.5), t))
        title(img, "MÁSCARA DE JADE", 330 + 30, 80, col=JADE, glow=(0, 120, 60), appear=ease_out((k - 1.0) / 0.4))
        title(img, "UNDEAD NIGHTMARE · RDR", 1150, 54, col=(255, 255, 255), glow=JADE, appear=ease_out((k - 2.5) / 0.4))


def oak():
    s = 2
    lay = Image.new("RGBA", (W * s, H * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.polygon([(380 * s, 1200 * s), (440 * s, 760 * s), (640 * s, 760 * s), (700 * s, 1200 * s)], fill=(70, 46, 30, 255))
    for (x0, y0, x1, y1, w) in ((470, 800, 260, 560, 46), (600, 800, 820, 540, 46), (540, 780, 540, 470, 40),
                                (330, 620, 160, 600, 22), (760, 600, 950, 610, 22)):
        d.line([(x0 * s, y0 * s), (x1 * s, y1 * s)], fill=(70, 46, 30, 255), width=w * s)
    rnd = random.Random(6)
    for _ in range(46):
        x, y = rnd.randrange(120, 960), rnd.randrange(360, 700)
        r = rnd.randrange(70, 130)
        g = rnd.randrange(70, 120)
        d.ellipse([(x - r) * s, (y - r * 0.8) * s, (x + r) * s, (y + r * 0.8) * s], fill=(20, g, 40, 255))
    rnd2 = random.Random(9)
    for _ in range(12):  # musgo colgante
        x = rnd2.randrange(160, 920)
        y = rnd2.randrange(600, 720)
        d.line([(x * s, y * s), ((x + rnd2.randrange(-10, 10)) * s, (y + rnd2.randrange(80, 200)) * s)],
               fill=(140, 150, 120, 200), width=6 * s)
    d.rectangle([0, 1200 * s, W * s, H * s], fill=(16, 40, 20, 255))
    return lay.resize((W, H), Image.LANCZOS)


def heart(d, cx, cy, s, col, width=10):
    pts = []
    for i in range(60):
        a = i / 60 * 2 * math.pi
        x = 16 * math.sin(a) ** 3
        y = -(13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a))
        pts.append((cx + x * s, cy + y * s))
    d.line(pts + [pts[0]], fill=col, width=width)


def s_tree(img, sc, lt, t):
    big_number(img, 3, lt, PINK)
    img.alpha_composite(cached("oak", oak))
    li = line_idx(sc, t)
    if li == 0:
        title(img, "OLD GOLIATH", 330 + 30, 110, col=(255, 255, 255), glow=PINK)
        title(img, "AMBROSIA", 1150, 60, col=YELLOW, glow=(140, 40, 80))
    elif li == 1:
        k = lt_line(sc, t, 1)
        title(img, "JASON + LUCIA", 330 + 30, 96, col=(255, 255, 255), glow=PINK)
        # cuchillo
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        a = ease_back((k - 0.8) / 0.4)
        if a > 0:
            x = 800
            d.polygon([(x, 900), (x + 150 * a, 860), (x + 170 * a, 880), (x, 930)], fill=(220, 225, 235, 255))
            d.rounded_rectangle([x - 110 * a, 892, x, 940], radius=10, fill=(40, 30, 24, 255))
        # lupa examinando marcas
        if k > 2.0:
            d.ellipse([440, 900, 620, 1080], outline=(255, 255, 255, 255), width=10)
            for i in range(5):
                d.line([(480 + i * 25, 950), (490 + i * 25, 1020)], fill=(200, 170, 130, 255), width=4)
        img.alpha_composite(lay)
    else:
        k = lt_line(sc, t, 2)
        p = clamp(k / 1.6)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        heart(d, 540, 960, 5.2 * p + 0.01, (240, 200, 160, 255), width=10)
        if p > 0.6:
            d.text((540, 950), "J+L", font=font(64, "Black"), fill=(240, 200, 160, 255), anchor="mm")
        img.alpha_composite(lay)
        # barra de relación
        m = clamp((k - 1.6) / 1.2)
        bar = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(bar)
        bd.rounded_rectangle([190, 400, 890, 460], radius=30, fill=(30, 10, 20, 230), outline=rgba(PINK, 255), width=4)
        bd.rounded_rectangle([196, 406, 196 + (688 * (0.35 + 0.55 * m)), 454], radius=26, fill=rgba(PINK, 255))
        heart(bd, 150, 430, 2.2, rgba(PINK, 255), width=8)
        bd.text((540, 510), "RELACIÓN", font=font(44, "Black"), fill=(255, 255, 255, 255), anchor="mm")
        img.alpha_composite(neon_glow_layer(bar, 10, 1))


def cat(d, cx, cy, s, t, eyes=True):
    col = (4, 4, 6, 255)
    d.ellipse([cx - 90 * s, cy - 50 * s, cx + 70 * s, cy + 60 * s], fill=col)
    d.ellipse([cx + 30 * s, cy - 110 * s, cx + 120 * s, cy - 20 * s], fill=col)
    d.polygon([(cx + 38 * s, cy - 90 * s), (cx + 45 * s, cy - 140 * s), (cx + 70 * s, cy - 105 * s)], fill=col)
    d.polygon([(cx + 85 * s, cy - 105 * s), (cx + 110 * s, cy - 140 * s), (cx + 115 * s, cy - 90 * s)], fill=col)
    tail = [(cx - 85 * s + math.sin(t * 2 + i * 0.4) * 10 * s * i / 10, cy - i * 14 * s) for i in range(10)]
    d.line(tail, fill=col, width=int(14 * s))
    for lx in (-60, -20, 20, 50):
        d.rectangle([cx + (lx - 8) * s, cy + 30 * s, cx + (lx + 8) * s, cy + 100 * s], fill=col)
    if eyes:
        for ex in (60, 92):
            d.ellipse([cx + (ex - 10) * s, cy - 76 * s, cx + (ex + 10) * s, cy - 60 * s], fill=(255, 220, 40, 255))
            d.ellipse([cx + (ex - 2) * s, cy - 76 * s, cx + (ex + 2) * s, cy - 60 * s], fill=(0, 0, 0, 255))


def town():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for x, w, h in ((40, 260, 360), (320, 220, 300), (560, 240, 420), (820, 220, 330)):
        d.rectangle([x, 1180 - h, x + w, 1180], fill=(30, 36, 44, 255))
        for r in range(3):
            for c in range(2):
                lit = random.Random(x + r * 7 + c).random() < 0.35
                d.rectangle([x + 30 + c * 100, 1180 - h + 40 + r * 90, x + 90 + c * 100, 1180 - h + 100 + r * 90],
                            fill=(255, 210, 120, 255) if lit else (16, 18, 24, 255))
    d.rectangle([0, 1180, W, H], fill=(20, 22, 26, 255))
    return lay


def graves():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(12)
    for i in range(7):
        x = 120 + i * 140 + rnd.randrange(-20, 20)
        y = 1060 + rnd.randrange(-40, 60)
        h = rnd.randrange(90, 150)
        ang = rnd.uniform(-10, 10)
        st = Image.new("RGBA", (120, h + 20), (0, 0, 0, 0))
        sd = ImageDraw.Draw(st)
        sd.rounded_rectangle([10, 10, 110, h + 20], radius=40, fill=(120, 124, 130, 255))
        # huella
        sd.ellipse([46, 50, 74, 74], fill=(70, 72, 78, 255))
        for dx in (-20, -7, 7, 20):
            sd.ellipse([56 + dx, 34, 64 + dx, 44], fill=(70, 72, 78, 255))
        st = st.rotate(ang, expand=True, resample=Image.BICUBIC)
        lay.alpha_composite(st, (int(x - st.width / 2), int(y - st.height)))
    return lay


def s_cat(img, sc, lt, t):
    big_number(img, 2, lt, YELLOW)
    li = line_idx(sc, t)
    d = ImageDraw.Draw(img)
    if li == 0:
        k = lt_line(sc, t, 0)
        img.alpha_composite(cached("town", town))
        cat(d, 540, 1100, 1.4, t)
        title(img, "GRAYSON", 330 + 30, 110, col=(255, 255, 255), glow=YELLOW)
        if k > 2.0:
            title(img, "x2", 700, 140, col=YELLOW, glow=(160, 120, 0), appear=ease_back((k - 2.0) / 0.4))
    else:
        img.alpha_composite(cached("moon", lambda: moon_layer(820, 520, 110)))
        img.alpha_composite(cached("trees", lambda: treeline(17, base=1180)))
        if li == 1:
            k = lt_line(sc, t, 1)
            x = lerp(200, 760, clamp(k / 3.2))
            cat(d, x, 1130, 1.5, t)
            title(img, "DE NOCHE", 330 + 30, 100, col=(255, 255, 255), glow=YELLOW)
        else:
            k = lt_line(sc, t, 2)
            img.alpha_composite(cached("graves", graves))
            cat(d, 880, 1150, 1.2, t)
            title(img, "CEMENTERIO DE MASCOTAS", 330 + 30, 74, col=(255, 255, 255), glow=YELLOW)
            title(img, "PET SEMATARY · STEPHEN KING", 470, 46, col=YELLOW, glow=(120, 90, 0), appear=ease_out((k - 1.6) / 0.4))


def canyon():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.polygon([(0, 900), (140, 820), (260, 860), (380, 760), (520, 830), (640, 740), (800, 820), (940, 760), (W, 800), (W, 1200), (0, 1200)],
              fill=(120, 50, 30, 255))
    d.polygon([(0, 1000), (200, 960), (420, 1010), (700, 950), (900, 1000), (W, 980), (W, 1200), (0, 1200)], fill=(160, 70, 36, 255))
    d.rectangle([0, 1200, W, H], fill=(90, 40, 24, 255))
    return lay


def monument(d, glow_on, burn):
    stone = (200, 190, 170, 255)
    d.rectangle([450, 1080, 630, 1200], fill=stone)
    d.rectangle([500, 600, 580, 1080], fill=stone)
    d.rectangle([480, 580, 600, 610], fill=stone)
    # caballo encabritado en la base
    hc = (60, 50, 40, 255)
    d.ellipse([300, 1010, 430, 1070], fill=hc)
    d.polygon([(410, 1020), (450, 940), (470, 950), (440, 1040)], fill=hc)
    d.ellipse([435, 915, 490, 955], fill=hc)
    for lx in (320, 350, 400):
        d.line([(lx, 1060), (lx - 10, 1180)], fill=hc, width=14)
    d.line([(420, 1050), (470, 1000)], fill=hc, width=14)
    # globo dorado (agrietado)
    gc = (255, 196, 60, 255)
    d.ellipse([440, 440, 640, 640], fill=gc)
    d.arc([440, 440, 640, 640], 0, 360, fill=(200, 140, 30, 255), width=6)
    d.line([(540, 440), (540, 640)], fill=(200, 140, 30, 255), width=4)
    d.arc([480, 440, 600, 640], 90, 270, fill=(200, 140, 30, 255), width=4)
    d.line([(560, 460), (580, 520), (550, 560), (585, 610)], fill=(60, 30, 10, 255), width=6)


def lightning(d, x0, y0, x1, y1, seed):
    rnd = random.Random(seed)
    pts = [(x0, y0)]
    n = 10
    for i in range(1, n):
        f = i / n
        pts.append((lerp(x0, x1, f) + rnd.uniform(-50, 50), lerp(y0, y1, f)))
    pts.append((x1, y1))
    d.line(pts, fill=(230, 240, 255, 255), width=8)


def s_monument(img, sc, lt, t):
    big_number(img, 1, lt, GOLD)
    li = line_idx(sc, t)
    storm = li >= 2
    if storm:
        img.alpha_composite(Image.new("RGBA", (W, H), (0, 0, 20, 160)))
    img.alpha_composite(cached("canyon", canyon))
    shake = 0
    if li == 1:
        k = lt_line(sc, t, 1)
        pattern = ".-..-.---"
        idx = int(k * 3) % len(pattern)
        on = (k * 3) % 1 < (0.8 if pattern[idx] == "-" else 0.35)
        shake = random.Random(int(t * 40)).randint(-7, 7) if on else 0
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    monument(ImageDraw.Draw(lay), False, False)
    img.alpha_composite(lay, (shake, 0))
    d = ImageDraw.Draw(img)
    if li == 0:
        title(img, "MONUMENTO A LA", 322, 60, col=(255, 255, 255), glow=GOLD)
        title(img, "SUPREMACÍA LEONIDIANA", 395, 64, col=GOLD, glow=(150, 90, 0))
        title(img, "MANIFEST CANYON", 1150, 56, col=(255, 255, 255), glow=GOLD)
    elif li == 1:
        k = lt_line(sc, t, 1)
        # puntos y rayas que van apareciendo
        pattern = ".-..-.---"
        n = int(k * 3) % (len(pattern) + 3)
        x = 540 - len(pattern) * 40
        for i, ch in enumerate(pattern[:n]):
            if ch == ".":
                d.ellipse([x + i * 80 + 20, 395, x + i * 80 + 50, 425], fill=rgba(GOLD, 255))
            else:
                d.rounded_rectangle([x + i * 80 + 5, 398, x + i * 80 + 70, 422], radius=12, fill=rgba(GOLD, 255))
        title(img, "¿CÓDIGO MORSE?", 1150, 70, col=YELLOW, glow=(150, 90, 0))
        # mando vibrando
        gx, gy = 840 + (shake if shake else 0), 760
        d.rounded_rectangle([gx - 110, gy, gx + 110, gy + 80], radius=36, fill=(30, 30, 36, 255))
        d.ellipse([gx - 150, gy, gx - 50, gy + 120], fill=(30, 30, 36, 255))
        d.ellipse([gx + 50, gy, gx + 150, gy + 120], fill=(30, 30, 36, 255))
        if shake:
            for r in (150, 185):
                d.arc([gx - r, gy + 60 - r, gx + r, gy + 60 + r], 300, 360, fill=rgba(GOLD, 200), width=5)
                d.arc([gx - r, gy + 60 - r, gx + r, gy + 60 + r], 180, 240, fill=rgba(GOLD, 200), width=5)
    else:
        k = lt_line(sc, t, 2) if li == 2 else 99
        strike = li == 2 and 1.0 < k < 1.35
        if strike or (li == 2 and 1.6 < k < 1.7):
            flash = Image.new("RGBA", (W, H), (200, 210, 255, 90))
            img.alpha_composite(flash)
            bl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            lightning(ImageDraw.Draw(bl), 600, 300, 560, 470, int(t * 8))
            img.alpha_composite(neon_glow_layer(bl, 16, 2))
        if li > 2 or k > 1.2:
            # fuego sobre el globo
            fire = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            fd = ImageDraw.Draw(fire)
            rnd = random.Random(int(t * 12))
            for i in range(26):
                fx = 540 + rnd.uniform(-90, 90)
                fy = 520 + rnd.uniform(-90, 40)
                r = rnd.uniform(20, 46)
                c = rnd.choice([(255, 120, 20, 200), (255, 200, 40, 200), (255, 60, 10, 180)])
                fd.ellipse([fx - r * 0.7, fy - r * 1.6, fx + r * 0.7, fy + r * 0.4], fill=c)
            img.alpha_composite(neon_glow_layer(fire.filter(ImageFilter.GaussianBlur(4)), 20, 1))
        if li == 2:
            title(img, "TORMENTA DE NOCHE", 1150, 66, col=(255, 255, 255), glow=(80, 120, 255))
        else:
            title(img, "SIN CONFIRMAR", 1150, 80, col=RED, glow=(130, 0, 0))


def s_cta(img, sc, lt, t):
    title(img, "¿CUÁL CONOCÍAS?", 380, 90, col=(255, 255, 255), glow=CYAN)
    opts = [("4", "EL CUADRO ZOMBI", JADE), ("3", "OLD GOLIATH", PINK), ("2", "EL GATO NEGRO", YELLOW), ("1", "EL MONUMENTO", GOLD)]
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (n, txt, col) in enumerate(opts):
        a = ease_out((lt - 0.2 - i * 0.2) / 0.35)
        y = 520 + i * 120
        x = 140 - 80 * (1 - a)
        d.rounded_rectangle([x, y - 46, x + 800, y + 46], radius=46, fill=(5, 20, 30, int(230 * a)),
                            outline=rgba(col, int(255 * a)), width=4)
        d.text((x + 60, y), n, font=font(54, "Black"), fill=rgba(col, int(255 * a)), anchor="mm")
        d.text((x + 120, y), txt, font=font(48, "Black"), fill=(255, 255, 255, int(255 * a)), anchor="lm")
    img.alpha_composite(lay)
    if line_idx(sc, t) == 1:
        k = lt_line(sc, t, 1)
        s = 1 + 0.06 * math.sin(k * 8)
        b = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(b)
        w, h = 520 * s, 130 * s
        bd.rounded_rectangle([540 - w / 2, 1110 - h / 2, 540 + w / 2, 1110 + h / 2], radius=65, fill=rgba(CYAN, 255))
        bd.text((540, 1110), "SÍGUEME  +", font=font(int(70 * s), "Black"), fill=(5, 20, 30, 255), anchor="mm")
        img.alpha_composite(neon_glow_layer(b, 20, 1))


DRAW = dict(hook=s_hook, painting=s_painting, tree=s_tree, cat=s_cat, monument=s_monument, cta=s_cta)


def make_frame_fn(scenes, groups, total):
    def frame(t):
        sc, si = scenes[-1], len(scenes) - 1
        for i, s in enumerate(scenes):
            if s["t0"] <= t < s["t1"]:
                sc, si = s, i
                break
        lt = t - sc["t0"]
        acc = ACCENT[sc["kind"]]
        img = Image.fromarray(BG).convert("RGBA")
        img.alpha_composite(GRID)
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        DRAW[sc["kind"]](stage, sc, lt, t)
        if lt < 0.25 and si > 0:
            s = 1.06 - 0.06 * ease_out(lt / 0.25)
            stage = stage.resize((int(W * s), int(H * s)), Image.BILINEAR).crop(
                (int((W * s - W) / 2), int((H * s - H) / 2), int((W * s - W) / 2) + W, int((H * s - H) / 2) + H))
        img.alpha_composite(stage)
        chip(img, sc["chip"], lt, acc)
        draw_captions(img, groups, t, y=1330)
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 14, int(W * t / total), H], fill=rgba(acc, 255))
        arr = np.asarray(img.convert("RGB")).astype(np.float32) * VIG
        if si > 0 and lt < 0.12:
            arr = rgb_split(arr.astype(np.uint8), 16).astype(np.float32)
            arr = arr * 0.7 + 255 * 0.3 * (1 - lt / 0.12)
        return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    return frame


def mystery_music(total):
    """ambiente de misterio: arpegio de caja de música en La menor + pad + bajo"""
    n = int(total * MSR) + MSR
    out = np.zeros(n, dtype=np.float32)
    beat = 60 / 84
    chords = [(57, 60, 64), (53, 57, 60), (50, 53, 57), (52, 56, 59)]  # Am F Dm E
    t = 0.0
    bi = 0
    while t < total:
        ch = chords[bi % 4]
        nb = int(beat * 4 * MSR)
        pad = np.zeros(nb, dtype=np.float32)
        for m in ch:
            for dt in (-0.005, 0.005):
                pad += osc_saw(note_hz(m - 12), nb, dt) * 0.022
        place(out, lowpass(pad, 800) * adsr(nb, 0.5, 0.3, 0.8, 0.5), t)
        nn = int(beat * 2 * MSR)
        place(out, lowpass(osc_saw(note_hz(ch[0] - 24), nn) * 0.12, 300) * adsr(nn, 0.01, 0.3, 0.6, 0.2), t)
        place(out, lowpass(osc_saw(note_hz(ch[0] - 24), nn) * 0.12, 300) * adsr(nn, 0.01, 0.3, 0.6, 0.2), t + beat * 2)
        arp = [ch[0] + 24, ch[1] + 24, ch[2] + 24, ch[1] + 24, ch[0] + 36, ch[2] + 24, ch[1] + 24, ch[2] + 24]
        for k in range(8):
            nk = int(0.6 * MSR)
            tt = np.arange(nk) / MSR
            f = note_hz(arp[k])
            bell = (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * f * 2.76 * tt)) * np.exp(-tt * 6) * 0.05
            place(out, bell.astype(np.float32), t + k * beat / 2)
        t += beat * 4
        bi += 1
    return out[: int(total * MSR)]


def main():
    random.seed(4)
    np.random.seed(4)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.14, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = mystery_music(total)
    sfx = np.zeros_like(music)
    place(sfx, sfx_boom(), 0.0, 0.8)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.4), max(0, sc["t0"] - 0.25), 0.55)
        place(sfx, sfx_glitch(), sc["t0"], 0.4)
    mon = SCENES[4]
    k1 = mon["line_spans"][1][0]
    pattern = ".-..-.---"
    tt = k1
    while tt < mon["line_spans"][1][1]:
        idx = int((tt - k1) * 3) % len(pattern)
        place(sfx, sfx_blip(1000, 0.22 if pattern[idx] == "-" else 0.09), tt, 0.5)
        tt += 1 / 3
    place(sfx, sfx_boom(), mon["line_spans"][2][0] + 1.0, 1.0)
    place(sfx, sfx_sting(), mon["line_spans"][3][1] - 0.6, 0.5)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music, sfx, wav, duck=0.4)
    frame = make_frame_fn(SCENES, groups, total)
    if len(sys.argv) > 1 and sys.argv[1] == "--preview":
        k = 0
        for sc in SCENES:
            for a, b in sc["line_spans"]:
                frame(a + (b - a) * 0.85).save(os.path.join(CACHE, f"prev_{k:02d}.png"))
                k += 1
        return
    out = os.path.join(OUT, "video4_4_secretos_casi_imposibles.mp4")
    render_video(frame, total, wav, out)
    frame(1.5).save(os.path.join(OUT, "video4_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
