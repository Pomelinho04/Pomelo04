"""VÍDEO RE-1 — Echoes of Spencer, el DLC de Resident Evil Requiem: todo lo que se sabe."""
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from re_common import *  # noqa

BASE = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(BASE, "videos", "re1_echoes_of_spencer_dlc.mp4")
CACHE = os.path.join(BASE, ".cache", "re1")

SCENES = [
    dict(kind="hook", chip="RESIDENT EVIL REQUIEM · DLC", lines=[
        ("Spencer murió en Resident Evil 5.", "Spénser murió en Résident Ívil cinco."),
        ("Entonces, ¿por qué Chris manda un escuadrón a Raccoon City a buscarlo?",
         "Entonces, ¿por qué Kris manda un escuadrón a Racún Siti a buscarlo?"),
    ]),
    dict(kind="announce", chip="ANUNCIADO", lines=[
        ("Es Echoes of Spencer, el DLC de historia de Resident Evil Requiem.",
         "Es Écous of Spénser, el de ele ce de historia de Résident Ívil Réquiem."),
        ("Se anunció en The Game Awards y sale el 19 de marzo de 2027.",
         "Se anunció en De Guéim Auords, y sale el diecinueve de marzo de dos mil veintisiete."),
    ]),
    dict(kind="canine", chip="EL PROTAGONISTA", lines=[
        ("El protagonista es Canine, un joven del escuadrón Hound Wolf: el equipo de Chris en Village.",
         "El protagonista es Cáinain, un joven del escuadrón Jáund Uolf: el equipo de Kris en Víllech."),
        ("Según Capcom, es muy cauteloso y tiene poca experiencia en combate… pero siempre lleva la última información.",
         "Según Cápcom, es muy cauteloso, y tiene poca experiencia en combate... pero siempre lleva la última información."),
    ]),
    dict(kind="mission", chip="LA MISIÓN", lines=[
        ("En el tráiler, Chris da la orden: ir a Raccoon City y extraer a Oswell Spencer.",
         "En el tráiler, Kris da la orden: ir a Racún Siti, y extraer a Ósuel Spénser."),
        ("Pero la misión se tuerce, y Canine acaba solo, sin su escuadrón, en la ciudad de los muertos.",
         "Pero la misión se tuerce, y Cáinain acaba solo, sin su escuadrón, en la ciudad de los muertos."),
    ]),
    dict(kind="edition", chip="19 · 03 · 2027", lines=[
        ("Ese mismo día sale la Anniversary Edition: el juego, el Deluxe Kit y el DLC.",
         "Ese mismo día sale la Aniversari Edíshon: el juego, el Délux Kit, y el de ele ce."),
        ("Y trae los tres primeros episodios de Resident Evil Fragments, la nueva serie animada.",
         "Y trae los tres primeros episodios de Résident Ívil Frágments, la nueva serie animada."),
    ]),
    dict(kind="cta", chip="TU TEORÍA", tail=1.4, lines=[
        ("¿Spencer sigue vivo o es una trampa? Te leo en comentarios.",
         "¿Spénser sigue vivo, o es una trampa? Te leo en comentarios."),
        ("Sígueme para más Resident Evil.", "Sígueme para más Résident Ívil."),
    ]),
]


def old_man(d, cx, cy, s, col):
    d.ellipse([cx - 40 * s, cy - 300 * s, cx + 40 * s, cy - 215 * s], fill=col)
    d.polygon([(cx - 80 * s, cy - 200 * s), (cx + 70 * s, cy - 200 * s), (cx + 90 * s, cy + 200 * s), (cx - 90 * s, cy + 200 * s)], fill=col)
    d.line([(cx + 70 * s, cy - 150 * s), (cx + 120 * s, cy - 20 * s)], fill=col, width=int(24 * s))
    d.line([(cx + 120 * s, cy - 30 * s), (cx + 130 * s, cy + 200 * s)], fill=col, width=int(10 * s))  # bastón
    d.ellipse([cx + 108 * s, cy - 45 * s, cx + 140 * s, cy - 20 * s], fill=col)


def dossier(name, sub):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([150, 450, 930, 1130], fill=(214, 206, 186, 255))
    d.rectangle([150, 450, 930, 520], fill=(40, 40, 44, 255))
    d.text((540, 485), "ARCHIVO CONFIDENCIAL", font=mono(38), fill=(230, 230, 230, 255), anchor="mm")
    d.rectangle([200, 570, 470, 900], fill=(60, 64, 70, 255))
    old_man(d, 335, 860, 0.8, (20, 22, 26, 255))
    d.text((510, 600), name, font=font(58, "Black"), fill=(20, 20, 20, 255), anchor="lm")
    d.text((510, 660), sub, font=mono(30), fill=(60, 60, 60, 255), anchor="lm")
    rnd = random.Random(1)
    for i in range(6):
        y = 730 + i * 42
        d.rectangle([510, y, 510 + rnd.randrange(240, 380), y + 16], fill=(90, 86, 80, 255))
    for i in range(4):
        y = 950 + i * 40
        d.rectangle([200, y, 200 + rnd.randrange(400, 680), y + 16], fill=(90, 86, 80, 255))
    return lay


