"""VÍDEO RE-2 — Resident Evil Veronica (remake de Code: Veronica): todo lo que enseñó Capcom en The Game Awards."""
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from re_common import *  # noqa

BASE = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(BASE, "videos", "re2_resident_evil_veronica.mp4")
CACHE = os.path.join(BASE, ".cache", "re2")

BLUE, ORANGE = (90, 150, 255), (255, 140, 40)

SCENES = [
    dict(kind="hook", chip="RESIDENT EVIL VERONICA", lines=[
        ("El remake más pedido de Resident Evil ya tiene ventana de lanzamiento.",
         "El remake más pedido de Résident Ívil ya tiene ventana de lanzamiento."),
        ("Y Capcom ha confirmado algo que preocupaba a muchos fans.",
         "Y Cápcom ha confirmado algo que preocupaba a muchos fans."),
    ]),
    dict(kind="remake", chip="QUÉ ES", lines=[
        ("Es el remake de Code: Veronica, el clásico de Dreamcast del año 2000…",
         "Es el remake de Cód Verónica, el clásico de Drímcast del año dos mil."),
        ("…rehecho desde cero con el RE Engine.", "Rehecho desde cero con el Ar I Énchin."),
    ]),
    dict(kind="date", chip="CUÁNDO", lines=[
        ("Sale en otoño de 2027 en PS5, Xbox Series, Switch 2 y PC.",
         "Sale en otoño de dos mil veintisiete, en Pe Ese cinco, Équis Box Síries, Suich dos, y Pe Ce."),
    ]),
    dict(kind="camera", chip="LA CÁMARA", lines=[
        ("El primer teaser era en primera persona y muchos se asustaron.",
         "El primer tíser era en primera persona, y muchos se asustaron."),
        ("Pero Capcom lo ha aclarado: es totalmente en tercera persona…",
         "Pero Cápcom lo ha aclarado: es totalmente en tercera persona."),
        ("…como los remakes de RE2 y RE4, y del mismo equipo.",
         "Como los remakes de Résident Ívil dos y cuatro, y del mismo equipo."),
    ]),
    dict(kind="story", chip="LA HISTORIA", lines=[
        ("Claire Redfield busca a su hermano Chris, pero Umbrella la captura…",
         "Cler Rédfild busca a su hermano Kris, pero Ambrela la captura."),
        ("…y acaba encerrada en la isla Rockfort, rodeada de zombis.",
         "Y acaba encerrada en la isla Rócfort, rodeada de zombis."),
    ]),
    dict(kind="cast", chip="QUIÉN VUELVE", lines=[
        ("En el tráiler ya salen Steve Burnside, apuntándole con su pistola…",
         "En el tráiler ya salen Stiv Bérnsaid, apuntándole con su pistola."),
        ("…y Alfred Ashford, el villano más teatral de la saga.",
         "Y Álfred Áshford, el villano más teatral de la saga."),
    ]),
    dict(kind="rumor", chip="RUMOR", chip_col=(200, 150, 0), lines=[
        ("Y un rumor: la isla podría ser semiabierta y más grande que el mapa de Requiem.",
         "Y un rumor: la isla podría ser semiabierta, y más grande que el mapa de Réquiem."),
        ("Ojo: no está confirmado.", "Ojo: no está confirmado."),
    ]),
    dict(kind="cta", chip="TU APUESTA", tail=1.4, lines=[
        ("En el original volvía Wesker. ¿Crees que saldrá en el remake?",
         "En el original volvía Uésker. ¿Crees que saldrá en el remake?"),
        ("Sígueme para no perderte nada de Resident Evil Veronica.",
         "Sígueme para no perderte nada de Résident Ívil Verónica."),
    ]),
]


