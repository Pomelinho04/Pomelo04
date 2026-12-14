"""VÍDEO 2 — La historia de Resident Evil 4, resumida."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(__file__))
from horror import *  # noqa

OUT = os.path.join(os.path.dirname(__file__), "..", "videos")
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v2")

SCENES = [
    dict(kind="hook", chip="RESIDENT EVIL 4", glow=(170, 70, 20), lines=[
        ("Seis años después de Raccoon City, Leon tiene una misión: rescatar a la hija del presidente.",
         "Seis años después de Racún Síti, León tiene una misión: rescatar a la hija del presidente."),
        ("Esta es la historia de Resident Evil 4.", "Esta es la historia de Résident Ívil cuatro."),
    ]),
    dict(kind="spain", chip="ESPAÑA · 2004", glow=(160, 80, 30), lines=[
        ("Ashley Graham ha sido secuestrada, y la pista lleva a una aldea perdida de España.",
         "Áshli Gréjam ha sido secuestrada, y la pista lleva a una aldea perdida de España."),
        ("Pero los aldeanos no son zombis: llevan dentro un parásito, la plaga…",
         "Pero los aldeanos no son zombis: llevan dentro un parásito, la plaga..."),
        ("…y obedecen a quien la controla.", "y obedecen a quien la controla."),
    ]),
    dict(kind="cult", chip="LOS ILUMINADOS", glow=(130, 30, 60), lines=[
        ("Detrás hay una secta, Los Iluminados, y su líder, Osmund Saddler.",
         "Detrás hay una secta, Los Iluminados, y su líder, Ósmund Sádler."),
        ("Su plan: infectar a Ashley y devolverla a Estados Unidos para llegar al presidente.",
         "Su plan: infectar a Áshli, y devolverla a Estados Unidos para llegar al presidente."),
    ]),
    dict(kind="journey", chip="EL VIAJE", glow=(80, 90, 130), lines=[
        ("Leon cruza la aldea del jefe Méndez, el castillo de Ramón Salazar y una isla militar.",
         "León cruza la aldea del jefe Méndez, el castillo de Ramón Salazar, y una isla militar."),
        ("Le ayudan Luis Sera, un antiguo investigador, y un misterioso mercader.",
         "Le ayudan Luis Sera, un antiguo investigador, y un misterioso mercader."),
        ("Pero Leon y Ashley ya llevan la plaga dentro.", "Pero León y Áshli ya llevan la plaga dentro."),
    ]),
    dict(kind="old", chip="VIEJOS CONOCIDOS", glow=(140, 40, 40), lines=[
        ("Vuelve Ada Wong: estaba viva. Ahora trabaja para Albert Wesker y busca una muestra de la plaga.",
         "Vuelve Ada Uong: estaba viva. Ahora trabaja para Álbert Uésker, y busca una muestra de la plaga."),
        ("Y aparece Jack Krauser, un antiguo compañero de Leon que ahora es su enemigo.",
         "Y aparece Yak Kráuser, un antiguo compañero de León que ahora es su enemigo."),
        ("Pelean a cuchillo… y Leon acaba con él.", "Pelean a cuchillo... y León acaba con él."),
    ]),
    dict(kind="ending", chip="EL FINAL", glow=(150, 60, 30), lines=[
        ("Saddler mata a Luis.", "Sádler mata a Luis."),
        ("Leon y Ashley se arrancan la plaga con una máquina del laboratorio de la isla.",
         "León y Áshli se arrancan la plaga con una máquina del laboratorio de la isla."),
        ("Con la ayuda de Ada, Leon acaba con Saddler.", "Con la ayuda de Ada, León acaba con Sádler."),
        ("Ada huye en helicóptero con la muestra, y Leon y Ashley escapan en moto de agua mientras la isla explota.",
         "Ada huye en helicóptero con la muestra, y León y Áshli escapan en moto de agua, mientras la isla explota."),
    ]),
    dict(kind="cta", chip="¿Y LA MUESTRA?", glow=(150, 20, 30), tail=1.4, lines=[
        ("En el remake, Ada traiciona a Wesker y se queda la muestra.",
         "En el rimeik, Ada traiciona a Uésker, y se queda la muestra."),
        ("¿Cuál te gusta más, el 2 o el 4? Sígueme para la historia de Resident Evil 3.",
         "¿Cuál te gusta más, el dos o el cuatro? Sígueme para la historia de Résident Ívil tres."),
    ]),
]

BG = bg_gradient((8, 6, 6), (24, 18, 16), (5, 4, 4))
EYES = (255, 60, 40)


def sil(kind):
    return lambda d, cx, by, s, col: person(d, cx, by, s, col, kind)


# ------------------------------------------------------------------ escenas
def s_hook(img, sc, lt, t):
    img.alpha_composite(cached("moon", lambda: moon(300, 560, 130, (240, 220, 190))))
    img.alpha_composite(village(t))
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        person(ImageDraw.Draw(lay), 540, 1330, 1.05, (8, 8, 10, 255), "man")
        img.alpha_composite(lay)
        stamp(img, "MISIÓN: RESCATE", 540, 470, RED, appear=k / 0.35, size=68, rot=-5)
    else:
        k = ltime(sc, t, 1)
        title(img, "RESIDENT EVIL 4", 420, 120, WHITE, RED, appear=ease_out(k / 0.35))
        typewriter(img, "LA HISTORIA COMPLETA", k - 0.4, 560, 52, (230, 220, 200))


def s_spain(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        dossier(img, "ASHLEY GRAHAM", "Hija del presidente de EE. UU. Secuestrada.", ltime(sc, t, 0), 760, AMBER, sil("woman"),
                extra=("DESAPARECIDA", RED))
    else:
        img.alpha_composite(village(t))
        img.alpha_composite(crowd(t, n=6, base=1330, s=0.62, seed=11, col=(18, 14, 12, 255), eyes=EYES))
        if li == 1:
            k = ltime(sc, t, 1)
            img.alpha_composite(tentacle(t, 540, 760, 0.9 * ease_back(k / 0.6) + 0.01))
            title(img, "LA PLAGA", 440, 120, WHITE, RED, appear=ease_out((k - 0.8) / 0.3))
        else:
            k = ltime(sc, t, 2)
            title(img, "OBEDECEN", 520, 130, RED, BLOOD, appear=ease_out(k / 0.3), shake=random.Random(int(t * 30)).randint(-4, 4))


def s_cult(img, sc, lt, t):
    li = line_idx(sc, t)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, x in enumerate((150, 330, 750, 930)):
        person(d, x, 1300, 0.75, (10, 6, 10, 255), "robe")
        hy = 1300 - 520 * 0.75 + 520 * 0.75 * 0.075
        d.ellipse([x - 16, hy - 5, x - 4, hy + 5], fill=(*EYES, 255))
        d.ellipse([x + 4, hy - 5, x + 16, hy + 5], fill=(*EYES, 255))
    person(d, 540, 1320, 1.15, (6, 2, 8, 255), "robe")
    img.alpha_composite(lay)
    if li == 0:
        k = ltime(sc, t, 0)
        title(img, "LOS ILUMINADOS", 420, 100, WHITE, (150, 20, 60), appear=ease_out(k / 0.3))
        title(img, "LÍDER: OSMUND SADDLER", 540, 56, (230, 210, 200), BLOOD, appear=ease_out((k - 1.6) / 0.3))
    else:
        k = ltime(sc, t, 1)
        typewriter(img, "PLAN: INFECTAR A ASHLEY", k, 440, 50, (230, 220, 200))
        typewriter(img, "OBJETIVO: EL PRESIDENTE", k - 1.8, 520, 50, (255, 120, 100))
        stamp(img, "CLASIFICADO", 540, 680, RED, appear=(k - 3.2) / 0.3, size=72, rot=-7)


def s_journey(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        a, b = sc["line_spans"][0]
        k = ltime(sc, t, 0)
        part = min(2, int(3 * k / max(0.1, b - a)))
        names = ["ALDEA · JEFE MÉNDEZ", "CASTILLO · SALAZAR", "ISLA MILITAR"]
        if part == 0:
            img.alpha_composite(village(t))
        elif part == 1:
            img.alpha_composite(cached("moon_c", lambda: moon(780, 520, 120, (220, 220, 235))))
            img.alpha_composite(cached("castle", castle))
        else:
            img.alpha_composite(island(t))
        pk = k - part * (b - a) / 3
        for i in range(3):
            col = WHITE if i == part else (110, 100, 100)
            dlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            dd = ImageDraw.Draw(dlay)
            x = 200 + i * 340
            dd.ellipse([x - 22, 400, x + 22, 444], fill=rgba(RED if i <= part else (80, 70, 70), 255))
            if i < 2:
                dd.line([(x + 30, 422), (x + 310, 422)], fill=rgba(RED if i < part else (80, 70, 70), 255), width=6)
            img.alpha_composite(dlay)
        title(img, names[part], 540, 76, WHITE, RED, appear=ease_out(pk / 0.25))
    elif li == 1:
        k = ltime(sc, t, 1)
        dossier(img, "LUIS SERA", "Antiguo investigador. Aliado de Leon.", k, 700, GREEN, sil("man"))
        if k > 2.2:
            kk = k - 2.2
            lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            d = ImageDraw.Draw(lay)
            person(d, 540, 1300, 0.62, (10, 10, 14, 255), "robe")
            d.ellipse([522, 1300 - 322 + 18, 532, 1300 - 322 + 28], fill=(255, 210, 80, 255))
            d.ellipse([548, 1300 - 322 + 18, 558, 1300 - 322 + 28], fill=(255, 210, 80, 255))
            img.alpha_composite(fade(lay, clamp(kk / 0.4)))
            title(img, "EL MERCADER", 1020, 64, AMBER, BLOOD, appear=ease_out(kk / 0.3))
    else:
        k = ltime(sc, t, 2)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        person(d, 430, 1260, 1.15, (10, 10, 14, 255), "man")
        person(d, 650, 1260, 1.05, (10, 10, 14, 255), "woman")
        img.alpha_composite(lay)
        img.alpha_composite(tentacle(t, 430, 800, 0.35, n=4))
        img.alpha_composite(tentacle(t + 1, 650, 840, 0.32, n=4))
        stamp(img, "INFECTADOS", 540, 470, RED, appear=k / 0.3, size=76, rot=-6)


def s_old(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        dossier(img, "ADA WONG", "Viva. Trabaja para Albert Wesker. Busca una muestra de la plaga.", ltime(sc, t, 0), 760, RED,
                sil("dress"), extra=("VIVA", GREEN))
    elif li == 1:
        dossier(img, "JACK KRAUSER", "Ex compañero de Leon. Ahora, su enemigo.", ltime(sc, t, 1), 760, RED, sil("man"),
                extra=("TRAIDOR", RED))
    else:
        k = ltime(sc, t, 2)
        c = ease_out(k / 0.5)
        img.alpha_composite(knife(540 - 300 + 230 * c, 800, 35, 1.6))
        img.alpha_composite(knife(540 + 300 - 230 * c, 800, 145, 1.6, (255, 220, 200)))
        if 0.45 < k < 0.8:
            img.alpha_composite(Image.new("RGBA", (W, H), (255, 240, 220, int(160 * (0.8 - k) / 0.35))))
        title(img, "DUELO A CUCHILLO", 460, 90, WHITE, RED, appear=ease_out((k - 0.4) / 0.3))


def s_ending(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        dossier(img, "LUIS SERA", "Antiguo investigador. Aliado de Leon.", 2.0, 760, GREEN, sil("man"))
        stamp(img, "FALLECIDO", 540, 880, RED, appear=(k - 0.2) / 0.3, size=90, rot=-10)
    elif li == 1:
        k = ltime(sc, t, 1)
        img.alpha_composite(tentacle(t, 540, 900, 0.8 * (1 - clamp((k - 1.5) / 1.5)) + 0.01))
        on = 0.5 + 0.5 * math.sin(t * 20)
        beam = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(beam)
        bd.polygon([(500, 380), (580, 380), (620, 900), (460, 900)], fill=(120, 220, 255, int(120 * on * clamp(k / 0.5))))
        img.alpha_composite(neon_glow_layer(beam, 20, 1))
        stamp(img, "PLAGA ELIMINADA", 540, 1180, GREEN, appear=(k - 3.0) / 0.3, size=56, rot=-4)
    elif li == 2:
        k = ltime(sc, t, 2)
        img.alpha_composite(giant_eye(t, 540, 760, 240, open_=1 - clamp((k - 1.4) / 0.5), col=(240, 200, 60)))
        if k > 1.2:
            img.alpha_composite(explosion(clamp((k - 1.2) / 1.0), 540, 760, 700))
        title(img, "ADIÓS, SADDLER", 1100, 96, WHITE, RED, appear=ease_out((k - 1.4) / 0.3))
    else:
        k = ltime(sc, t, 3)
        img.alpha_composite(island(t, base=1000))
        img.alpha_composite(helicopter(t, 300 + k * 60, 520 - k * 30, 0.9))
        if k > 2.0:
            img.alpha_composite(explosion(clamp((k - 2.0) / 1.6), 540, 820, 1000))
        img.alpha_composite(backlight((255, 120, 40), 540, 1000, 700, 360, 0.55 * clamp((k - 1.8) / 0.8)))
        img.alpha_composite(jetski(t, 260 + k * 80, 1200, 1.3))
        title(img, "HUIDA", 440, 110, WHITE, RED, appear=ease_out(k / 0.3))


def s_cta(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        person(d, 540, 1300, 1.25, (150, 10, 20, 255), "dress")
        img.alpha_composite(neon_glow_layer(lay, 20, 1))
        # la muestra: cápsula ámbar
        cap = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        cd = ImageDraw.Draw(cap)
        cd.rounded_rectangle([640, 760, 700, 860], radius=26, fill=(255, 170, 40, 255))
        img.alpha_composite(neon_glow_layer(cap, 16, 2))
        title(img, "SOLO EN EL REMAKE", 420, 70, (230, 220, 200), BLOOD, appear=ease_out(k / 0.3))
        stamp(img, "TRAICIÓN", 540, 560, RED, appear=(k - 1.0) / 0.3, size=80, rot=-6)
    else:
        k = ltime(sc, t, 1)
        title(img, "¿EL 2 O EL 4?", 430, 110, WHITE, RED, appear=ease_out(k / 0.3))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        for i, (lbl, col) in enumerate((("RE2", COLD), ("RE4", AMBER))):
            a = ease_out((k - 0.2 - i * 0.2) / 0.35)
            x = 300 + i * 480
            d.rectangle([x - 190, 620 - 120 * a, x + 190, 620 + 120 * a], fill=(16, 14, 14, int(235 * a)), outline=rgba(col, int(255 * a)), width=6)
            if a > 0.5:
                d.text((x, 620), lbl, font=font(110, "Black"), fill=rgba(col, 255), anchor="mm")
        img.alpha_composite(lay)
        title(img, "PRÓXIMO: RESIDENT EVIL 3", 860, 56, (230, 220, 200), BLOOD, appear=ease_out((k - 0.6) / 0.3))
        if k > 2.0:
            follow_button(img, k, y=1100)


DRAW = dict(hook=s_hook, spain=s_spain, cult=s_cult, journey=s_journey, old=s_old, ending=s_ending, cta=s_cta)


def main():
    random.seed(2)
    np.random.seed(2)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.14, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = horror_bed(total, seed=3, root=43.65)
    sfx = np.zeros_like(music)
    place(sfx, sfx_sting(), 0.0, 0.8)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.5, up=False), max(0, sc["t0"] - 0.3), 0.55)
        place(sfx, sfx_glitch(0.22), sc["t0"], 0.5)
    sp = lambda si, li: SCENES[si]["line_spans"][li][0]
    place(sfx, sfx_type(14), sp(0, 1) + 0.4, 0.6)
    place(sfx, sfx_type(12), sp(1, 0) + 0.2, 0.5)
    place(sfx, sfx_sting(), sp(1, 1) + 0.8, 0.7)
    place(sfx, sfx_type(22), sp(2, 1), 0.5)
    place(sfx, sfx_type(22), sp(2, 1) + 1.8, 0.5)
    place(sfx, sfx_boom(0.8), sp(2, 1) + 3.2, 0.6)
    place(sfx, sfx_sting(), sp(3, 2), 0.6)
    place(sfx, sfx_type(8), sp(4, 0) + 0.2, 0.5)
    place(sfx, sfx_type(12), sp(4, 1) + 0.2, 0.5)
    place(sfx, sfx_gunshot(), sp(4, 2) + 0.45, 0.6)
    place(sfx, sfx_boom(0.8), sp(5, 0) + 0.2, 0.7)
    place(sfx, sfx_riser(1.2), sp(5, 2), 0.5)
    place(sfx, sfx_boom(1.6), sp(5, 2) + 1.2, 0.9)
    place(sfx, sfx_boom(2.0), sp(5, 3) + 2.0, 1.0)
    place(sfx, sfx_boom(0.8), sp(6, 0) + 1.0, 0.5)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music, sfx, wav, duck=0.45)
    frame = compose(SCENES, groups, total, DRAW, BG, fog_col=(120, 110, 100))
    preview_or_render(SCENES, frame, total, wav, os.path.join(OUT, "video2_historia_resident_evil_4.mp4"),
                      SCENES[0]["line_spans"][1][0] + 1.6, CACHE)


if __name__ == "__main__":
    main()