def s_hook(img, sc, lt, t):
    bh = cached("bio", lambda: biohazard(760, (60, 10, 14)))
    img.alpha_composite(bh, (160, 420))
    img.alpha_composite(cached("dos", lambda: dossier("O. E. SPENCER", "FUNDADOR · UMBRELLA")))
    stamp(img, "FALLECIDO", 560, 1010, 100, lt - 0.7)
    title(img, "MUERTO EN RE5", 380, 90, col=(255, 255, 255))
    if line_idx(sc, t) == 1:
        k = lt_line(sc, t, 1)
        if k > 1.6:
            sh = random.Random(int(t * 30)).randint(-8, 8)
            stamp(img, "¿VIVO?", 700, 720, 150, k - 1.6, angle=8, col=TOXIC)
            title(img, "¿Y AHORA VAN A BUSCARLO?", 1170, 56, col=YELLOW, shake=sh)


def s_announce(img, sc, lt, t):
    bh = cached("bio2", lambda: biohazard(820, (80, 12, 18)))
    rot = bh.rotate(t * 8, resample=Image.BICUBIC)
    img.alpha_composite(rot, (130, 420))
    li = line_idx(sc, t)
    title(img, "ECHOES OF SPENCER", 400, 110, appear=ease_out(lt / 0.4))
    title(img, "DLC DE HISTORIA · RE REQUIEM", 510, 50, col=YELLOW, appear=ease_out((lt - 0.3) / 0.4))
    if li == 1:
        k = lt_line(sc, t, 1)
        a = ease_back((k - 1.2) / 0.45)
        if a > 0:
            lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            d = ImageDraw.Draw(lay)
            w, h = 440 * a, 470 * a
            cx, cy = 540, 880
            d.rounded_rectangle([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2], radius=int(30 * a), fill=(235, 235, 235, 255))
            d.rounded_rectangle([cx - w / 2, cy - h / 2, cx + w / 2, cy - h / 2 + 120 * a], radius=int(30 * a), fill=rgba(RED, 255))
            if a > 0.6:
                d.text((cx, cy - h / 2 + 60 * a), "MARZO", font=font(int(60 * a), "Black"), fill=(255, 255, 255, 255), anchor="mm")
                d.text((cx, cy + 40 * a), "19", font=font(int(220 * a), "Black"), fill=(20, 20, 20, 255), anchor="mm")
                d.text((cx, cy + 180 * a), "2027", font=font(int(54 * a), "Black"), fill=(90, 90, 90, 255), anchor="mm")
            img.alpha_composite(lay)


def bars(img, items, k):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (lab, val, col) in enumerate(items):
        y = 640 + i * 150
        a = ease_out((k - i * 0.5) / 0.6)
        d.text((560, y - 40), lab, font=font(42, "Black"), fill=(255, 255, 255, 255), anchor="lm")
        d.rounded_rectangle([560, y, 980, y + 40], radius=20, fill=(40, 40, 44, 255))
        if a > 0:
            d.rounded_rectangle([560, y, 560 + max(40, 420 * val * a), y + 40], radius=20, fill=rgba(col, 255))
    img.alpha_composite(lay)


def s_canine(img, sc, lt, t):
    li = line_idx(sc, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    # luz de visión nocturna detrás del soldado
    d.ellipse([20, 520, 520, 1120], fill=(20, 60, 30, 255))
    img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(60)))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    soldier(d, 270, 940, 1.15, (8, 10, 10, 255))
    gl = 0.6 + 0.4 * math.sin(t * 6)
    d.ellipse([255, 552, 300, 580], fill=(120, 255, 90, int(255 * gl)))
    img.alpha_composite(lay)
    title(img, "CANINE", 380, 130, col=(255, 255, 255), glow=TOXIC)
    title(img, "ESCUADRÓN HOUND WOLF", 500, 50, col=TOXIC, glow=(0, 80, 0))
    if li == 1:
        bars(img, [("CAUTELA", 0.95, TOXIC), ("COMBATE", 0.3, RED), ("INFORMACIÓN", 1.0, YELLOW)], lt_line(sc, t, 1))
    else:
        title(img, "YA ESTABA EN VILLAGE", 1170, 54, col=YELLOW, appear=ease_out((lt - 2.5) / 0.4))