def island(base=1180):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    col = (6, 8, 10, 255)
    d.polygon([(0, base), (60, 1020), (200, 960), (330, 990), (420, 900), (560, 880), (700, 930), (820, 900), (960, 980), (W, 1000), (W, base)], fill=col)
    # prisión: muros, torre y reflector
    d.rectangle([380, 760, 760, 920], fill=col)
    for x in range(380, 760, 40):
        d.rectangle([x, 740, x + 22, 762], fill=col)
    d.rectangle([600, 560, 660, 760], fill=col)
    d.rectangle([580, 540, 680, 580], fill=col)
    d.rectangle([0, base, W, H], fill=(4, 6, 10, 255))
    return lay


def sea(d, t, base):
    for i in range(14):
        y = base + 20 + i * 40
        off = (t * 40 + i * 37) % 120
        for x in range(-120, W + 120, 120):
            d.arc([x + off, y, x + off + 90, y + 24], 200, 340, fill=(40, 60, 90, 160), width=3)


def s_hook(img, sc, lt, t):
    li = line_idx(sc, t)
    flash = (int(t * 10) % 37) in (0, 1)
    if flash:
        img.alpha_composite(Image.new("RGBA", (W, H), (180, 200, 255, 60)))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([100, 620, 980, 1300], fill=(110, 20, 30, 200))
    gd.ellipse([150, 560, 330, 740], fill=(235, 235, 225, 255))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(90)))
    moon = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(moon).ellipse([180, 590, 300, 710], fill=(235, 235, 225, 255))
    img.alpha_composite(neon_glow_layer(moon, 30, 1))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    a = math.sin(t * 1.2) * 0.8
    d.polygon([(630, 560), (630 + math.sin(a - 0.08) * 1200, 560 - math.cos(a - 0.08) * 1200),
               (630 + math.sin(a + 0.08) * 1200, 560 - math.cos(a + 0.08) * 1200)], fill=(255, 250, 220, 50))
    img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(10)))
    img.alpha_composite(cached("island", island))
    title(img, "RESIDENT EVIL", 360, 80, col=(255, 255, 255))
    title(img, "VERONICA", 470, 150, col=RED, glow=BLOOD)
    if li == 1:
        stamp(img, "CONFIRMADO", 540, 1110, 90, lt_line(sc, t, 1) - 1.5, angle=-6, col=TOXIC)


