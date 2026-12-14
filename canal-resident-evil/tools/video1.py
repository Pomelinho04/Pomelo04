"""VÍDEO 1 — La historia de Resident Evil 2, resumida."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(__file__))
from horror import *  # noqa

OUT = os.path.join(os.path.dirname(__file__), "..", "videos")
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v1")

SCENES = [
    dict(kind="hook", chip="RESIDENT EVIL 2", glow=(170, 50, 20), lines=[
        ("Tu primer día como policía… y la ciudad entera está llena de zombis.",
         "Tu primer día como policía... y la ciudad entera está llena de zombis."),
        ("Esta es la historia de Resident Evil 2.", "Esta es la historia de Résident Ívil dos."),
    ]),
    dict(kind="arrive", chip="RACCOON CITY · 1998", glow=(60, 80, 120), lines=[
        ("Raccoon City, septiembre de 1998.", "Racún Síti, septiembre de mil novecientos noventa y ocho."),
        ("Leon Kennedy llega a su primer día como policía…", "León Kénedi llega a su primer día como policía..."),
        ("…y conoce a Claire Redfield, que busca a su hermano Chris.", "y conoce a Cler Rédfild, que busca a su hermano Cris."),
        ("Un accidente los separa, y los dos acaban en la comisaría.", "Un accidente los separa, y los dos acaban en la comisaría."),
    ]),
    dict(kind="origin", chip="EL ORIGEN", chip_col=PURPLE, glow=(90, 40, 140), lines=[
        ("¿Cómo empezó todo? William Birkin, científico de Umbrella, había creado el virus G.",
         "¿Cómo empezó todo? Uíliam Bírkin, científico de Ambrela, había creado el virus G."),
        ("Umbrella mandó a sus soldados a robarlo, y lo dejaron moribundo.",
         "Ambrela mandó a sus soldados a robarlo, y lo dejaron moribundo."),
        ("Birkin se inyectó el virus… y se convirtió en un monstruo que no para de mutar.",
         "Bírkin se inyectó el virus... y se convirtió en un monstruo que no para de mutar."),
        ("En el tiroteo se rompieron muestras del virus T, y las ratas lo extendieron por la ciudad.",
         "En el tiroteo se rompieron muestras del virus T, y las ratas lo extendieron por la ciudad."),
    ]),
    dict(kind="rpd", chip="LA COMISARÍA", glow=(140, 40, 30), lines=[
        ("La comisaría es un antiguo museo lleno de puzles, zombis y lickers.",
         "La comisaría es un antiguo museo, lleno de puzles, zombis y líkers."),
        ("Umbrella suelta a Mr. X, un tyrant imparable que te persigue para recuperar el virus.",
         "Ambrela suelta a Míster Equis, un táirant imparable que te persigue para recuperar el virus."),
        ("Y el jefe de policía, Brian Irons, trabajaba en secreto para Umbrella.",
         "Y el jefe de policía, Bráian Áirons, trabajaba en secreto para Ambrela."),
    ]),
    dict(kind="ada", chip="ADA Y SHERRY", glow=(90, 100, 130), lines=[
        ("Leon conoce a Ada Wong, una espía que dice ser del FBI y también busca el virus G.",
         "León conoce a Ada Uong, una espía que dice ser del efe be i, y también busca el virus G."),
        ("Claire protege a Sherry, la hija de Birkin…", "Cler protege a Shéri, la hija de Bírkin..."),
        ("…pero su propio padre le ha metido dentro un embrión.", "pero su propio padre le ha metido dentro un embrión."),
    ]),
    dict(kind="ending", chip="EL FINAL", glow=(150, 40, 30), lines=[
        ("Todo acaba en el NEST, el laboratorio secreto de Umbrella bajo la ciudad.",
         "Todo acaba en el Nest, el laboratorio secreto de Ambrela bajo la ciudad."),
        ("Claire consigue la vacuna, DEVIL, y salva a Sherry.", "Cler consigue la vacuna, Dévil, y salva a Shéri."),
        ("Ada desaparece… y Leon no sabe si sigue viva.", "Ada desaparece... y León no sabe si sigue viva."),
        ("Escapan en tren mientras el laboratorio se autodestruye.", "Escapan en tren, mientras el laboratorio se autodestruye."),
    ]),
    dict(kind="cta", chip="1 DE OCTUBRE DE 1998", glow=(150, 60, 20), tail=1.4, lines=[
        ("Días después, el gobierno borra Raccoon City del mapa con un misil.",
         "Días después, el gobierno borra Racún Síti del mapa con un misil."),
        ("¿Sigue viva Ada? Te lo cuento en la historia de Resident Evil 4. Sígueme.",
         "¿Sigue viva Ada? Te lo cuento en la historia de Résident Ívil cuatro. Sígueme."),
    ]),
]

BG = bg_gradient((6, 8, 12), (20, 22, 30), (4, 4, 6))


def sil(kind):
    return lambda d, cx, by, s, col: person(d, cx, by, s, col, kind)


# ------------------------------------------------------------------ escenas
def s_hook(img, sc, lt, t):
    img.alpha_composite(cached("moon", lambda: moon(760, 560, 150, (230, 210, 200))))
    img.alpha_composite(skyline(t, fire=0.8))
    img.alpha_composite(crowd(t, n=7, base=1290, s=0.6, eyes=(255, 60, 40)))
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        stamp(img, "PRIMER DÍA", 540, 440, RED, appear=k / 0.35, size=80, rot=-6)
    else:
        k = ltime(sc, t, 1)
        title(img, "RESIDENT EVIL 2", 420, 120, WHITE, RED, appear=ease_out(k / 0.35))
        typewriter(img, "LA HISTORIA COMPLETA", k - 0.4, 560, 52, (230, 220, 200))


def s_arrive(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        img.alpha_composite(skyline(t, fire=0.3))
        typewriter(img, "RACCOON CITY · SEPT. 1998", k, 520, 60, (230, 220, 200))
    elif li == 1:
        dossier(img, "LEON S. KENNEDY", "Policía novato. Su primer día de trabajo.", ltime(sc, t, 1), 760, COLD, sil("man"))
    elif li == 2:
        dossier(img, "CLAIRE REDFIELD", "Estudiante. Busca a su hermano Chris.", ltime(sc, t, 2), 760, RED, sil("woman"))
    else:
        k = ltime(sc, t, 3)
        img.alpha_composite(cached("rpd", police_station))
        if k < 0.6:
            img.alpha_composite(explosion(k / 0.6, 540, 1150, 700))
        title(img, "COMISARÍA (R.P.D.)", 420, 76, WHITE, RED, appear=ease_out((k - 0.4) / 0.3))


def s_origin(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        img.alpha_composite(virus(t, 540, 760, 200 * ease_back(k / 0.6) + 1, PURPLE))
        title(img, "VIRUS G", 1120, 130, WHITE, PURPLE, appear=ease_out((k - 0.5) / 0.3))
        typewriter(img, "W. BIRKIN · UMBRELLA", k, 460, 50, (210, 200, 240))
    elif li == 1:
        k = ltime(sc, t, 1)
        img.alpha_composite(backlight((220, 120, 60), 540, 1000, 560, 520, 0.6))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        for i, x in enumerate((220, 400, 680, 860)):
            person(d, x, 1250, 0.85, (14, 16, 20, 255), "man", arm=1.3)
            fl = (k * 9 + i * 1.7) % 1 < 0.2
            if fl:
                d.ellipse([x + 90, 1250 - 510 * 0.85 * 0.62 - 25, x + 140, 1250 - 510 * 0.85 * 0.62 + 25], fill=(255, 230, 120, 255))
        img.alpha_composite(lay)
        title(img, "SOLDADOS DE UMBRELLA", 470, 70, WHITE, RED, appear=ease_out(k / 0.3))
        if int(k * 9) % 2 == 0 and k < 2.5:
            img.alpha_composite(Image.new("RGBA", (W, H), (255, 220, 160, 25)))
    elif li == 2:
        k = ltime(sc, t, 2)
        if k < 1.6:
            img.alpha_composite(syringe(540, 760, 1.2, PURPLE, fill=1 - clamp(k / 1.4), ang=20))
        else:
            kk = k - 1.6
            img.alpha_composite(giant_eye(t, 540, 760, 260, open_=ease_out(kk / 0.4), col=(230, 120, 30)))
            title(img, "MUTACIÓN", 1120, 120, RED, BLOOD, appear=ease_out(kk / 0.3), shake=random.Random(int(t * 30)).randint(-5, 5))
    else:
        k = ltime(sc, t, 3)
        img.alpha_composite(virus(t, 540, 660, 150, GREEN))
        title(img, "VIRUS T", 900, 120, GREEN, (0, 90, 30), appear=ease_out(k / 0.3))
        img.alpha_composite(rats(t, n=12, y=1180))


def s_rpd(img, sc, lt, t):
    li = line_idx(sc, t)
    img.alpha_composite(cached("rpd", police_station))
    if li == 0:
        k = ltime(sc, t, 0)
        img.alpha_composite(crowd(t, n=5, base=1320, s=0.45, seed=8, eyes=(255, 60, 40)))
        title(img, "PUZLES · ZOMBIS · LICKERS", 420, 64, WHITE, RED, appear=ease_out(k / 0.3))
    elif li == 1:
        k = ltime(sc, t, 1)
        dark = Image.new("RGBA", (W, H), (0, 0, 0, 120))
        img.alpha_composite(backlight((200, 40, 30), 540, 980, 520, 620, 0.8))
        img.alpha_composite(dark)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        step = abs(math.sin(k * 3))
        s = 1.0 + 0.25 * clamp(k / 5)
        person(d, 540, 1320 + 10 * step, s, (6, 6, 8, 255), "coat")
        img.alpha_composite(lay)
        title(img, "MR. X", 430, 140, WHITE, RED, appear=ease_out(k / 0.3), shake=int(6 * step) if k < 2 else 0)
    else:
        k = ltime(sc, t, 2)
        dossier(img, "BRIAN IRONS", "Jefe de policía de Raccoon City. Sobornado por Umbrella.", k, 760, RED, sil("man"),
                extra=("CORRUPTO", RED))


def s_ada(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        dossier(img, "ADA WONG", "Dice ser del FBI. En realidad, espía. Busca el virus G.", ltime(sc, t, 0), 760, RED, sil("dress"),
                extra=("ESPÍA", RED))
    else:
        k = ltime(sc, t, 1)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        img.alpha_composite(backlight((140, 160, 200), 540, 1000, 480, 520, 0.6))
        person(d, 430, 1240, 1.25, (12, 12, 16, 255), "woman")
        person(d, 660, 1240, 1.25, (12, 12, 16, 255), "girl")
        img.alpha_composite(cached("moon2", lambda: moon(540, 640, 220, (200, 210, 225))))
        img.alpha_composite(lay)
        title(img, "CLAIRE + SHERRY", 420, 84, WHITE, COLD, appear=ease_out(k / 0.3))
        if li == 2:
            k2 = ltime(sc, t, 2)
            img.alpha_composite(virus(t, 660, 1060, 50 * ease_back(k2 / 0.5) + 1, PURPLE))
            stamp(img, "INFECTADA", 540, 560, RED, appear=(k2 - 0.6) / 0.3, size=72, rot=-8)


def s_ending(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        on = int(t * 3) % 2 == 0
        img.alpha_composite(Image.new("RGBA", (W, H), (180, 0, 0, 60 if on else 15)))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        for i in range(8):  # pasillo en perspectiva
            f = i / 8
            m = 60 + f * 380
            d.rectangle([m, 380 + f * 300, W - m, 1300 - f * 300], outline=(60, 70, 80, 255), width=6)
        img.alpha_composite(lay)
        typewriter(img, "N.E.S.T.", k, 820, 120, (230, 220, 200))
        title(img, "LABORATORIO SECRETO", 980, 56, WHITE, RED, appear=ease_out((k - 0.6) / 0.3))
    elif li == 1:
        k = ltime(sc, t, 1)
        img.alpha_composite(syringe(540, 740, 1.2, (80, 200, 255), fill=1 - clamp((k - 0.8) / 1.4), ang=-15))
        title(img, "VACUNA «DEVIL»", 1080, 100, WHITE, (40, 140, 220), appear=ease_out(k / 0.3))
        stamp(img, "SHERRY A SALVO", 540, 460, GREEN, appear=(k - 1.4) / 0.3, size=60, rot=-6)
    elif li == 2:
        k = ltime(sc, t, 2)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        person(d, 540, 1250, 1.4, (150, 10, 20, 255), "dress")
        img.alpha_composite(fade(neon_glow_layer(lay, 20, 1), 1 - clamp((k - 0.8) / 1.6)))
        title(img, "¿SIGUE VIVA?", 440, 110, WHITE, RED, appear=ease_out((k - 1.0) / 0.3))
    else:
        k = ltime(sc, t, 3)
        x = 540 + (k - 1.5) * 120
        img.alpha_composite(train(t, x, 900, 1.0))
        if k > 1.2:
            img.alpha_composite(explosion(clamp((k - 1.2) / 1.2), 120, 900, 900))
        title(img, "AUTODESTRUCCIÓN", 440, 90, RED, BLOOD, appear=ease_out(k / 0.3),
              shake=random.Random(int(t * 30)).randint(-6, 6))


def s_cta(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        img.alpha_composite(skyline(t, fire=0.5))
        img.alpha_composite(missile(k / 2.2))
        if k > 2.2:
            img.alpha_composite(explosion(clamp((k - 2.2) / 1.2), 540, 1100, 1400))
            img.alpha_composite(Image.new("RGBA", (W, H), (255, 240, 220, int(200 * (1 - clamp((k - 2.2) / 0.5))))))
        title(img, "FIN DE RACCOON CITY", 440, 80, WHITE, RED, appear=ease_out(k / 0.3))
    else:
        k = ltime(sc, t, 1)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        person(d, 540, 1180, 1.05, (150, 10, 20, 255), "dress")
        img.alpha_composite(neon_glow_layer(lay, 20, 1))
        title(img, "¿Y ADA?", 420, 120, WHITE, RED, appear=ease_out(k / 0.3))
        title(img, "→ RESIDENT EVIL 4", 540, 64, (230, 220, 200), BLOOD, appear=ease_out((k - 0.6) / 0.3))
        if k > 2.0:
            follow_button(img, k, y=1230)


DRAW = dict(hook=s_hook, arrive=s_arrive, origin=s_origin, rpd=s_rpd, ada=s_ada, ending=s_ending, cta=s_cta)


def main():
    random.seed(1)
    np.random.seed(1)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.14, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = horror_bed(total, seed=1)
    sfx = np.zeros_like(music)
    place(sfx, sfx_sting(), 0.0, 0.8)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.5, up=False), max(0, sc["t0"] - 0.3), 0.55)
        place(sfx, sfx_glitch(0.22), sc["t0"], 0.5)
    sp = lambda si, li: SCENES[si]["line_spans"][li][0]
    place(sfx, sfx_type(14), sp(0, 1) + 0.4, 0.6)
    place(sfx, sfx_type(18), sp(1, 0), 0.6)
    place(sfx, sfx_type(10), sp(1, 1) + 0.2, 0.5)
    place(sfx, sfx_type(10), sp(1, 2) + 0.2, 0.5)
    place(sfx, sfx_boom(), sp(1, 3), 0.7)
    for i in range(6):
        place(sfx, sfx_gunshot(), sp(2, 1) + i * 0.33, 0.45)
    place(sfx, sfx_sting(), sp(2, 2) + 1.6, 0.9)
    for i in range(8):
        place(sfx, sfx_boom(0.6), sp(3, 1) + i * 0.62, 0.45)
    place(sfx, sfx_type(8), sp(3, 2) + 0.2, 0.5)
    place(sfx, sfx_sting(), sp(4, 2) + 0.6, 0.7)
    place(sfx, sfx_blip(900), sp(5, 1) + 1.4, 0.8)
    place(sfx, sfx_boom(1.6), sp(5, 3) + 1.2, 0.9)
    place(sfx, sfx_riser(2.0), sp(6, 0) + 0.2, 0.5)
    place(sfx, sfx_boom(2.0), sp(6, 0) + 2.2, 1.0)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music, sfx, wav, duck=0.45)
    frame = compose(SCENES, groups, total, DRAW, BG)
    preview_or_render(SCENES, frame, total, wav, os.path.join(OUT, "video1_historia_resident_evil_2.mp4"),
                      SCENES[0]["line_spans"][1][0] + 1.6, CACHE)


if __name__ == "__main__":
    main()
