"""VÍDEO 2 — 3 cosas que NUNCA debes hacer de noche en GTA 6 (ovni, ascensor, La Llorona)."""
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
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v2")

RED, GREEN, PALE, BRONZE, YELLOW = (255, 40, 40), (110, 255, 150), (220, 230, 240), (205, 127, 50), (255, 226, 60)

SCENES = [
    dict(kind="hook", chip="GTA 6 · DE NOCHE", lines=[
        ("3 cosas que nunca debes hacer de noche en GTA 6.",
         "Tres cosas que nunca debes hacer de noche en Ge Te A seis."),
        ("La última da miedo de verdad.", "La última da miedo de verdad."),
    ]),
    dict(kind="ufo", chip="NÚMERO 3", lines=[
        ("Número 3: conducir pasadas las 2 de la mañana por Kelly County, cerca del motel Starlet.",
         "Número tres: conducir pasadas las dos de la mañana por Kéli Caunti, cerca del motel Estárlet."),
        ("Si ves un coche abandonado con las puertas abiertas, mirando al bosque… síguelo.",
         "Si ves un coche abandonado, con las puertas abiertas, mirando al bosque... síguelo."),
        ("En el claro hay un ovni. Si te abduce, desbloqueas un trofeo: The Truth Is Out There.",
         "En el claro hay un ovni. Si te abduce, desbloqueas un trofeo: De Truz is aut der."),
    ]),
    dict(kind="elevator", chip="NÚMERO 2", lines=[
        ("Número 2: coger el ascensor de noche en West Ocean Beach.",
         "Número dos: coger el ascensor de noche en Uest Óushen Bich."),
        ("En el edificio Haymarket, si un ascensor está fuera de servicio, llama al otro.",
         "En el edificio Jéimarket, si un ascensor está fuera de servicio, llama al otro."),
        ("Si llega lleno de globos… sube a la azotea. Hay un payaso esperándote.",
         "Si llega lleno de globos... sube a la azotea. Hay un payaso esperándote."),
    ]),
    dict(kind="llorona", chip="NÚMERO 1", lines=[
        ("Número 1: ir solo por las carreteras de Lummox County entre la 1 y las 4 de la mañana.",
         "Número uno: ir solo por las carreteras de Lúmox Caunti, entre la una y las cuatro de la mañana."),
        ("Si el coche empieza a fallar, mira la carretera.", "Si el coche empieza a fallar, mira la carretera."),
        ("Hay una mujer arrastrándose. Es La Llorona.", "Hay una mujer arrastrándose. Es La Llorona."),
        ("Si sales del coche y la llamas, su llanto empieza a sonar por la radio…",
         "Si sales del coche y la llamas, su llanto empieza a sonar por la radio."),
        ("…y ese coche se queda embrujado.", "Y ese coche... se queda embrujado."),
    ]),
    dict(kind="cta", chip="GTA 6 · COSAS RARAS", tail=1.4, lines=[
        ("¿Cuál te da más miedo? Te leo en comentarios.", "¿Cuál te da más miedo? Te leo en comentarios."),
        ("Sígueme para más cosas raras de GTA 6.", "Sígueme para más cosas raras de Ge Te A seis."),
    ]),
]

BG = vgradient(W, H, [(0, (4, 6, 18)), (0.5, (10, 18, 34)), (0.62, (14, 22, 36)), (1, (2, 3, 8))])
VIG = vignette_mask(0.6)


def make_fog():
    rnd = np.random.RandomState(7)
    small = rnd.rand(40, 18).astype(np.float32)
    img = Image.fromarray((small * 255).astype(np.uint8)).resize((W * 2, H), Image.BICUBIC)
    img = img.filter(ImageFilter.GaussianBlur(60))
    a = np.asarray(img).astype(np.float32) / 255
    return np.clip((a - 0.35) * 1.6, 0, 1)