def s_remake(img, sc, lt, t):
    li = line_idx(sc, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    # izquierda: pantalla de tubo con imagen pixelada
    d.rounded_rectangle([70, 560, 500, 940], radius=30, fill=(40, 38, 44, 255))
    small = Image.new("RGB", (24, 18), (20, 20, 40))
    sd = ImageDraw.Draw(small)
    sd.rectangle([0, 12, 24, 18], fill=(30, 40, 30))
    sd.rectangle([9, 4, 15, 12], fill=(120, 110, 100))
    sd.rectangle([11, 1, 13, 4], fill=(120, 110, 100))
    sd.point([(4, 3), (19, 2), (21, 6)], fill=(255, 255, 200))
    lay.paste(small.resize((370, 290), Image.NEAREST), (100, 590))
    d.text((285, 1000), "2000", font=font(80, "Black"), fill=(200, 200, 200, 255), anchor="mm")
    d.text((285, 1070), "DREAMCAST", font=mono(34), fill=(160, 160, 160, 255), anchor="mm")
    img.alpha_composite(lay)
    if li == 1:
        k = lt_line(sc, t, 1)
        a = ease_out(k / 0.5)
        dd = ImageDraw.Draw(img)
        dd.polygon([(520, 740), (560, 760), (520, 780)], fill=rgba(RED, int(255 * a)))
        r = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        rd = ImageDraw.Draw(r)
        rd.rounded_rectangle([580, 560, 1010, 940], radius=30, fill=(16, 18, 22, int(255 * a)), outline=rgba(RED, int(255 * a)), width=4)
        grad = Image.fromarray(vgradient(370, 290, [(0, (20, 30, 60)), (0.6, (60, 30, 40)), (1, (10, 10, 14))])).convert("RGBA")
        gd = ImageDraw.Draw(grad)
        gd.polygon([(0, 290), (0, 220), (120, 200), (180, 120), (240, 130), (250, 60), (290, 60), (300, 130), (370, 200), (370, 290)], fill=(8, 8, 10, 255))
        gd.ellipse([40, 30, 90, 80], fill=(240, 240, 220, 255))
        grad.putalpha(int(255 * a))
        r.alpha_composite(grad, (610, 590))
        rd.text((795, 1000), "2027", font=font(80, "Black"), fill=rgba(RED, int(255 * a)), anchor="mm")
        rd.text((795, 1070), "RE ENGINE", font=mono(34), fill=(220, 220, 220, int(255 * a)), anchor="mm")
        img.alpha_composite(r)
    title(img, "REMAKE DE CODE: VERONICA", 400, 66)


def s_date(img, sc, lt, t):
    d = ImageDraw.Draw(img)
    rnd = random.Random(3)
    for i in range(28):  # hojas de otoño cayendo
        x = (rnd.uniform(0, W) + math.sin(t + i) * 40) % W
        y = (rnd.uniform(0, H) + t * rnd.uniform(60, 140)) % 1250
        r = rnd.uniform(10, 22)
        ang = t * 2 + i
        pts = [(x + math.cos(ang + k * math.pi / 2) * r * (1 if k % 2 == 0 else 0.45),
                y + math.sin(ang + k * math.pi / 2) * r * (1 if k % 2 == 0 else 0.45)) for k in range(4)]
        d.polygon(pts, fill=rnd.choice([(200, 80, 20, 220), (230, 140, 30, 220), (150, 40, 20, 220)]))
    pop = ease_back(lt / 0.5)
    title(img, "OTOÑO", 560 - 30 * (1 - pop), 190, col=ORANGE, glow=(140, 50, 0))
    title(img, "2027", 760, 190, col=(255, 255, 255), glow=(140, 50, 0), appear=ease_out((lt - 0.3) / 0.4))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    plats = ["PS5", "XBOX SERIES", "SWITCH 2", "PC"]
    f = font(44, "Black")
    ws = [f.getlength(p) + 60 for p in plats]
    rows = [plats[:2], plats[2:]]
    for r, row in enumerate(rows):
        tw = sum(f.getlength(p) + 60 for p in row) + 30 * (len(row) - 1)
        x = W / 2 - tw / 2
        for j, p in enumerate(row):
            i = r * 2 + j
            a = ease_back((lt - 1.6 - i * 0.35) / 0.35)
            w = f.getlength(p) + 60
            if a > 0:
                y = 960 + r * 110
                ld.rounded_rectangle([x, y - 40, x + w, y + 40], radius=40, fill=(20, 20, 24, 240), outline=rgba(ORANGE, 255), width=4)
                ld.text((x + w / 2, y), p, font=f, fill=(255, 255, 255, 255), anchor="mm")
            x += w + 30
    img.alpha_composite(lay)


def corridor():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    vx, vy = 540, 720
    d.polygon([(0, 380), (vx - 90, vy - 90), (vx + 90, vy - 90), (W, 380)], fill=(22, 24, 26, 255))
    d.polygon([(0, 1200), (vx - 90, vy + 90), (vx + 90, vy + 90), (W, 1200)], fill=(30, 28, 26, 255))
    d.polygon([(0, 380), (vx - 90, vy - 90), (vx - 90, vy + 90), (0, 1200)], fill=(36, 38, 40, 255))
    d.polygon([(W, 380), (vx + 90, vy - 90), (vx + 90, vy + 90), (W, 1200)], fill=(32, 34, 36, 255))
    d.rectangle([vx - 90, vy - 90, vx + 90, vy + 90], fill=(6, 6, 8, 255))
    for k in range(1, 5):  # marcos de puertas
        f = k / 5
        x = lerp(0, vx - 90, f)
        y0, y1 = lerp(380, vy - 90, f), lerp(1200, vy + 90, f)
        d.line([(x, y0), (x, y1)], fill=(16, 16, 18, 255), width=int(10 * (1 - f) + 2))
        x2 = lerp(W, vx + 90, f)
        d.line([(x2, y0), (x2, y1)], fill=(16, 16, 18, 255), width=int(10 * (1 - f) + 2))
    return lay


def s_camera(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = lt_line(sc, t, 0)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        # ojo = primera persona
        d.ellipse([290, 640, 790, 940], outline=(255, 255, 255, 255), width=14)
        d.ellipse([440, 690, 640, 890], fill=(255, 255, 255, 255))
        d.ellipse([500, 750, 580, 830], fill=(10, 10, 10, 255))
        if k > 1.4:
            a = clamp((k - 1.4) / 0.25)
            d.line([(260, 600), (260 + 560 * a, 600 + 380 * a)], fill=rgba(RED, 255), width=30)
            d.line([(820, 600), (820 - 560 * a, 600 + 380 * a)], fill=rgba(RED, 255), width=30)
        img.alpha_composite(lay)
        title(img, "TEASER: 1ª PERSONA", 420, 76)
    else:
        img.alpha_composite(cached("corr", corridor))
        flash = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        fd = ImageDraw.Draw(flash)
        sway = 40 * math.sin(t * 1.5)
        fd.polygon([(700, 900), (420 + sway, 620), (660 + sway, 620)], fill=(255, 245, 210, 90))
        fd.ellipse([420 + sway, 560, 660 + sway, 760], fill=(255, 245, 210, 60))
        img.alpha_composite(flash.filter(ImageFilter.GaussianBlur(24)))
        # Claire de espaldas, sobre el hombro
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        col = (4, 4, 6, 255)
        d.ellipse([700, 760, 860, 930], fill=col)
        d.polygon([(760, 780), (720, 900), (790, 960)], fill=col)  # coleta
        d.polygon([(560, 1000), (980, 1000), (1080, 1200), (500, 1200)], fill=col)
        d.ellipse([600, 900, 960, 1080], fill=col)
        d.line([(640, 980), (700, 900)], fill=col, width=40)
        img.alpha_composite(lay)
        title(img, "3ª PERSONA", 400, 120, col=TOXIC, glow=(0, 90, 0))
        if li == 2:
            title(img, "COMO RE2 Y RE4 REMAKE", 510, 56, col=YELLOW, appear=ease_out(lt_line(sc, t, 2) / 0.4))


def s_story(img, sc, lt, t):
    li = line_idx(sc, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse([290, 560, 790, 1060], fill=(40, 50, 70, 200))
    img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(70)))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    woman(d, 480, 1000, 1.1, (6, 6, 8, 255))
    img.alpha_composite(lay)
    if li == 0:
        k = lt_line(sc, t, 0)
        title(img, "CLAIRE REDFIELD", 400, 96)
        stamp(img, "CAPTURADA", 540, 760, 100, k - 2.4, angle=-10)
    else:
        k = lt_line(sc, t, 1)
        drop = ease_out(k / 0.35)
        bars = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(bars)
        yoff = -800 * (1 - drop)
        bd.rectangle([60, 480 + yoff, 1020, 510 + yoff], fill=(90, 96, 104, 255))
        bd.rectangle([60, 1170 + yoff, 1020, 1200 + yoff], fill=(90, 96, 104, 255))
        for x in range(90, 1020, 90):
            bd.rectangle([x, 480 + yoff, x + 22, 1200 + yoff], fill=(110, 116, 124, 255))
        img.alpha_composite(bars)
        hands = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        zombie_hands(ImageDraw.Draw(hands), t, 1200)
        img.alpha_composite(hands)
        title(img, "ISLA ROCKFORT", 400, 100, col=(255, 255, 255))


def steve(d, cx, cy, s, col):
    d.ellipse([cx - 36 * s, cy - 290 * s, cx + 36 * s, cy - 210 * s], fill=col)
    d.polygon([(cx - 36 * s, cy - 280 * s), (cx + 36 * s, cy - 280 * s), (cx + 20 * s, cy - 310 * s), (cx - 30 * s, cy - 305 * s)], fill=col)
    d.polygon([(cx - 70 * s, cy - 200 * s), (cx + 70 * s, cy - 200 * s), (cx + 55 * s, cy - 10 * s), (cx - 55 * s, cy - 10 * s)], fill=col)
    d.rectangle([cx - 50 * s, cy - 20 * s, cx - 12 * s, cy + 200 * s], fill=col)
    d.rectangle([cx + 12 * s, cy - 20 * s, cx + 50 * s, cy + 200 * s], fill=col)
    d.line([(cx - 60 * s, cy - 185 * s), (cx - 200 * s, cy - 175 * s)], fill=col, width=int(26 * s))
    d.rectangle([cx - 260 * s, cy - 195 * s, cx - 190 * s, cy - 170 * s], fill=col)
    d.rectangle([cx - 210 * s, cy - 175 * s, cx - 190 * s, cy - 140 * s], fill=col)


def alfred(d, cx, cy, s, col):
    d.ellipse([cx - 32 * s, cy - 320 * s, cx + 32 * s, cy - 245 * s], fill=col)
    d.polygon([(cx - 60 * s, cy - 240 * s), (cx + 60 * s, cy - 240 * s), (cx + 120 * s, cy + 200 * s), (cx - 120 * s, cy + 200 * s)], fill=col)  # casaca larga
    d.polygon([(cx - 70 * s, cy - 245 * s), (cx + 70 * s, cy - 245 * s), (cx, cy - 200 * s)], fill=col)  # cuello
    d.line([(cx + 50 * s, cy - 200 * s), (cx + 90 * s, cy - 60 * s)], fill=col, width=int(22 * s))
    d.line([(cx + 140 * s, cy - 300 * s), (cx + 60 * s, cy + 40 * s)], fill=col, width=int(14 * s))  # rifle


def s_cast(img, sc, lt, t):
    li = line_idx(sc, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    if li == 0:
        k = lt_line(sc, t, 0)
        d.ellipse([400, 600, 1000, 1200], fill=(30, 50, 100, 220))
        img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(80)))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        steve(ImageDraw.Draw(lay), 700, 990, 1.2, (4, 4, 6, 255))
        img.alpha_composite(lay)
        title(img, "STEVE BURNSIDE", 400, 96, col=(255, 255, 255), glow=BLUE)
        if k > 1.6:
            # mira roja sobre la cámara
            dd = ImageDraw.Draw(img)
            r = 40 + 10 * math.sin(t * 8)
            dd.ellipse([300 - r, 760 - r, 300 + r, 760 + r], outline=rgba(RED, 255), width=5)
            dd.line([(300 - r - 20, 760), (300 + r + 20, 760)], fill=rgba(RED, 255), width=4)
            dd.line([(300, 760 - r - 20), (300, 760 + r + 20)], fill=rgba(RED, 255), width=4)
    else:
        d.ellipse([200, 560, 880, 1240], fill=(140, 0, 20, 220))
        img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(90)))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        alfred(ImageDraw.Draw(lay), 540, 990, 1.25, (4, 2, 4, 255))
        img.alpha_composite(lay)
        title(img, "ALFRED ASHFORD", 400, 96, col=(255, 255, 255), glow=RED)