def s_mission(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = lt_line(sc, t, 0)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        d.rounded_rectangle([110, 470, 970, 820], radius=24, fill=(8, 18, 10, 240), outline=rgba(TOXIC, 255), width=4)
        d.text((150, 520), "● TRANSMISIÓN · CHRIS REDFIELD", font=mono(34), fill=rgba(TOXIC, 255), anchor="lm")
        pts = [(150 + i * 13, 620 + math.sin(i * 0.5 + t * 14) * 50 * random.Random(int(t * 15) + i).random()) for i in range(60)]
        d.line(pts, fill=rgba(TOXIC, 255), width=4)
        msg = "OBJETIVO: EXTRAER A SPENCER"
        n = int(clamp((k - 0.8) / 2.0) * len(msg))
        d.text((150, 740), msg[:n] + ("█" if int(t * 3) % 2 else ""), font=mono(40), fill=(255, 255, 255, 255), anchor="lm")
        img.alpha_composite(neon_glow_layer(lay, 8, 1))
        # pin de Raccoon City
        a = ease_back((k - 2.6) / 0.4)
        if a > 0:
            dd = ImageDraw.Draw(img)
            dd.ellipse([540 - 30 * a, 960 - 30 * a, 540 + 30 * a, 960 + 30 * a], fill=rgba(RED, 255))
            dd.polygon([(540 - 22 * a, 975), (540 + 22 * a, 975), (540, 1030)], fill=rgba(RED, 255))
            title(img, "RACCOON CITY", 1110, 70, appear=a)
    else:
        k = lt_line(sc, t, 1)
        sky = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(sky).ellipse([140, 500, 940, 1300], fill=(140, 20, 20, 200))
        img.alpha_composite(sky.filter(ImageFilter.GaussianBlur(120)))
        img.alpha_composite(cached("city", lambda: ruined_city(4)))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        soldier(ImageDraw.Draw(lay), 540, 1160, 0.45, (0, 0, 0, 255))
        img.alpha_composite(lay)
        title(img, "SOLO", 420, 170, col=(255, 255, 255), appear=ease_out((k - 2.4) / 0.4),
              shake=random.Random(int(t * 25)).randint(-4, 4))
        title(img, "EN LA CIUDAD DE LOS MUERTOS", 560, 50, col=YELLOW, appear=ease_out((k - 3.0) / 0.4))


def card(img, x, y, w, h, label, col, a):
    if a <= 0:
        return
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    xx = x + 600 * (1 - ease_out(a))
    d.rounded_rectangle([xx, y, xx + w, y + h], radius=20, fill=(18, 18, 20, 245), outline=rgba(col, 255), width=5)
    d.text((xx + w / 2, y + h / 2), label, font=font(52, "Black"), fill=(255, 255, 255, 255), anchor="mm")
    img.alpha_composite(lay)


def s_edition(img, sc, lt, t):
    li = line_idx(sc, t)
    title(img, "ANNIVERSARY EDITION", 380, 90, col=YELLOW)
    if li == 0:
        k = lt_line(sc, t, 0)
        for i, (lab, col) in enumerate((("JUEGO BASE", STEEL), ("DELUXE KIT", YELLOW), ("ECHOES OF SPENCER", RED))):
            card(img, 150, 520 + i * 190, 780, 150, lab, col, (k - 1.6 - i * 0.6) / 0.4)
    else:
        k = lt_line(sc, t, 1)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        off = (t * 120) % 140
        d.rectangle([0, 600, W, 1000], fill=(20, 20, 22, 255))
        for x in range(-140, W + 140, 140):
            d.rectangle([x + off + 10, 620, x + off + 50, 650], fill=(60, 60, 64, 255))
            d.rectangle([x + off + 10, 950, x + off + 50, 980], fill=(60, 60, 64, 255))
        for i in range(3):
            x = 120 + i * 300
            a = ease_back((k - 0.8 - i * 0.4) / 0.4)
            if a > 0:
                d.rectangle([x, 680, x + 240, 920], fill=(90, 20, 26, 255))
                d.text((x + 120, 800), f"EP. {i + 1}", font=font(int(60 * min(1, a)), "Black"), fill=(255, 255, 255, 255), anchor="mm")
        img.alpha_composite(lay)
        title(img, "RESIDENT EVIL FRAGMENTS", 1110, 64, appear=ease_out((k - 1.5) / 0.4))


def s_cta(img, sc, lt, t):
    poll(img, lt, "¿SPENCER ESTÁ VIVO?", [("A", "SÍ, SIGUE VIVO", TOXIC), ("B", "ES UNA TRAMPA", RED), ("C", "NO: ESTÁ MUERTO", STEEL)])
    if line_idx(sc, t) == 1:
        follow_button(img, lt_line(sc, t, 1), 1060)


DRAW = dict(hook=s_hook, announce=s_announce, canine=s_canine, mission=s_mission, edition=s_edition, cta=s_cta)


def extra_sfx(sfx, scenes):
    place(sfx, sfx_boom(), 0.7, 0.8)  # sello FALLECIDO
    h = scenes[0]
    place(sfx, sfx_sting(), h["line_spans"][1][0] + 1.6, 0.9)
    an = scenes[1]
    place(sfx, sfx_boom(), an["line_spans"][1][0] + 1.2, 0.7)
    ms = scenes[3]
    k0 = ms["line_spans"][0][0]
    for i in range(14):
        place(sfx, sfx_blip(1500, 0.04), k0 + 0.8 + i * 0.14, 0.35)
    place(sfx, sfx_riser(1.2), ms["line_spans"][1][0] + 1.2, 0.5)
    place(sfx, sfx_boom(), ms["line_spans"][1][0] + 2.4, 0.9)


if __name__ == "__main__":
    random.seed(5)
    run(SCENES, DRAW, OUT, CACHE, speed=1.12, accent=RED, sfx_fn=extra_sfx, root=38)