FOG = make_fog()
GRAIN = [np.random.RandomState(i).normal(0, 9, (H // 2, W // 2)).astype(np.float32) for i in range(6)]


def chip(img, text, lt):
    a = ease_out(lt / 0.35)
    f = font(40, "ExtraBold")
    w = f.getlength(text) + 60
    y = 250 - 30 * (1 - a)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rounded_rectangle([W / 2 - w / 2, y - 34, W / 2 + w / 2, y + 34], radius=34, fill=rgba(RED, int(235 * a)))
    d.text((W / 2, y), text, font=f, fill=(255, 255, 255, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


_static = {}


def cached(key, fn):
    if key not in _static:
        _static[key] = fn()
    return _static[key]


def ltime(sc, t, i):
    return t - sc["line_spans"][i][0]


def moon_layer(cx, cy, r):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(235, 235, 225, 255))
    rnd = random.Random(2)
    for _ in range(9):
        x, y, rr = cx + rnd.uniform(-0.6, 0.6) * r, cy + rnd.uniform(-0.6, 0.6) * r, rnd.uniform(0.06, 0.18) * r
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=(205, 205, 200, 255))
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    g = lay.filter(ImageFilter.GaussianBlur(50))
    out.alpha_composite(g)
    out.alpha_composite(g)
    out.alpha_composite(lay)
    return out


def treeline(seed=1, base=1160, col=(2, 4, 10, 255)):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(seed)
    x = -40
    while x < W + 40:
        h = rnd.randrange(220, 420)
        w = rnd.randrange(70, 130)
        for k in range(5):
            f = k / 5
            yy = base - h * f - 40
            ww = w * (1 - f * 0.8)
            d.polygon([(x - ww, yy + 70), (x, yy - h / 5), (x + ww, yy + 70)], fill=col)
        d.rectangle([x - 8, base - 60, x + 8, base], fill=col)
        x += rnd.randrange(50, 90)
    d.rectangle([0, base, W, H], fill=col)
    return lay


def big_text(img, text, y, size, col, glow, appear=1.0, shake=0):
    title(img, text, y + shake, size, col=col, glow=glow, appear=appear)


# ------------------------------------------------------------------ escenas
def s_hook(img, sc, lt, t):
    img.alpha_composite(cached("moon", lambda: moon_layer(540, 930, 200)))
    img.alpha_composite(cached("trees", lambda: treeline(3)))
    pop = ease_back(lt / 0.45)
    big_text(img, "3 COSAS", 420 - 40 * (1 - pop), 200, (255, 255, 255), RED)
    big_text(img, "QUE NUNCA DEBES HACER", 560, 66, YELLOW, RED, appear=ease_out((lt - 0.4) / 0.4))
    big_text(img, "DE NOCHE EN GTA 6", 650, 66, (255, 255, 255), RED, appear=ease_out((lt - 0.8) / 0.4))
    if line_idx(sc, t) == 1:
        k = ltime(sc, t, 1)
        sh = random.Random(int(t * 30)).randint(-5, 5)
        big_text(img, "LA ÚLTIMA DA MIEDO", 1120, 70, RED, (120, 0, 0), appear=ease_out(k / 0.3), shake=sh)


def car_side(d, cx, cy, col, doors_open=True):
    d.rounded_rectangle([cx - 230, cy - 70, cx + 230, cy + 30], radius=30, fill=col)
    d.polygon([(cx - 140, cy - 70), (cx - 90, cy - 150), (cx + 90, cy - 150), (cx + 150, cy - 70)], fill=col)
    for x in (cx - 140, cx + 140):
        d.ellipse([x - 52, cy - 20, x + 52, cy + 84], fill=(0, 0, 0, 255))
        d.ellipse([x - 26, cy + 6, x + 26, cy + 58], fill=(40, 44, 54, 255))
    if doors_open:
        d.polygon([(cx - 80, cy - 140), (cx - 150, cy - 210), (cx - 160, cy - 60), (cx - 80, cy + 10)], fill=col)
        d.polygon([(cx + 20, cy - 140), (cx - 30, cy - 215), (cx - 40, cy - 70), (cx + 20, cy + 10)], fill=col)


def s_ufo(img, sc, lt, t):
    li = line_idx(sc, t)
    img.alpha_composite(cached("trees2", lambda: treeline(8, base=1180)))
    d = ImageDraw.Draw(img)
    if li == 0:
        k = ltime(sc, t, 0)
        mins = 120 + int(clamp(k / 2.0) * 7)
        big_text(img, f"0{mins // 60}:{mins % 60:02d}", 640, 200, (255, 255, 255), GREEN)
        big_text(img, "KELLY COUNTY", 840, 84, YELLOW, (0, 120, 60))
        big_text(img, "CERCA DEL MOTEL STARLET", 940, 50, (220, 220, 220), (0, 80, 40))
    if li >= 1:
        # coche abandonado: puertas abiertas y faros hacia el bosque
        beam = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(beam)
        on = (int(t * 7) % 9) != 0
        if on:
            bd.polygon([(770, 1150), (1080, 1050), (1080, 1240)], fill=(255, 245, 200, 90))
        img.alpha_composite(beam.filter(ImageFilter.GaussianBlur(20)))
        car_side(d, 520, 1170, (14, 16, 24, 255))
        d.ellipse([735, 1125, 765, 1145], fill=(255, 245, 200, 255) if on else (60, 60, 50, 255))
    if li == 2:
        k = ltime(sc, t, 2)
        a = ease_out(k / 0.8)
        ux, uy = 540, 560 + 20 * math.sin(t * 2)
        beam = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(beam)
        pulse = 0.6 + 0.4 * math.sin(t * 9)
        bd.polygon([(ux - 70, uy + 30), (ux + 70, uy + 30), (ux + 300, 1180), (ux - 300, 1180)],
                   fill=rgba(GREEN, int(110 * a * pulse)))
        img.alpha_composite(beam.filter(ImageFilter.GaussianBlur(14)))
        sau = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sau)
        sd.ellipse([ux - 110, uy - 90, ux + 110, uy + 10], fill=(150, 220, 190, int(255 * a)))
        sd.ellipse([ux - 260, uy - 35, ux + 260, uy + 45], fill=(70, 80, 95, int(255 * a)))
        for i in range(7):
            ang = t * 3 + i * 2 * math.pi / 7
            lx = ux + math.cos(ang) * 210
            if math.sin(ang) > -0.2:
                sd.ellipse([lx - 14, uy - 4, lx + 14, uy + 24], fill=rgba(GREEN if i % 2 else YELLOW, int(255 * a)))
        img.alpha_composite(neon_glow_layer(sau, 18, 1))
        if k > 2.6:
            # tarjeta de trofeo
            tk = ease_back((k - 2.6) / 0.5)
            card = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            cd = ImageDraw.Draw(card)
            y = 380 - 120 * (1 - tk)
            cd.rounded_rectangle([110, y - 75, 970, y + 75], radius=24, fill=(15, 15, 20, 235),
                                 outline=rgba(BRONZE, 255), width=5)
            cd.ellipse([140, y - 50, 240, y + 50], fill=rgba(BRONZE, 255))
            cd.polygon([(170, y - 22), (210, y - 22), (204, y + 8), (176, y + 8)], fill=(90, 50, 20, 255))
            cd.rectangle([184, y + 8, 196, y + 24], fill=(90, 50, 20, 255))
            cd.rectangle([172, y + 24, 208, y + 32], fill=(90, 50, 20, 255))
            cd.text((270, y - 24), "TROFEO DESBLOQUEADO", font=font(32, "Bold"), fill=rgba(BRONZE, 255), anchor="lm")
            cd.text((270, y + 22), "The Truth Is Out There", font=font(48, "Black"), fill=(255, 255, 255, 255), anchor="lm")
            img.alpha_composite(card)


def elevator_static():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([0, 380, W, 1240], fill=(32, 30, 34, 255))
    for x in range(0, W, 120):
        d.line([(x, 380), (x, 1240)], fill=(26, 24, 28, 255), width=4)
    for cx in (290, 790):
        d.rectangle([cx - 210, 560, cx + 210, 1240], fill=(70, 70, 76, 255))
        d.rectangle([cx - 190, 580, cx + 190, 1240], fill=(16, 14, 18, 255))
        d.rounded_rectangle([cx - 90, 450, cx + 90, 530], radius=12, fill=(10, 10, 10, 255))
    d.rectangle([0, 1240, W, H], fill=(14, 12, 14, 255))
    return lay


def balloons(d, t, k, cx):
    rnd = random.Random(11)
    for i in range(9):
        bx = cx + rnd.uniform(-150, 150)
        by = 760 + rnd.uniform(-120, 200) - 30 * math.sin(t * 1.5 + i)
        r = rnd.uniform(48, 70)
        col = (rnd.choice([200, 220, 235]), 20, 30, 255)
        d.line([(bx, by + r), (bx + 10 * math.sin(t + i), by + r + 260)], fill=(200, 200, 200, 160), width=2)
        d.ellipse([bx - r * 0.85, by - r, bx + r * 0.85, by + r], fill=col)
        d.ellipse([bx - r * 0.45, by - r * 0.6, bx - r * 0.15, by - r * 0.2], fill=(255, 140, 140, 200))


def s_elevator(img, sc, lt, t):
    img.alpha_composite(cached("elev", elevator_static))
    li = line_idx(sc, t)
    d = ImageDraw.Draw(img)
    # cartel de fuera de servicio en el ascensor izquierdo
    d.rectangle([150, 760, 430, 900], fill=(240, 210, 40, 255))
    d.text((290, 805), "FUERA DE", font=font(40, "Black"), fill=(20, 20, 20, 255), anchor="mm")
    d.text((290, 855), "SERVICIO", font=font(40, "Black"), fill=(20, 20, 20, 255), anchor="mm")
    for cx, txt in ((290, "--"), (790, str(1 + int(t * 1.3) % 9) if li < 2 else "1")):
        d.text((cx, 490), txt, font=mono(56), fill=rgba(RED, 255), anchor="mm")
    k = ltime(sc, t, 2) if li == 2 else -1
    op = ease_in_out(k / 1.0) if k >= 0 else 0
    if op > 0:
        inner = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        idr = ImageDraw.Draw(inner)
        idr.rectangle([600, 580, 980, 1240], fill=(60, 8, 10, 255))
        balloons(idr, t, k, 790)
        if k > 2.4:
            # dos ojos que brillan al fondo
            ea = clamp((k - 2.4) / 0.3)
            for ex in (750, 830):
                idr.ellipse([ex - 16, 690, ex + 16, 712], fill=(255, 200, 40, int(255 * ea)))
        img.alpha_composite(inner)
        gap = 190 * op
        d.rectangle([600, 580, 790 - gap, 1240], fill=(80, 80, 86, 255))
        d.rectangle([790 + gap, 580, 980, 1240], fill=(80, 80, 86, 255))
    else:
        d.rectangle([600, 580, 787, 1240], fill=(80, 80, 86, 255))
        d.rectangle([793, 580, 980, 1240], fill=(80, 80, 86, 255))
    if li == 0:
        big_text(img, "WEST OCEAN BEACH", 380, 76, (255, 255, 255), RED)
    elif li == 1:
        big_text(img, "EDIFICIO HAYMARKET", 380, 76, YELLOW, RED)
    else:
        big_text(img, "SUBE A LA AZOTEA…" if k < 2.4 else "NO ESTÁS SOLO", 380, 76, (255, 255, 255), RED)
        if 2.4 < k < 2.75:
            img.alpha_composite(Image.new("RGBA", (W, H), (200, 0, 0, int(140 * (1 - (k - 2.4) / 0.35)))))


def ghost(cx, cy, s, a):
    """mujer pálida gateando hacia cámara, con el pelo largo tapándole la cara"""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    body = (210, 214, 220, int(255 * a))
    hair = (6, 6, 8, int(255 * a))
    d.ellipse([cx - 120 * s, cy - 40 * s, cx + 120 * s, cy + 40 * s], fill=body)          # hombros
    d.polygon([(cx - 90 * s, cy - 20 * s), (cx + 90 * s, cy - 20 * s), (cx + 40 * s, cy - 90 * s),
               (cx - 40 * s, cy - 90 * s)], fill=(170, 174, 182, int(255 * a)))          # espalda al fondo
    for side in (-1, 1):                                                                 # brazos y manos
        sx, sy = cx + side * 105 * s, cy
        hx, hy = cx + side * 250 * s, cy + 120 * s
        d.line([(sx, sy), (cx + side * 215 * s, cy + 10 * s), (hx, hy)], fill=body, width=int(26 * s), joint="curve")
        for f in range(4):
            d.line([(hx, hy), (hx + side * (f * 9 - 6) * s, hy + 26 * s)], fill=body, width=int(6 * s))
    d.ellipse([cx - 55 * s, cy - 30 * s, cx + 55 * s, cy + 70 * s], fill=body)           # cabeza
    rnd = random.Random(4)
    for i in range(26):                                                                  # pelo hasta el suelo
        x0 = cx + (-50 + i * 4.0) * s
        x1 = x0 + rnd.uniform(-12, 12) * s + (x0 - cx) * 0.15
        y1 = cy + rnd.uniform(110, 160) * s
        d.polygon([(x0 - 6 * s, cy - 32 * s), (x0 + 6 * s, cy - 32 * s), (x1 + 2 * s, y1), (x1 - 2 * s, y1)], fill=hair)
    d.ellipse([cx - 58 * s, cy - 40 * s, cx + 58 * s, cy + 30 * s], fill=hair)
    return lay.filter(ImageFilter.GaussianBlur(1.0))


def s_llorona(img, sc, lt, t):
    li = line_idx(sc, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    hz = 760
    d.polygon([(500, hz), (580, hz), (1300, 1500), (-220, 1500)], fill=(44, 44, 50, 255))
    for j in range(10):  # líneas discontinuas que avanzan
        z = ((j + (t * 1.2) % 1) / 10)
        y0 = hz + (1500 - hz) * z ** 2
        y1 = hz + (1500 - hz) * min(1, (z + 0.04)) ** 2
        w0, w1 = 3 + 30 * z ** 2, 3 + 30 * (z + 0.04) ** 2
        d.polygon([(540 - w0 / 2, y0), (540 + w0 / 2, y0), (540 + w1 / 2, y1), (540 - w1 / 2, y1)], fill=(200, 180, 90, 255))
    img.alpha_composite(lay)
    img.alpha_composite(cached("trees3", lambda: treeline(21, base=hz + 10)))
    # faros: parpadean si el coche falla
    failing = li >= 1
    rnd = random.Random(int(t * 14))
    on = not failing or rnd.random() > 0.3
    if on:
        hl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        hd = ImageDraw.Draw(hl)
        hd.polygon([(140, 1500), (940, 1500), (640, hz + 30), (440, hz + 30)], fill=(255, 240, 190, 120))
        img.alpha_composite(hl.filter(ImageFilter.GaussianBlur(40)))
    if li >= 2:
        k = ltime(sc, t, 2)
        s = 0.9 + 0.15 * clamp(k / 6)
        a = (0.9 if on else 0.35) * ease_out(k / 0.25)
        img.alpha_composite(ghost(540, 900, s, a))
    # salpicadero
    dash = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dash)
    dd.rectangle([0, 1180, W, H], fill=(6, 6, 8, 255))
    dd.ellipse([-200, 1120, 1280, 1300], fill=(6, 6, 8, 255))
    dd.ellipse([330, 1060, 750, 1480], outline=(14, 14, 18, 255), width=40)
    img.alpha_composite(dash)
    if li == 0:
        k = ltime(sc, t, 0)
        mins = 60 + int(clamp(k / 4.5) * 180)
        big_text(img, f"0{mins // 60}:{mins % 60:02d}", 480, 170, (255, 255, 255), RED)
        big_text(img, "LUMMOX COUNTY · SOLO", 640, 64, YELLOW, RED)
    elif li == 1:
        big_text(img, "EL COCHE FALLA…", 480, 90, RED, (100, 0, 0), shake=rnd.randint(-6, 6))
    elif li == 2:
        big_text(img, "LA LLORONA", 480, 130, (255, 255, 255), RED, shake=rnd.randint(-4, 4))
    elif li >= 3:
        # radio con la onda del llanto
        rad = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        rd = ImageDraw.Draw(rad)
        rd.rounded_rectangle([240, 400, 840, 600], radius=20, fill=(10, 20, 14, 240), outline=(60, 255, 140, 255), width=4)
        rd.text((540, 440), "RADIO · SIN SEÑAL", font=mono(36), fill=(60, 255, 140, 255), anchor="mm")
        pts = [(280 + i * 10, 530 + math.sin(i * 0.7 + t * 18) * 30 * random.Random(int(t * 20) + i).random()) for i in range(53)]
        rd.line(pts, fill=(60, 255, 140, 255), width=4)
        img.alpha_composite(neon_glow_layer(rad, 10, 1))
        if li == 4:
            big_text(img, "COCHE EMBRUJADO", 700, 100, RED, (110, 0, 0), shake=rnd.randint(-5, 5))


def s_cta(img, sc, lt, t):
    img.alpha_composite(cached("moon2", lambda: moon_layer(540, 1020, 150)))
    big_text(img, "¿CUÁL TE DA MÁS MIEDO?", 400, 76, (255, 255, 255), RED)
    opts = [("3", "EL OVNI", GREEN), ("2", "EL ASCENSOR", YELLOW), ("1", "LA LLORONA", RED)]
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (n, txt, col) in enumerate(opts):
        a = ease_out((lt - 0.2 - i * 0.25) / 0.35)
        y = 540 + i * 130
        x = 140 - 80 * (1 - a)
        d.rounded_rectangle([x, y - 50, x + 800, y + 50], radius=50, fill=(15, 15, 22, int(230 * a)),
                            outline=rgba(col, int(255 * a)), width=4)
        d.text((x + 60, y), n, font=font(56, "Black"), fill=rgba(col, int(255 * a)), anchor="mm")
        d.text((x + 120, y), txt, font=font(52, "Black"), fill=(255, 255, 255, int(255 * a)), anchor="lm")
    img.alpha_composite(lay)
    if line_idx(sc, t) == 1:
        k = ltime(sc, t, 1)
        s = 1 + 0.06 * math.sin(k * 8)
        b = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(b)
        w, h = 520 * s, 130 * s
        bd.rounded_rectangle([540 - w / 2, 1160 - h / 2, 540 + w / 2, 1160 + h / 2], radius=65, fill=rgba(RED, 255))
        bd.text((540, 1160), "SÍGUEME  +", font=font(int(70 * s), "Black"), fill=(255, 255, 255, 255), anchor="mm")
        img.alpha_composite(neon_glow_layer(b, 20, 1))


DRAW = dict(hook=s_hook, ufo=s_ufo, elevator=s_elevator, llorona=s_llorona, cta=s_cta)


def make_frame_fn(scenes, groups, total):
    def frame(t):
        sc, si = scenes[-1], len(scenes) - 1
        for i, s in enumerate(scenes):
            if s["t0"] <= t < s["t1"]:
                sc, si = s, i
                break
        lt = t - sc["t0"]
        img = Image.fromarray(BG).convert("RGBA")
        # niebla que se desplaza
        off = int(t * 40) % W
        fog = FOG[:, off:off + W]
        fa = np.zeros((H, W, 4), dtype=np.uint8)
        fa[..., :3] = (120, 130, 150)
        fa[..., 3] = (fog * 70).astype(np.uint8)
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        DRAW[sc["kind"]](stage, sc, lt, t)
        if lt < 0.25 and si > 0:
            s = 1.08 - 0.08 * ease_out(lt / 0.25)
            stage = stage.resize((int(W * s), int(H * s)), Image.BILINEAR).crop(
                (int((W * s - W) / 2), int((H * s - H) / 2), int((W * s - W) / 2) + W, int((H * s - H) / 2) + H))
        img.alpha_composite(stage)
        img.alpha_composite(Image.fromarray(fa, "RGBA"))
        chip(img, sc["chip"], lt)
        draw_captions(img, groups, t, y=1330)
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 14, int(W * t / total), H], fill=rgba(RED, 255))
        arr = np.asarray(img.convert("RGB")).astype(np.float32) * VIG
        g = GRAIN[int(t * FPS) % len(GRAIN)]
        arr += np.repeat(np.repeat(g, 2, 0), 2, 1)[..., None]
        flick = 1.0 - (0.12 if random.Random(int(t * FPS)).random() < 0.06 else 0)
        arr *= flick
        if si > 0 and lt < 0.14:
            arr = rgb_split(np.clip(arr, 0, 255).astype(np.uint8), 22).astype(np.float32)
            arr = arr * (0.4 + 0.6 * lt / 0.14)
        return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    return frame


