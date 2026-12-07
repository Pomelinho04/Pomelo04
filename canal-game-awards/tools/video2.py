"""VÍDEO 2 — ¿Quién gana el GOTY 2026? Nominados y 4 datos raros."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(__file__))
from awards import *  # noqa

OUT = os.path.join(os.path.dirname(__file__), "..", "videos")
CACHE = os.path.join(os.path.dirname(__file__), "..", ".cache", "v2")

PINK = (255, 90, 170)
SONY = (70, 120, 255)

SCENES = [
    dict(kind="hook", chip="GOTY 2026", lines=[
        ("Hay un juego que, según las apuestas, ya ha ganado el GOTY.",
         "Hay un juego que, según las apuestas, ya ha ganado el góti."),
        ("Y esta gala tiene datos muy raros.", "Y esta gala tiene datos muy raros."),
    ]),
    dict(kind="nominees", chip="LOS 6 NOMINADOS", lines=[
        ("Los seis nominados a juego del año:", "Los seis nominados a juego del año:"),
        ("007 First Light, Control Resonant, GTA 6,", "Doble cero siete Férst Lait, Contról Résonant, Ge Te A seis,"),
        ("Phantom Blade Zero, Resident Evil Requiem y Zelda: Ocarina of Time.",
         "Fántom Bléid Sírou, Résident Ívil Réquiem, y Zelda, Ocarina of Táim."),
    ]),
    dict(kind="dato1", chip="DATO 1", lines=[
        ("GTA 6 fue nominado el 17 de noviembre…", "Ge Te A seis fue nominado el diecisiete de noviembre..."),
        ("…dos días antes de salir a la venta.", "dos días antes de salir a la venta."),
        ("Y lidera la gala con 8 nominaciones.", "Y lidera la gala con ocho nominaciones."),
    ]),
    dict(kind="dato2", chip="DATO 2", lines=[
        ("El 1 de diciembre, en los mercados de predicción, GTA 6 estaba al 95 %.",
         "El uno de diciembre, en los mercados de predicción, Ge Te A seis estaba al noventa y cinco por ciento."),
        ("Zelda, al 5 %. Los otros cuatro, al 1 %.", "Zelda, al cinco. Los otros cuatro, al uno."),
    ]),
    dict(kind="dato3", chip="DATO 3", lines=[
        ("Zelda: Ocarina of Time es un remake casi calcado del original de 1998.",
         "Zelda, Ocarina of Táim, es un rimeik casi calcado del original de mil novecientos noventa y ocho."),
        ("Es la quinta vez que un remake entra en la categoría… y hay polémica.",
         "Es la quinta vez que un rimeik entra en la categoría... y hay polémica."),
    ]),
    dict(kind="dato4", chip="DATO 4", lines=[
        ("Y el más raro: por primera vez desde 2014…", "Y el más raro: por primera vez desde dos mil catorce..."),
        ("…Sony no tiene ni un solo juego nominado al GOTY.", "Sóni no tiene ni un solo juego nominado al góti."),
    ]),
    dict(kind="cta", chip="JUEVES 10 DE DICIEMBRE", tail=1.4, lines=[
        ("Puedes votar hasta las 3 de la madrugada del jueves, hora de España.",
         "Puedes votar hasta las tres de la madrugada del jueves, hora de España."),
        ("¿Quién crees que gana? Pon tu GOTY en comentarios y sígueme para la gala.",
         "¿Quién crees que gana? Pon tu góti en comentarios, y sígueme para la gala."),
    ]),
]

NOMINEES = [
    ("007", "FIRST LIGHT", (210, 210, 220), icon_iris),
    ("CONTROL", "RESONANT", (255, 70, 70), icon_rings),
    ("GTA VI", "", PINK, icon_sunset),
    ("PHANTOM", "BLADE ZERO", (235, 235, 240), icon_brush),
    ("RESIDENT EVIL", "REQUIEM", (255, 40, 50), icon_heartbeat),
    ("ZELDA", "OCARINA OF TIME", (90, 150, 255), icon_ocarina),
]


def nominee_card(img, t, i, cx, cy, a, highlight=False, dim=False):
    if a <= 0:
        return
    name, sub, col, icon = NOMINEES[i]
    cw, ch = 440, 290
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    y = cy + 60 * (1 - ease_out(a))
    panel(d, [cx - cw / 2, y - ch / 2, cx + cw / 2, y + ch / 2], GOLD if highlight else col, 1.0, width=8 if highlight else 4)
    ic = icon(t, cx, y - 35, 0.38)
    lay.alpha_composite(ic)
    d = ImageDraw.Draw(lay)
    f = fit_font(name, cw - 40, 48)
    d.text((cx, y + 78), name, font=f, fill=(255, 255, 255, 255), anchor="mm", stroke_width=3, stroke_fill=(0, 0, 0, 255))
    if sub:
        d.text((cx, y + 118), sub, font=fit_font(sub, cw - 40, 30, "Bold"), fill=rgba(col, 255), anchor="mm")
    if dim:
        d.rounded_rectangle([cx - cw / 2, y - ch / 2, cx + cw / 2, y + ch / 2], radius=28, fill=(0, 0, 0, 150))
    img.alpha_composite(fade(lay, clamp(a * 2)))


GRID = [(300, 560), (780, 560), (300, 920), (780, 920), (300, 1280), (780, 1280)]


# ------------------------------------------------------------------ escenas
def s_hook(img, sc, lt, t):
    li = line_idx(sc, t)
    s = 1.25 + 0.03 * math.sin(t * 2)
    img.alpha_composite(trophy(540, 980, s))
    pop = ease_back(lt / 0.45)
    title(img, "¿YA HAY", 400 - 40 * (1 - pop), 120, WHITE, GOLD)
    title(img, "GANADOR?", 530 - 40 * (1 - pop), 150, GOLD2, DEEP)
    if li == 1:
        badge(img, "DATOS RAROS", 540, 1430, RED, appear=ltime(sc, t, 1) / 0.35, size=60, rot=-4)


def s_nominees(img, sc, lt, t):
    li = line_idx(sc, t)
    spans = sc["line_spans"]
    # cada tarjeta aparece cuando la voz la nombra (reparto lineal dentro de cada frase)
    starts = []
    a1, b1 = spans[1]
    a2, b2 = spans[2]
    for k in range(3):
        starts.append(a1 + (b1 - a1) * k / 3)
    for k in range(3):
        starts.append(a2 + (b2 - a2) * k / 3.2)
    if li == 0:
        title(img, "JUEGO DEL AÑO", 700, 110, WHITE, GOLD, appear=ease_out(lt / 0.3))
        title(img, "6 NOMINADOS", 840, 80, GOLD2, DEEP, appear=ease_out((lt - 0.4) / 0.3))
        return
    for i, (cx, cy) in enumerate(GRID):
        a = (t - starts[i]) / 0.35
        cyy = {560: 470, 920: 785, 1280: 1100}[cy]
        nominee_card(img, t, i, cx, cyy, a, highlight=0 <= t - starts[i] < 0.8)


def s_dato1(img, sc, lt, t):
    li = line_idx(sc, t)
    img.alpha_composite(icon_sunset(t, 540, 1120, 0.9))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)

    def cal(cx, cy, day, label, col, a):
        if a <= 0:
            return
        y = cy + 40 * (1 - ease_out(a))
        al = int(255 * clamp(a * 2))
        d.rounded_rectangle([cx - 170, y - 170, cx + 170, y + 170], radius=26, fill=(250, 248, 245, al))
        d.rounded_rectangle([cx - 170, y - 170, cx + 170, y - 90], radius=26, fill=rgba(col, al))
        d.rectangle([cx - 170, y - 110, cx + 170, y - 90], fill=rgba(col, al))
        d.text((cx, y - 130), "NOV 2026", font=font(36, "Black"), fill=(255, 255, 255, al), anchor="mm")
        d.text((cx, y + 20), day, font=font(150, "Black"), fill=(20, 20, 24, al), anchor="mm")
        d.text((cx, y + 125), label, font=font(34, "Black"), fill=rgba(col, al), anchor="mm")

    cal(290, 620, "17", "NOMINADO", GOLD if True else GOLD, ease_out(lt / 0.4))
    if li >= 1:
        k = ltime(sc, t, 1)
        cal(790, 620, "19", "A LA VENTA", PINK, ease_out(k / 0.4))
        # flecha
        p = clamp(k / 0.5)
        d.line([(470, 620), (470 + 140 * p, 620)], fill=rgba(GOLD, 255), width=12)
        if p >= 1:
            d.polygon([(600, 595), (630, 620), (600, 645)], fill=rgba(GOLD, 255))
    img.alpha_composite(lay)
    if li == 2:
        k = ltime(sc, t, 2)
        # contador que sube hasta 8
        n = min(8, 1 + int(k / 0.12))
        dim = Image.new("RGBA", (W, H), (0, 0, 0, int(170 * clamp(k / 0.3))))
        img.alpha_composite(dim)
        title(img, str(n), 760, 380, GOLD2, GOLD, appear=1.0)
        title(img, "NOMINACIONES", 1000, 80, WHITE, GOLD, appear=ease_out((k - 0.3) / 0.3))


def s_dato2(img, sc, lt, t):
    li = line_idx(sc, t)
    title(img, "PROBABILIDAD DE GANAR", 420, 62, WHITE, GOLD, appear=ease_out(lt / 0.3))
    title(img, "MERCADOS DE PREDICCIÓN · 1 DIC", 500, 36, (200, 190, 170), DEEP, appear=ease_out((lt - 0.2) / 0.3))
    rows = [("GTA VI", 95, PINK, 0), ("ZELDA", 5, (90, 150, 255), 1), ("RESIDENT EVIL", 1, (255, 40, 50), 1),
            ("CONTROL", 1, (255, 70, 70), 1), ("007", 1, (210, 210, 220), 1), ("PHANTOM BLADE", 1, (235, 235, 240), 1)]
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (name, pct, col, line) in enumerate(rows):
        if li < line:
            continue
        k = ltime(sc, t, line) - (0 if line == 0 else 0.15 * (i - 1))
        if k <= 0:
            continue
        p = ease_out(k / 1.0)
        y = 620 + i * 112
        d.text((90, y - 30), name, font=font(34, "Black"), fill=(255, 255, 255, 255), anchor="lm")
        d.rounded_rectangle([90, y, 990, y + 44], radius=22, fill=(40, 34, 40, 255))
        wbar = max(44, 900 * pct / 100 * p)
        d.rounded_rectangle([90, y, 90 + wbar, y + 44], radius=22, fill=rgba(col, 255))
        val = int(round(pct * p))
        d.text((990, y - 30), f"{val} %", font=mono(40), fill=rgba(GOLD if i == 0 else col, 255), anchor="rm")
    img.alpha_composite(lay)


def s_dato3(img, sc, lt, t):
    li = line_idx(sc, t)
    img.alpha_composite(icon_ocarina(t, 520, 800, 1.0))
    title(img, "1998", 520, 120, (180, 180, 190), (60, 60, 80), appear=ease_out(lt / 0.3))
    if lt > 0.8:
        k = lt - 0.8
        title(img, "→ 2026", 1090, 110, WHITE, (90, 150, 255), appear=ease_out(k / 0.3))
    if li >= 1:
        k = ltime(sc, t, 1)
        badge(img, "5.º REMAKE NOMINADO", 540, 1210, GOLD, appear=k / 0.35, size=46, rot=-3)
        if k > 2.2:
            badge(img, "POLÉMICA", 800, 420, RED, appear=(k - 2.2) / 0.3, size=50, rot=8)


def s_dato4(img, sc, lt, t):
    li = line_idx(sc, t)
    title(img, "SONY EN EL GOTY", 420, 80, WHITE, SONY, appear=ease_out(lt / 0.3))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    years = list(range(2014, 2027))
    for i, yv in enumerate(years):
        col_i, row = i % 4, i // 4
        cx, cy = 180 + col_i * 240, 580 + row * 170
        a = ease_out((lt - i * 0.12) / 0.3)
        if a <= 0:
            continue
        last = yv == 2026
        if last and li < 1:
            continue
        if last:
            k = ltime(sc, t, 1)
            a = ease_back(k / 0.4)
            cx, cy = 540, cy
            r = 80 * a
            d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(30, 10, 14, 255), outline=rgba(RED, 255), width=8)
            d.line([(cx - r * 0.5, cy - r * 0.5), (cx + r * 0.5, cy + r * 0.5)], fill=rgba(RED, 255), width=14)
            d.line([(cx - r * 0.5, cy + r * 0.5), (cx + r * 0.5, cy - r * 0.5)], fill=rgba(RED, 255), width=14)
            d.text((cx, cy + 115), "2026", font=font(44, "Black"), fill=rgba(RED, 255), anchor="mm")
        else:
            r = 62 * a
            d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=rgba(SONY, 255))
            d.text((cx, cy), "✓", font=font(int(60 * a) + 1, "Black"), fill=(255, 255, 255, 255), anchor="mm")
            d.text((cx, cy + 95), str(yv), font=font(36, "Bold"), fill=(200, 210, 255, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


def s_cta(img, sc, lt, t):
    li = line_idx(sc, t)
    if li == 0:
        k = ltime(sc, t, 0)
        title(img, "VOTA ANTES DE", 520, 80, WHITE, GOLD, appear=ease_out(k / 0.3))
        title(img, "03:00", 720, 220, GOLD2, GOLD, appear=ease_out((k - 0.2) / 0.3))
        title(img, "JUEVES · HORA DE ESPAÑA", 900, 50, WHITE, DEEP, appear=ease_out((k - 0.4) / 0.3))
    else:
        k = ltime(sc, t, 1)
        title(img, "¿QUIÉN GANA?", 400, 96, WHITE, GOLD, appear=ease_out(k / 0.3))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        for i, (name, sub, col, _) in enumerate(NOMINEES):
            a = ease_out((k - 0.1 - i * 0.1) / 0.3)
            if a <= 0:
                continue
            cx = 300 if i % 2 == 0 else 780
            cy = 560 + (i // 2) * 130
            x0 = cx - 220 - 60 * (1 - a)
            panel(d, [x0, cy - 52, x0 + 440, cy + 52], col, a, radius=52, width=4)
            label = name if not sub or name in ("007",) else name
            d.text((x0 + 220, cy), label, font=fit_font(label, 380, 44), fill=(255, 255, 255, int(255 * a)), anchor="mm")
        img.alpha_composite(lay)
        if k > 1.2:
            follow_button(img, k, y=1100)


DRAW = dict(hook=s_hook, nominees=s_nominees, dato1=s_dato1, dato2=s_dato2, dato3=s_dato3, dato4=s_dato4, cta=s_cta)
BEAMS = dict(hook=(255, 230, 170), nominees=(255, 230, 170), dato1=(255, 150, 200), dato2=(255, 230, 170),
             dato3=(140, 180, 255), dato4=(120, 150, 255), cta=(255, 230, 170))


def make_frame_fn(scenes, groups, total):
    def frame(t):
        sc, si = current_scene(scenes, t)
        lt = t - sc["t0"]
        img = base_frame(t, beam_col=BEAMS[sc["kind"]], particles_on=sc["kind"] in ("hook", "cta", "nominees"))
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        DRAW[sc["kind"]](stage, sc, lt, t)
        img.alpha_composite(zoom_in(stage, lt, si))
        return finish(img, t, total, groups, sc, si, lt)
    return frame


def main():
    random.seed(2)
    np.random.seed(2)
    os.makedirs(OUT, exist_ok=True)
    voice, words, total = build_timeline(SCENES, voice="em_alex", speed=1.16, cache_dir=CACHE)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = gala_music(total, bpm=122, seed=4) * 0.8
    sfx = np.zeros_like(music)
    place(sfx, sfx_boom(), 0.0, 0.7)
    place(sfx, sfx_shimmer(), 0.2, 0.8)
    for sc in SCENES[1:]:
        place(sfx, sfx_whoosh(0.45, up=True), max(0, sc["t0"] - 0.35), 0.6)
        place(sfx, sfx_boom(0.8), sc["t0"], 0.3)
    nom = SCENES[1]["line_spans"]
    for (a, b), den in ((nom[1], 3), (nom[2], 3.2)):
        for k in range(3):
            place(sfx, sfx_blip(1100 + 150 * k), a + (b - a) * k / den, 0.7)
    d1 = SCENES[2]["line_spans"][2][0]
    for k in range(8):
        place(sfx, sfx_blip(900 + 80 * k, 0.06), d1 + k * 0.12, 0.6)
    place(sfx, sfx_shimmer(), d1 + 0.9, 0.8)
    place(sfx, sfx_drumroll(1.0), SCENES[5]["line_spans"][1][0] - 1.0, 0.8)
    place(sfx, sfx_boom(1.2), SCENES[5]["line_spans"][1][0], 0.7)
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
    out = os.path.join(OUT, "video2_quien_gana_goty_2026.mp4")
    render_video(frame, total, wav, out)
    frame(1.6).save(os.path.join(OUT, "video2_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