def s_rumor(img, sc, lt, t):
    li = line_idx(sc, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([60, 460, 1020, 1180], fill=(14, 28, 44, 255))
    sea(d, t, 440)
    d.polygon([(250, 640), (420, 560), (640, 600), (820, 700), (860, 880), (760, 1040), (520, 1080), (300, 980), (220, 820)],
              fill=(60, 70, 50, 255), outline=(120, 130, 100, 255))
    d.rectangle([460, 760, 600, 860], fill=(30, 30, 34, 255))
    k = lt_line(sc, t, 0)
    r = 80 + 260 * ease_out(clamp(k / 2.5))
    d.ellipse([530 - r, 820 - r, 530 + r, 820 + r], outline=rgba(YELLOW, 220), width=6)
    img.alpha_composite(lay)
    title(img, "¿ISLA SEMIABIERTA?", 400, 90, col=YELLOW, glow=(140, 100, 0))
    if li == 1:
        stamp(img, "SIN CONFIRMAR", 540, 820, 96, lt_line(sc, t, 1), angle=-8, col=(255, 200, 0))


def sunglasses(d, cx, cy, s, col):
    for side in (-1, 1):
        x = cx + side * 120 * s
        d.polygon([(x - 100 * s, cy - 40 * s), (x + 100 * s, cy - 40 * s), (x + 80 * s, cy + 50 * s), (x - 80 * s, cy + 50 * s)], fill=col)
    d.line([(cx - 20 * s, cy - 30 * s), (cx + 20 * s, cy - 30 * s)], fill=col, width=int(14 * s))
    d.line([(cx - 220 * s, cy - 35 * s), (cx - 300 * s, cy - 20 * s)], fill=col, width=int(12 * s))
    d.line([(cx + 220 * s, cy - 35 * s), (cx + 300 * s, cy - 20 * s)], fill=col, width=int(12 * s))


def s_cta(img, sc, lt, t):
    li = line_idx(sc, t)
    sp = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(sp).ellipse([140, 440, 940, 840], fill=(150, 150, 160, 200))
    img.alpha_composite(sp.filter(ImageFilter.GaussianBlur(70)))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    sunglasses(d, 540, 640, 1.1, (8, 8, 10, 255))
    # reflejo rojo en los cristales
    gl = 0.5 + 0.5 * math.sin(t * 3)
    for side in (-1, 1):
        x = 540 + side * 132
        d.line([(x - 50, 615), (x + 20, 600)], fill=(255, 60, 60, int(120 + 120 * gl)), width=8)
    img.alpha_composite(lay)
    title(img, "¿VOLVERÁ WESKER?", 420, 100)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (txt, col) in enumerate((("SÍ", TOXIC), ("NO", RED))):
        a = ease_back((lt - 0.8 - i * 0.3) / 0.35)
        if a > 0:
            x = 300 + i * 480
            d.rounded_rectangle([x - 190 * a, 820, x + 190 * a, 940], radius=60, fill=(14, 14, 16, 240), outline=rgba(col, 255), width=5)
            d.text((x, 880), txt, font=font(int(70 * min(1, a)), "Black"), fill=rgba(col, 255), anchor="mm")
    img.alpha_composite(lay)
    if li == 1:
        follow_button(img, lt_line(sc, t, 1), 1080)


DRAW = dict(hook=s_hook, remake=s_remake, date=s_date, camera=s_camera, story=s_story, cast=s_cast, rumor=s_rumor, cta=s_cta)


def extra_sfx(sfx, scenes):
    place(sfx, sfx_boom(), 0.0, 0.8)
    h = scenes[0]
    place(sfx, sfx_boom(), h["line_spans"][1][0] + 1.5, 0.7)
    cam = scenes[3]
    place(sfx, sfx_glitch(0.3), cam["line_spans"][0][0] + 1.4, 0.8)
    place(sfx, sfx_whoosh(0.5), cam["line_spans"][1][0], 0.6)
    st = scenes[4]
    place(sfx, sfx_boom(), st["line_spans"][0][0] + 2.4, 0.7)
    place(sfx, sfx_sting(), st["line_spans"][1][0], 0.8)
    cast = scenes[5]
    place(sfx, sfx_blip(700, 0.15), cast["line_spans"][0][0] + 1.6, 0.6)
    place(sfx, sfx_sting(), cast["line_spans"][1][0], 0.6)
    rm = scenes[6]
    place(sfx, sfx_boom(), rm["line_spans"][1][0], 0.6)


if __name__ == "__main__":
    random.seed(6)
    run(SCENES, DRAW, OUT, CACHE, speed=1.12, accent=RED, sfx_fn=extra_sfx, root=36)