def horror_music(total):
    n = int(total * MSR) + MSR
    tt = np.arange(n) / MSR
    drone = np.zeros(n, dtype=np.float32)
    for f, dt in ((41.2, 0.0), (41.2, 0.004), (61.7, -0.003), (82.4, 0.002)):
        drone += osc_saw(f, n, dt) * 0.06
    drone = lowpass(drone, 300) * (0.75 + 0.25 * np.sin(2 * np.pi * 0.07 * tt))
    wind = lowpass(np.random.randn(n).astype(np.float32), 700) * 0.12 * (0.5 + 0.5 * np.sin(2 * np.pi * 0.11 * tt + 1))
    eerie = (np.sin(2 * np.pi * (880 + 30 * np.sin(2 * np.pi * 0.3 * tt)) * tt) * 0.012).astype(np.float32)
    eerie *= (0.5 + 0.5 * np.sin(2 * np.pi * 0.05 * tt)).astype(np.float32)
    out = drone + wind + eerie
    # latido
    for b in np.arange(0.0, total, 1.0):
        for off, g in ((0, 1.0), (0.22, 0.7)):
            k = int(0.25 * MSR)
            kt = np.arange(k) / MSR
            beat = np.sin(2 * np.pi * 48 * kt) * np.exp(-kt * 18) * 0.35 * g
            place(out, beat.astype(np.float32), b + off)
    return out[: int(total * MSR)].astype(np.float32)


