"""VÍDEO 3 — La conspiración secreta de GTA 6: los búnkeres del presidente Russo."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from engine import *  # noqa
from video1 import title, line_idx  # noqa

OUT = os.path.join(os.path.dirname(__file__), "..", "videos")
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v3")

PAPER, INK, STAMP, TERM, YELLOW, OLIVE = (236, 224, 196), (40, 34, 28), (210, 34, 34), (80, 255, 120), (255, 226, 60), (90, 110, 60)

SCENES = [
    dict(kind="hook", chip="SECRETO MUY ESCONDIDO", lines=[
        ("GTA 6 esconde una conspiración sobre un presidente asesinado.",
         "Ge Te A seis esconde una conspiración sobre un presidente asesinado."),
        ("Y al final te regala un tanque.", "Y al final, te regala un tanque."),
    ]),
    dict(kind="memorial", chip="PISTA 1", lines=[
        ("Ve de día al memorial Friends of Freedom, en Catalan Boulevard.",
         "Ve de día al memorial Frends of Frídom, en Catalán Búlevar."),
        ("Hay un hombre sentado junto al muro. Pregúntale qué pasó de verdad.",
         "Hay un hombre sentado junto al muro. Pregúntale qué pasó de verdad."),
    ]),
    dict(kind="apartment", chip="PISTA 2", lines=[
        ("Se llama José Bermúdez y te manda a su piso en Little Cuba.",
         "Se llama José Bermúdez, y te manda a su piso en Lítel Cuba."),
        ("Dentro hay planos de un búnker, una foto y una grabación.",
         "Dentro hay planos de un búnker, una foto, y una grabación."),
    ]),
    dict(kind="code", chip="PISTA 3", lines=[
        ("La grabación dice que el presidente Russo nació el 3 de enero de 1917.",
         "La grabación dice que el presidente Rúso nació el tres de enero de mil novecientos diecisiete."),
        ("Apúntalo: 01 03 17. Es el código de la puerta.",
         "Apúntalo: cero uno, cero tres, uno siete. Es el código de la puerta."),
    ]),
    dict(kind="island", chip="EL BÚNKER", lines=[
        ("La foto lleva a Sharktooth Island, al norte de Waning Sands. Busca el edificio sin marcar.",
         "La foto lleva a Sharktuz Áiland, al norte de Uéining Sands. Busca el edificio sin marcar."),
        ("Dentro hay una foto del presidente dándole la mano… a un alien. En el monte Chiliad.",
         "Dentro hay una foto del presidente dándole la mano... a un alien. En el monte Chíliad."),
    ]),
    dict(kind="reward", chip="RECOMPENSA", lines=[
        ("Sigue el rastro hasta una base secreta en los bosques de Mariana County…",
         "Sigue el rastro hasta una base secreta, en los bosques de Mariana Caunti."),
        ("…y te llevas una pistola única, un rifle y un tanque para siempre.",
         "Y te llevas una pistola única, un rifle, y un tanque para siempre."),
    ]),
    dict(kind="cta", chip="DESDE EL CAPÍTULO 3", tail=1.4, lines=[
        ("Se desbloquea desde el capítulo 3. ¿Quieres los demás códigos? Comenta «búnker».",
         "Se desbloquea desde el capítulo tres. ¿Quieres los demás códigos? Comenta: búnker."),
        ("Y sígueme para más secretos de GTA 6.", "Y sígueme para más secretos de Ge Te A seis."),
    ]),
]

BG = vgradient(W, H, [(0, (10, 14, 10)), (0.5, (22, 30, 22)), (1, (6, 8, 6))])
VIG = vignette_mask(0.6)
GRAIN = [np.random.RandomState(i).normal(0, 5, (H // 2, W // 2)).astype(np.float32) for i in range(6)]
_static = {}


def cached(key, fn):
    if key not in _static:
        _static[key] = fn()
    return _static[key]


def lt_line(sc, t, i):
    return t - sc["line_spans"][i][0]


def chip(img, text, lt):
    a = ease_out(lt / 0.35)
    f = font(40, "ExtraBold")
    w = f.getlength(text) + 60
    y = 250 - 30 * (1 - a)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([W / 2 - w / 2, y - 32, W / 2 + w / 2, y + 32], fill=rgba(STAMP, int(235 * a)))
    d.text((W / 2, y), text, font=f, fill=(255, 255, 255, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


def stamp(img, text, cx, cy, size, k, angle=-12, col=STAMP):
    """sello de goma que cae y se estampa"""
    if k <= 0:
        return
    s = 1 + 1.2 * (1 - ease_out(k / 0.18))
    f = font(int(size), "Black")
    tw = f.getlength(text)
    lay = Image.new("RGBA", (int(tw + 80), int(size * 1.7)), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([6, 6, lay.width - 6, lay.height - 6], outline=rgba(col, 230), width=10)
    d.text((lay.width / 2, lay.height / 2), text, font=f, fill=rgba(col, 230), anchor="mm")
    rnd = np.random.RandomState(3)
    arr = np.array(lay)
    holes = rnd.rand(*arr.shape[:2]) < 0.12
    arr[holes, 3] = (arr[holes, 3] * 0.3).astype(np.uint8)
    lay = Image.fromarray(arr).rotate(angle, expand=True, resample=Image.BICUBIC)
    lay = lay.resize((max(1, int(lay.width * s)), max(1, int(lay.height * s))), Image.BILINEAR)
    img.alpha_composite(lay, (int(cx - lay.width / 2), int(cy - lay.height / 2)))


def folder():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([140, 520, 940, 1140], radius=18, fill=(196, 160, 100, 255))
    d.rounded_rectangle([140, 480, 420, 560], radius=18, fill=(196, 160, 100, 255))
    d.rectangle([170, 560, 910, 1110], fill=PAPER + (255,))
    d.text((210, 620), "EXPEDIENTE: J. S. RUSSO", font=mono(42), fill=INK + (255,), anchor="lm")
    rnd = random.Random(4)
    for i in range(9):
        y = 700 + i * 44
        w = rnd.randrange(380, 650)
        d.rectangle([210, y, 210 + w, y + 18], fill=(70, 62, 52, 255) if i % 3 else (20, 20, 20, 255))
    return lay


def tank(d, cx, cy, s, col):
    d.rounded_rectangle([cx - 230 * s, cy - 40 * s, cx + 230 * s, cy + 70 * s], radius=int(50 * s), fill=col)
    d.polygon([(cx - 260 * s, cy - 40 * s), (cx + 260 * s, cy - 40 * s), (cx + 200 * s, cy - 100 * s),
               (cx - 200 * s, cy - 100 * s)], fill=col)
    d.rounded_rectangle([cx - 120 * s, cy - 180 * s, cx + 100 * s, cy - 95 * s], radius=int(30 * s), fill=col)
    d.rectangle([cx + 90 * s, cy - 155 * s, cx + 360 * s, cy - 130 * s], fill=col)
    for i in range(6):
        x = cx - 190 * s + i * 76 * s
        d.ellipse([x - 30 * s, cy - 10 * s, x + 30 * s, cy + 50 * s], fill=(20, 24, 16, 255))


def s_hook(img, sc, lt, t):
    pop = ease_back(lt / 0.5)
    f = cached("folder", folder)
    if pop < 0.999:
        tmp = f.resize((max(1, int(W * pop)), max(1, int(H * pop))), Image.BILINEAR)
        img.alpha_composite(tmp, (int(W / 2 - W * pop / 2), int(830 - 830 * pop)))
    else:
        img.alpha_composite(f)
    stamp(img, "CLASIFICADO", 560, 900, 110, lt - 0.6)
    title(img, "LA CONSPIRACIÓN", 360, 104, col=(255, 255, 255), glow=STAMP)
    title(img, "DE GTA 6", 470, 80, col=YELLOW, glow=STAMP)
    if line_idx(sc, t) == 1:
        k = lt_line(sc, t, 1)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        tank(ImageDraw.Draw(lay), int(540 + 700 * (1 - ease_out(k / 0.6))), 1060, 0.9, (120, 140, 70, 255))
        img.alpha_composite(lay)


def memorial_static():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([760, 380, 900, 520], fill=(255, 230, 140, 255))  # sol: de día
    d.rectangle([0, 1120, W, H], fill=(40, 60, 30, 255))
    for i, x in enumerate((90, 330, 570, 810)):
        top = 600 if i in (1, 2) else 680
        d.rectangle([x, top, x + 180, 1120], fill=(120, 122, 128, 255))
        d.rectangle([x, top, x + 180, top + 16], fill=(150, 152, 158, 255))
        rnd = random.Random(i)
        for j in range(10):
            y = top + 60 + j * 38
            if y > 1080:
                break
            d.rectangle([x + 22, y, x + 22 + rnd.randrange(80, 140), y + 10], fill=(80, 82, 88, 255))
    return lay


def man(d, cx, cy, col):
    d.ellipse([cx - 32, cy - 170, cx + 32, cy - 106], fill=col)
    d.rounded_rectangle([cx - 50, cy - 110, cx + 50, cy + 10], radius=30, fill=col)
    d.rectangle([cx - 50, cy - 10, cx + 90, cy + 26], fill=col)
    d.rectangle([cx + 60, cy, cx + 90, cy + 100], fill=col)


def s_memorial(img, sc, lt, t):
    img.alpha_composite(cached("mem", memorial_static))
    d = ImageDraw.Draw(img)
    li = line_idx(sc, t)
    # el nombre del presidente en el muro
    hl = 0.5 + 0.5 * math.sin(t * 5)
    d.rectangle([92, 940, 268, 990], fill=(255, 226, 60, int(90 + 120 * hl)))
    d.text((180, 965), "JOE S. RUSSO", font=font(23, "Black"), fill=(20, 20, 20, 255), anchor="mm")
    if li == 0:
        title(img, "SOLO DE DÍA", 420, 84, col=YELLOW, glow=(200, 120, 0))
        title(img, "CATALAN BOULEVARD · DOWNTOWN", 1170, 46, col=(255, 255, 255), glow=OLIVE)
    else:
        k = lt_line(sc, t, 1)
        man(d, 720, 1110, (24, 24, 28, 255))
        a = ease_back(k / 0.4)
        if a > 0:
            lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ld = ImageDraw.Draw(lay)
            x0, y0 = 140, 400
            ld.rounded_rectangle([x0, y0, x0 + 800 * a, y0 + 150], radius=40, fill=(255, 255, 255, 245))
            ld.polygon([(x0 + 520 * a, y0 + 150), (x0 + 600 * a, y0 + 150), (700, 900 if a > 0.9 else y0 + 160)],
                       fill=(255, 255, 255, 245))
            if a > 0.8:
                ld.text((x0 + 400, y0 + 75), "¿QUÉ PASÓ DE VERDAD?", font=font(56, "Black"), fill=INK + (255,), anchor="mm")
            img.alpha_composite(lay)


def cuban_flag(d, x, y, w, h):
    for i in range(5):
        d.rectangle([x, y + i * h / 5, x + w, y + (i + 1) * h / 5], fill=(0, 42, 143, 255) if i % 2 == 0 else (255, 255, 255, 255))
    d.polygon([(x, y), (x + w * 0.45, y + h / 2), (x, y + h)], fill=(207, 20, 43, 255))
    cx, cy, r = x + w * 0.15, y + h / 2, h * 0.16
    pts = []
    for k in range(10):
        rr = r if k % 2 == 0 else r * 0.4
        a = -math.pi / 2 + k * math.pi / 5
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    d.polygon(pts, fill=(255, 255, 255, 255))


def building():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([180, 440, 900, 1180], fill=(244, 150, 120, 255))
    d.rectangle([160, 420, 920, 460], fill=(220, 120, 96, 255))
    for r in range(4):
        for c in range(4):
            x, y = 230 + c * 170, 500 + r * 160
            d.rectangle([x, y, x + 100, y + 110], fill=(60, 90, 110, 255))
            d.rectangle([x - 8, y + 110, x + 108, y + 122], fill=(255, 255, 255, 255))
    d.rectangle([480, 1060, 600, 1180], fill=(90, 50, 40, 255))
    cuban_flag(d, 250, 700, 140, 90)
    cuban_flag(d, 690, 540, 140, 90)
    d.rectangle([0, 1180, W, H], fill=(50, 50, 54, 255))
    return lay


def clue_card(img, x, y, label, kind, a):
    if a <= 0:
        return
    lay = Image.new("RGBA", (300, 380), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([0, 0, 299, 379], fill=PAPER + (255,), outline=(120, 100, 80, 255), width=4)
    if kind == "plan":
        d.rectangle([24, 24, 276, 290], fill=(30, 70, 150, 255))
        for i in range(6):
            d.line([(24, 60 + i * 40), (276, 60 + i * 40)], fill=(80, 130, 220, 255), width=2)
        d.rectangle([70, 90, 230, 240], outline=(255, 255, 255, 255), width=5)
        d.line([(150, 90), (150, 240)], fill=(255, 255, 255, 255), width=4)
        d.rectangle([110, 240, 190, 270], outline=(255, 255, 255, 255), width=4)
    elif kind == "photo":
        d.rectangle([24, 24, 276, 290], fill=(70, 80, 90, 255))
        d.polygon([(24, 290), (130, 150), (200, 220), (276, 140), (276, 290)], fill=(40, 60, 50, 255))
        d.text((150, 60), "21·11·1965", font=mono(30), fill=(255, 255, 255, 255), anchor="mm")
    else:
        d.rounded_rectangle([30, 90, 270, 230], radius=12, fill=(30, 30, 34, 255))
        for cx in (100, 200):
            d.ellipse([cx - 36, 124, cx + 36, 196], fill=(230, 230, 230, 255))
            d.ellipse([cx - 12, 148, cx + 12, 172], fill=(30, 30, 34, 255))
    d.text((150, 335), label, font=font(42, "Black"), fill=INK + (255,), anchor="mm")
    s = ease_back(a)
    lay = lay.rotate(random.Random(label).uniform(-7, 7), expand=True, resample=Image.BICUBIC)
    lay = lay.resize((max(1, int(lay.width * s)), max(1, int(lay.height * s))), Image.BILINEAR)
    img.alpha_composite(lay, (int(x - lay.width / 2), int(y - lay.height / 2)))


def s_apartment(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        img.alpha_composite(cached("bld", building))
        title(img, "LITTLE CUBA", 340, 100, col=YELLOW, glow=STAMP)
    else:
        k = lt_line(sc, t, 1)
        title(img, "3 PISTAS", 400, 110, col=(255, 255, 255), glow=STAMP)
        for i, (lab, kind) in enumerate((("PLANOS", "plan"), ("FOTO", "photo"), ("CINTA", "tape"))):
            clue_card(img, 200 + i * 340, 800 + (i % 2) * 60, lab, kind, (k - 0.3 - i * 0.6) / 0.35)


def s_code(img, sc, lt, t):
    li = line_idx(sc, t)
    d = ImageDraw.Draw(img)
    if li == 0:
        # cinta girando
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ld = ImageDraw.Draw(lay)
        ld.rounded_rectangle([160, 520, 920, 960], radius=30, fill=(30, 30, 36, 255))
        ld.rectangle([240, 580, 840, 700], fill=PAPER + (255,))
        ld.text((540, 640), "GRABACIÓN · J.S.R.", font=mono(40), fill=INK + (255,), anchor="mm")
        for cx in (380, 700):
            ld.ellipse([cx - 90, 730, cx + 90, 910], fill=(220, 220, 220, 255))
            for s in range(6):
                a = t * 4 + s * math.pi / 3
                ld.line([(cx, 820), (cx + math.cos(a) * 70, 820 + math.sin(a) * 70)], fill=(60, 60, 60, 255), width=10)
            ld.ellipse([cx - 25, 795, cx + 25, 845], fill=(30, 30, 36, 255))
        img.alpha_composite(lay)
        k = lt_line(sc, t, 0)
        title(img, "NACIÓ: 03 · 01 · 1917", 1120, 76, col=YELLOW, glow=STAMP, appear=ease_out((k - 1.5) / 0.4))
    else:
        k = lt_line(sc, t, 1)
        code = "010317"
        n = int(clamp((k - 0.3) / 2.2) * 6 + 0.001)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ld = ImageDraw.Draw(lay)
        ld.rounded_rectangle([240, 380, 840, 1180], radius=30, fill=(40, 44, 40, 255), outline=(90, 96, 90, 255), width=6)
        ld.rectangle([290, 430, 790, 560], fill=(8, 20, 10, 255))
        shown = " ".join(code[:n].ljust(6, "_"))
        ld.text((540, 495), shown, font=mono(70), fill=TERM + (255,), anchor="mm")
        for r in range(4):
            for c in range(3):
                lab = "123456789*0#"[r * 3 + c]
                x, y = 340 + c * 200, 650 + r * 130
                pressed = n > 0 and lab == code[n - 1] and (k * 4) % 1 < 0.5
                ld.rounded_rectangle([x - 70, y - 50, x + 70, y + 50], radius=16,
                                     fill=(TERM + (255,)) if pressed else (70, 74, 70, 255))
                ld.text((x, y), lab, font=font(54, "Black"), fill=(255, 255, 255, 255), anchor="mm")
        img.alpha_composite(lay)
        if n == 6:
            stamp(img, "ACCESO", 540, 495, 90, k - 2.6, angle=-6, col=TERM)


def s_island(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = lt_line(sc, t, 0)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        d.rectangle([60, 380, 1020, 1180], fill=(20, 60, 90, 255))
        for i in range(16):
            y = 400 + i * 50
            d.arc([60 + (i * 70) % 300, y, 300 + (i * 70) % 300, y + 40], 200, 340, fill=(40, 90, 130, 255), width=3)
        d.polygon([(560, 560), (700, 520), (820, 590), (790, 690), (640, 720), (540, 650)], fill=(210, 190, 140, 255))
        d.polygon([(60, 1000), (300, 960), (520, 1040), (600, 1180), (60, 1180)], fill=(210, 190, 140, 255))
        d.text((300, 1100), "WANING SANDS", font=font(34, "Black"), fill=(80, 60, 30, 255), anchor="mm")
        # trayecto en barco
        p = clamp(k / 4)
        bx, by = lerp(320, 640, p), lerp(950, 760, p)
        for j in range(int(p * 20)):
            q = j / 20
            d.ellipse([lerp(320, 640, q) - 5, lerp(950, 760, q) - 5, lerp(320, 640, q) + 5, lerp(950, 760, q) + 5],
                      fill=(255, 255, 255, 200))
        d.polygon([(bx - 26, by), (bx + 26, by), (bx + 16, by + 18), (bx - 16, by + 18)], fill=(255, 255, 255, 255))
        img.alpha_composite(lay)
        pa = ease_back((k - 0.5) / 0.4)
        if pa > 0:
            d2 = ImageDraw.Draw(img)
            d2.ellipse([660 - 26, 600 - 26, 660 + 26, 600 + 26], fill=STAMP + (255,))
            title(img, "SHARKTOOTH ISLAND", 470, 66, col=(255, 255, 255), glow=STAMP, appear=min(1, pa))
    else:
        k = lt_line(sc, t, 1)
        a = ease_back(k / 0.5)
        lay = Image.new("RGBA", (700, 800), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        d.rectangle([0, 0, 699, 799], fill=(245, 242, 232, 255))
        d.rectangle([40, 40, 660, 640], fill=(120, 140, 160, 255))
        d.polygon([(40, 640), (40, 420), (250, 200), (360, 300), (470, 180), (660, 470), (660, 640)], fill=(80, 96, 80, 255))
        # presidente (traje) y alien dándose la mano
        d.ellipse([170, 330, 240, 400], fill=(230, 200, 170, 255))
        d.rectangle([155, 400, 255, 600], fill=(30, 30, 40, 255))
        d.ellipse([410, 300, 510, 410], fill=(150, 220, 150, 255))
        d.ellipse([425, 340, 455, 370], fill=(0, 0, 0, 255))
        d.ellipse([465, 340, 495, 370], fill=(0, 0, 0, 255))
        d.rectangle([430, 410, 490, 600], fill=(150, 220, 150, 255))
        d.line([(250, 470), (340, 490), (430, 470)], fill=(40, 40, 40, 255), width=16)
        d.text((350, 720), "CHILIAD", font=font(64, "Black"), fill=(40, 40, 60, 255), anchor="mm")
        lay = lay.rotate(-5, expand=True, resample=Image.BICUBIC)
        s = 0.95 * a
        if s > 0.01:
            lay = lay.resize((int(lay.width * s), int(lay.height * s)), Image.BILINEAR)
            img.alpha_composite(lay, (int(540 - lay.width / 2), int(790 - lay.height / 2)))
        title(img, "¿UN ALIEN?", 360, 96, col=TERM, glow=(0, 120, 40))


def gun(d, x, y, s, col, rifle=False):
    L = 330 if rifle else 160
    d.rectangle([x, y, x + L * s, y + 34 * s], fill=col)
    d.polygon([(x + 20 * s, y + 34 * s), (x + 70 * s, y + 34 * s), (x + 50 * s, y + 120 * s), (x, y + 120 * s)], fill=col)
    if rifle:
        d.polygon([(x - 120 * s, y + 10 * s), (x, y), (x, y + 60 * s), (x - 120 * s, y + 90 * s)], fill=col)
        d.rectangle([x + 110 * s, y + 34 * s, x + 140 * s, y + 110 * s], fill=col)


def s_reward(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = lt_line(sc, t, 0)
        img.alpha_composite(cached("trees", lambda: __import__("video2").treeline(9, base=1180, col=(8, 14, 8, 255))))
        title(img, "BASE SECRETA", 420, 110, col=(255, 255, 255), glow=STAMP)
        title(img, "BOSQUES DE MARIANA COUNTY", 540, 52, col=YELLOW, glow=OLIVE)
        # luz de búsqueda
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        a = math.sin(t * 1.4) * 0.6
        d.polygon([(540, 1180), (540 + math.sin(a - 0.12) * 900, 1180 - math.cos(a - 0.12) * 900),
                   (540 + math.sin(a + 0.12) * 900, 1180 - math.cos(a + 0.12) * 900)], fill=(255, 255, 220, 60))
        img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(12)))
    else:
        k = lt_line(sc, t, 1)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        if k > 0.6:
            gun(d, 160, 450, 1.0, (210, 210, 210, 255))
        if k > 1.3:
            gun(d, 560, 450, 1.1, (210, 210, 210, 255), rifle=True)
        if k > 2.0:
            tank(d, int(540 + 600 * (1 - ease_out((k - 2.0) / 0.6))), 960, 1.15, (120, 140, 70, 255))
        img.alpha_composite(lay)
        if k > 2.6:
            title(img, "PARA SIEMPRE", 1150, 76, col=YELLOW, glow=STAMP)


def s_cta(img, sc, lt, t):
    img.alpha_composite(cached("folder", folder))
    stamp(img, "DESDE EL CAP. 3", 540, 700, 80, lt - 0.3, angle=-8)
    title(img, "COMENTA «BÚNKER»", 420, 86, col=(255, 255, 255), glow=STAMP)
    if line_idx(sc, t) == 1:
        k = lt_line(sc, t, 1)
        s = 1 + 0.06 * math.sin(k * 8)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        w, h = 520 * s, 130 * s
        d.rounded_rectangle([540 - w / 2, 1000 - h / 2, 540 + w / 2, 1000 + h / 2], radius=65, fill=STAMP + (255,))
        d.text((540, 1000), "SÍGUEME  +", font=font(int(70 * s), "Black"), fill=(255, 255, 255, 255), anchor="mm")
        img.alpha_composite(lay)


DRAW = dict(hook=s_hook, memorial=s_memorial, apartment=s_apartment, code=s_code, island=s_island,
            reward=s_reward, cta=s_cta)


def make_frame_fn(scenes, groups, total, accent=STAMP):
    def frame(t):
        sc, si = scenes[-1], len(scenes) - 1
        for i, s in enumerate(scenes):
            if s["t0"] <= t < s["t1"]:
                sc, si = s, i
                break
        lt = t - sc["t0"]
        img = Image.fromarray(BG).convert("RGBA")
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        DRAW[sc["kind"]](stage, sc, lt, t)
        if lt < 0.25 and si > 0:
            s = 1.06 - 0.06 * ease_out(lt / 0.25)
            stage = stage.resize((int(W * s), int(H * s)), Image.BILINEAR).crop(
                (int((W * s - W) / 2), int((H * s - H) / 2), int((W * s - W) / 2) + W, int((H * s - H) / 2) + H))
        img.alpha_composite(stage)
        chip(img, sc["chip"], lt)
        draw_captions(img, groups, t, y=1330)
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 14, int(W * t / total), H], fill=rgba(accent, 255))
        arr = np.asarray(img.convert("RGB")).astype(np.float32) * VIG
        g = GRAIN[int(t * FPS) % len(GRAIN)]
        arr += np.repeat(np.repeat(g, 2, 0), 2, 1)[..., None]
        if si > 0 and lt < 0.12:
            arr = rgb_split(np.clip(arr, 0, 255).astype(np.uint8), 16).astype(np.float32)
            arr = arr * 0.7 + 255 * 0.3 * (1 - lt / 0.12)
        arr = scanlines(arr, 0.05)
        return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    return frame


def tension_music(total):
    """pulso de thriller: bajo ostinato en Re menor, cuerdas graves y tic-tac"""
    n = int(total * MSR) + MSR
    out = np.zeros(n, dtype=np.float32)
    beat = 60 / 92
    seq = [38, 38, 41, 38, 36, 38, 33, 36]
    k = 0
    tt = 0.0
    while tt < total:
        nn = int(beat / 2 * MSR)
        b = osc_saw(note_hz(seq[k % 8]), nn) * 0.14
        place(out, lowpass(b, 500) * adsr(nn, 0.005, 0.08, 0.4, 0.05), tt)
        tick = np.random.randn(int(0.02 * MSR)).astype(np.float32)
        tick = (tick - lowpass(tick, 6000)) * 0.12 * np.exp(-np.arange(len(tick)) / MSR * 200)
        place(out, tick, tt)
        if k % 8 == 0:
            nb = int(beat * 4 * MSR)
            pad = np.zeros(nb, dtype=np.float32)
            for m in (50, 53, 57):
                for dt in (-0.004, 0.004):
                    pad += osc_saw(note_hz(m), nb, dt) * 0.025
            place(out, lowpass(pad, 900) * adsr(nb, 0.6, 0.3, 0.8, 0.6), tt)
        if k % 4 == 0:
            kk = int(0.3 * MSR)
            kt = np.arange(kk) / MSR
            place(out, (np.sin(2 * np.pi * np.cumsum(45 + 90 * np.exp(-kt * 30)) / MSR) * np.exp(-kt * 8) * 0.3).astype(np.float32), tt)
        tt += beat / 2
        k += 1
    return out[: int(total * MSR)]


def main():
    random.seed(3)
    np.random.seed(3)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.12, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = tension_music(total)
    sfx = np.zeros_like(music)
    place(sfx, sfx_boom(), 0.0, 0.8)
    place(sfx, sfx_boom(), 0.6 + 0.3, 0.5)  # sello CLASIFICADO
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.4), max(0, sc["t0"] - 0.25), 0.55)
        place(sfx, sfx_glitch(), sc["t0"], 0.4)
    code = SCENES[3]
    k0 = code["line_spans"][1][0]
    for i in range(6):
        place(sfx, sfx_blip(1400, 0.07), k0 + 0.3 + (i + 1) * 2.2 / 6 - 0.03, 0.7)
    place(sfx, sfx_blip(880, 0.25), k0 + 2.6, 0.8)
    isl = SCENES[4]
    place(sfx, sfx_sting(), isl["line_spans"][1][0], 0.7)
    rw = SCENES[5]
    place(sfx, sfx_boom(), rw["line_spans"][1][0] + 2.0, 0.9)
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
    out = os.path.join(OUT, "video3_conspiracion_presidente_russo.mp4")
    render_video(frame, total, wav, out)
    frame(1.5).save(os.path.join(OUT, "video3_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
