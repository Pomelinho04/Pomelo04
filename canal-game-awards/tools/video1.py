"""VÍDEO 1 — 5 juegos que se podrían anunciar en los Game Awards 2026 (cuenta atrás de rumores)."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(__file__))
from awards import *  # noqa

OUT = os.path.join(os.path.dirname(__file__), "..", "videos")
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v1")

SCENES = [
    dict(kind="hook", chip="GAME AWARDS 2026", lines=[
        ("El jueves, FromSoftware podría anunciar un juego nuevo… con mechas.",
         "El jueves, From Sóftuer podría anunciar un juego nuevo... con mechas."),
        ("Estos son 5 juegos que pueden aparecer en los Game Awards.",
         "Estos son cinco juegos que pueden aparecer en los Guéim Auords."),
    ]),
    dict(kind="spyro", chip="NÚMERO 5", chip_col=PURPLE, lines=[
        ("Número 5: Spyro: A Realm Beyond.", "Número cinco: Spáiro, a Relm Biyónd."),
        ("Este es seguro: Activision ha confirmado que enseñará más en la gala.",
         "Este es seguro: Activíshon ha confirmado que enseñará más en la gala."),
    ]),
    dict(kind="kotor", chip="NÚMERO 4", chip_col=RED, lines=[
        ("Número 4: el remake de Caballeros de la Antigua República.",
         "Número cuatro: el rimeik de Caballeros de la Antigua República."),
        ("Se anunció en 2021 y desde entonces, silencio.", "Se anunció en dos mil veintiuno, y desde entonces... silencio."),
        ("Un filtrador de Star Wars asegura que vuelve a aparecer el jueves.",
         "Un filtrador de Estar Uors asegura que vuelve a aparecer el jueves."),
    ]),
    dict(kind="jedi", chip="NÚMERO 3", chip_col=CYAN, lines=[
        ("Número 3: Star Wars Jedi 3.", "Número tres: Estar Uors Yedái tres."),
        ("Las filtraciones lo sitúan en 2027 y apuntan a esta gala…",
         "Las filtraciones lo sitúan en dos mil veintisiete, y apuntan a esta gala."),
        ("…pero ni EA ni Respawn han confirmado nada.", "Pero ni I A ni Rispón han confirmado nada."),
    ]),
    dict(kind="witcher", chip="NÚMERO 2", chip_col=GOLD, lines=[
        ("Número 2: The Witcher 4.", "Número dos: De Uícher cuatro."),
        ("El 3 de diciembre, Geoff Keighley publicó un teaser…", "El tres de diciembre, Yeff Kíli publicó un tíser."),
        ("…y CD Projekt le respondió con un GIF de Ciri, la protagonista.",
         "Y Ce De Próyekt le respondió con un gif de Siri, la protagonista."),
    ]),
    dict(kind="ghost", chip="NÚMERO 1", chip_col=CYAN, lines=[
        ("Y el número 1: GHOSTLIGHTS, lo próximo de FromSoftware.",
         "Y el número uno: Góstlaits, lo próximo de From Sóftuer."),
        ("Lo filtró un insider chino que ya acertó con Elden Ring.",
         "Lo filtró un insáider chino que ya acertó con Elden Ring."),
        ("Combate soulslike… y armaduras mecánicas que encuentras explorando.",
         "Combate sóulslaik... y armaduras mecánicas que encuentras explorando."),
        ("Saldría a finales de 2027 o en 2028. Ojo: no está confirmado.",
         "Saldría a finales de dos mil veintisiete, o en dos mil veintiocho. Ojo: no está confirmado."),
    ]),
    dict(kind="cta", chip="JUEVES 10 DE DICIEMBRE", tail=1.4, lines=[
        ("En España, el viernes a la 1:30 de la madrugada. En México, el jueves a las 6:30 de la tarde.",
         "En España, el viernes a la una y media de la madrugada. En México, el jueves a las seis y media de la tarde."),
        ("¿Cuál quieres que salga? Sígueme y el viernes te lo cuento todo.",
         "¿Cuál quieres que salga? Sígueme, y el viernes te lo cuento todo."),
    ]),
]


def tag(img, sc, t, text, col, x=820, y=480, delay=0.6):
    badge(img, text, x, y, col, appear=(t - sc["t0"] - delay) / 0.35)


# ------------------------------------------------------------------ escenas
def s_hook(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        img.alpha_composite(icon_mech(t, 540, 1000, 1.1, lights=clamp(k / 1.2)))
        title(img, "¿LO NUEVO DE", 420, 80, WHITE, CYAN, appear=ease_out(k / 0.4))
        title(img, "FROMSOFTWARE?", 520, 104, CYAN, (0, 80, 140), appear=ease_out((k - 0.3) / 0.4))
    else:
        k = ltime(sc, t, 1)
        img.alpha_composite(cached("trophy", lambda: trophy(540, 900, 1.3)))
        pop = ease_back(k / 0.45)
        title(img, "5 JUEGOS", 420 - 40 * (1 - pop), 170, WHITE, GOLD)
        title(img, "QUE SE PUEDEN ANUNCIAR", 560, 64, GOLD2, DEEP, appear=ease_out((k - 0.3) / 0.4))


def s_spyro(img, sc, lt, t):
    big_number(img, 5, lt, PURPLE)
    img.alpha_composite(icon_gems(t, 540, 820, 1.1))
    title(img, "SPYRO", 1100, 120, WHITE, PURPLE, appear=ease_out((lt - 0.2) / 0.4))
    title(img, "A REALM BEYOND", 1210, 60, (225, 200, 255), PURPLE, appear=ease_out((lt - 0.4) / 0.4))
    if line_idx(sc, t) >= 1:
        badge(img, "CONFIRMADO", 800, 470, GREEN, appear=ltime(sc, t, 1) / 0.35, size=44)


def s_kotor(img, sc, lt, t):
    big_number(img, 4, lt, RED)
    img.alpha_composite(starfield(t, speed=20))
    li = line_idx(sc, t)
    ign = clamp(lt / 0.5)
    img.alpha_composite(icon_saber(t, 330, 1050, -1.05, (255, 50, 60), 560, 1.0, ign))
    img.alpha_composite(icon_saber(t, 750, 1050, -2.09, (60, 160, 255), 560, 1.0, ign))
    if li == 0:
        title(img, "KOTOR REMAKE", 1170, 96, WHITE, RED, appear=ease_out((lt - 0.2) / 0.4))
    elif li == 1:
        k = ltime(sc, t, 1)
        title(img, "2021 → ???", 1170, 110, WHITE, RED, appear=ease_out(k / 0.3))
    else:
        k = ltime(sc, t, 2)
        title(img, "KOTOR REMAKE", 1170, 96, WHITE, RED)
        badge(img, "RUMOR", 820, 470, ORANGE, appear=k / 0.35, size=52)


def s_jedi(img, sc, lt, t):
    big_number(img, 3, lt, CYAN)
    img.alpha_composite(starfield(t, n=180, speed=140))
    li = line_idx(sc, t)
    img.alpha_composite(icon_saber(t, 540, 1080, -math.pi / 2, (60, 170, 255), 560, 1.0, clamp(lt / 0.5)))
    title(img, "STAR WARS JEDI 3", 1170, 92, WHITE, CYAN, appear=ease_out((lt - 0.2) / 0.4))
    if li >= 1:
        k = ltime(sc, t, 1)
        title(img, "¿2027?", 620, 120, GOLD2, DEEP, appear=ease_out(k / 0.3))
    if li >= 2:
        badge(img, "SIN CONFIRMAR", 790, 470, ORANGE, appear=ltime(sc, t, 2) / 0.35, size=44)


def s_witcher(img, sc, lt, t):
    big_number(img, 2, lt, GOLD)
    img.alpha_composite(icon_witcher(t, 540, 990, 1.15))
    li = line_idx(sc, t)
    title(img, "THE WITCHER 4", 1170, 100, WHITE, GOLD, appear=ease_out((lt - 0.2) / 0.4))
    if li >= 1:
        k = ltime(sc, t, 1)
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        a = ease_out(k / 0.35)
        y = 560 - 40 * (1 - a)
        panel(d, [150, y - 90, 930, y + 90], (130, 130, 150), a)
        d.ellipse([180, y - 50, 280, y + 50], fill=(60, 60, 80, int(255 * a)))
        d.text((230, y), "GK", font=font(40, "Black"), fill=(255, 255, 255, int(255 * a)), anchor="mm")
        d.text((310, y - 30), "Geoff Keighley · 3 DIC", font=font(34, "Bold"), fill=(170, 170, 190, int(255 * a)), anchor="lm")
        d.text((310, y + 22), "[ TEASER ] ▶", font=font(48, "Black"), fill=(255, 255, 255, int(255 * a)), anchor="lm")
        if li >= 2:
            k2 = ltime(sc, t, 2)
            b = ease_back(k2 / 0.4)
            yy = y + 200
            d.rounded_rectangle([330, yy - 80 * b, 930, yy + 80 * b], radius=24, fill=(30, 26, 40, int(240 * a)),
                                outline=rgba(GOLD, 255), width=5)
            if b > 0.6:
                d.text((630, yy - 24), "Respuesta de CD PROJEKT", font=font(32, "Bold"), fill=rgba(GOLD, 255), anchor="mm")
                d.text((630, yy + 26), "[ GIF de CIRI ]", font=font(52, "Black"), fill=(255, 255, 255, 255), anchor="mm")
        img.alpha_composite(lay)


def s_ghost(img, sc, lt, t):
    big_number(img, 1, lt, CYAN)
    li = line_idx(sc, t)
    k0 = ltime(sc, t, 0)
    img.alpha_composite(icon_mech(t, 540, 930, 0.95, lights=clamp(k0 / 0.8)))
    title(img, "GHOSTLIGHTS", 1170, 120, WHITE, CYAN, appear=ease_out((lt - 0.3) / 0.4))
    if li == 1:
        k = ltime(sc, t, 1)
        badge(img, "FILTRACIÓN", 800, 470, RED, appear=k / 0.35, size=48)
        title(img, "INSIDER CHINO · BILIBILI", 600, 56, GOLD2, DEEP, appear=ease_out((k - 0.3) / 0.3))
    elif li == 2:
        k = ltime(sc, t, 2)
        title(img, "SOULSLIKE", 560, 90, WHITE, RED, appear=ease_out(k / 0.3))
        title(img, "+ MECHAS", 670, 100, CYAN, (0, 80, 140), appear=ease_out((k - 1.0) / 0.3))
    elif li == 3:
        k = ltime(sc, t, 3)
        title(img, "¿FINALES 2027 / 2028?", 580, 76, WHITE, CYAN, appear=ease_out(k / 0.3))
        if k > 2.6:
            badge(img, "NO CONFIRMADO", 540, 720, ORANGE, appear=(k - 2.6) / 0.35, size=52, rot=4)


def s_cta(img, sc, lt, t):
    li = line_idx(sc, t)
    title(img, "¿A QUÉ HORA ES?", 400, 84, WHITE, GOLD, appear=ease_out(lt / 0.3))
    rows = [("ESPAÑA", "01:30", "viernes 11"), ("MÉXICO", "18:30", "jueves 10"),
            ("COLOMBIA", "19:30", "jueves 10"), ("ARGENTINA", "21:30", "jueves 10")]
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (pais, hora, dia) in enumerate(rows):
        a = ease_out((lt - 0.2 - i * 0.2) / 0.35)
        y = 540 + i * 135
        x = 110 - 80 * (1 - a)
        panel(d, [x, y - 55, x + 860, y + 55], GOLD if i == 0 else (120, 100, 70), a, radius=55, width=4)
        d.text((x + 50, y), pais, font=font(46, "Black"), fill=(255, 255, 255, int(255 * a)), anchor="lm")
        d.text((x + 560, y), hora, font=mono(58), fill=rgba(GOLD, int(255 * a)), anchor="mm")
        d.text((x + 820, y), dia, font=font(30, "SemiBold"), fill=(190, 180, 170, int(255 * a)), anchor="rm")
    img.alpha_composite(lay)
    if li == 1:
        follow_button(img, ltime(sc, t, 1), y=1130)


DRAW = dict(hook=s_hook, spyro=s_spyro, kotor=s_kotor, jedi=s_jedi, witcher=s_witcher, ghost=s_ghost, cta=s_cta)
BEAMS = dict(hook=(255, 230, 170), spyro=(200, 150, 255), kotor=(255, 120, 120), jedi=(140, 200, 255),
             witcher=(255, 230, 170), ghost=(120, 220, 255), cta=(255, 230, 170))


def make_frame_fn(scenes, groups, total):
    def frame(t):
        sc, si = current_scene(scenes, t)
        lt = t - sc["t0"]
        img = base_frame(t, beam_col=BEAMS[sc["kind"]], particles_on=sc["kind"] in ("hook", "cta", "spyro", "witcher"))
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        DRAW[sc["kind"]](stage, sc, lt, t)
        img.alpha_composite(zoom_in(stage, lt, si))
        return finish(img, t, total, groups, sc, si, lt)
    return frame


def main():
    random.seed(1)
    np.random.seed(1)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.16, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = gala_music(total, bpm=116) * 0.8
    sfx = np.zeros_like(music)
    place(sfx, sfx_boom(), 0.0, 0.7)
    place(sfx, sfx_shimmer(), SCENES[0]["line_spans"][1][0], 0.8)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.45, up=True), max(0, sc["t0"] - 0.35), 0.6)
        place(sfx, sfx_boom(0.8), sc["t0"], 0.35)
    for sc in SCENES[1:6]:
        if sc["kind"] in ("spyro",):
            place(sfx, sfx_blip(1500), sc["line_spans"][1][0], 0.8)
    place(sfx, sfx_drumroll(1.2), SCENES[5]["t0"] - 1.3, 0.9)
    place(sfx, sfx_shimmer(), SCENES[5]["t0"], 0.9)
    place(sfx, sfx_glitch(0.25), SCENES[5]["line_spans"][1][0], 0.5)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music, sfx, wav, duck=0.3)
    frame = make_frame_fn(SCENES, groups, total)
    if len(sys.argv) > 1 and sys.argv[1] == "--preview":
        k = 0
        for sc in SCENES:
            for a, b in sc["line_spans"]:
                frame(a + (b - a) * 0.8).save(os.path.join(CACHE, f"prev_{k:02d}.png"))
                k += 1
        return
    out = os.path.join(OUT, "video1_5_anuncios_game_awards.mp4")
    render_video(frame, total, wav, out)
    frame(SCENES[0]["line_spans"][1][0] + 1.5).save(os.path.join(OUT, "video1_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