def main():
    random.seed(2)
    np.random.seed(2)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.06, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = horror_music(total)
    sfx = np.zeros_like(music)
    place(sfx, sfx_sting(), 0.0, 0.8)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.5, up=False), max(0, sc["t0"] - 0.3), 0.6)
        place(sfx, sfx_glitch(0.25), sc["t0"], 0.6)
    elev = SCENES[2]
    place(sfx, sfx_sting(), elev["line_spans"][2][0] + 2.4, 0.9)
    ll = SCENES[3]
    t_fail = ll["line_spans"][1][0]
    for i in range(10):
        place(sfx, sfx_glitch(0.12), t_fail + i * 0.27 + random.uniform(0, 0.1), 0.45)
    place(sfx, sfx_riser(1.0), ll["line_spans"][2][0] - 1.0, 0.5)
    place(sfx, sfx_sting(), ll["line_spans"][2][0], 1.0)
    for i in range(6):
        place(sfx, sfx_glitch(0.2), ll["line_spans"][3][0] + i * 0.5, 0.35)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music, sfx, wav, duck=0.5)
    frame = make_frame_fn(SCENES, groups, total)
    if len(sys.argv) > 1 and sys.argv[1] == "--preview":
        k = 0
        for sc in SCENES:
            for a, b in sc["line_spans"]:
                frame(a + (b - a) * 0.8).save(os.path.join(CACHE, f"prev_{k:02d}.png"))
                k += 1
        return
    out = os.path.join(OUT, "video2_3_cosas_de_noche.mp4")
    render_video(frame, total, wav, out)
    frame(1.2).save(os.path.join(OUT, "video2_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
