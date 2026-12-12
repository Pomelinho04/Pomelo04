"""Piezas comunes del canal Resident Evil: estética de terror biológico, siluetas, música y montaje.
Todo se dibuja y sintetiza por código; no se usa ningún recurso de Capcom."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from engine import *  # noqa

RED, BLOOD, TOXIC, PALE, YELLOW, STEEL = (230, 30, 40), (120, 0, 8), (120, 255, 90), (225, 228, 232), (255, 226, 60), (150, 160, 170)

BG = vgradient(W, H, [(0, (6, 8, 8)), (0.45, (14, 20, 18)), (0.7, (10, 12, 12)), (1, (2, 2, 2))])
VIG = vignette_mask(0.7)
GRAIN = [np.random.RandomState(i).normal(0, 7, (H // 2, W // 2)).astype(np.float32) for i in range(6)]

_static = {}


def cached(key, fn):
    if key not in _static:
        _static[key] = fn()
    return _static[key]


def line_idx(sc, t):
    k = 0
    for i, (a, _) in enumerate(sc["line_spans"]):
        if t >= a - 0.05:
            k = i
    return k


def lt_line(sc, t, i):
    return t - sc["line_spans"][i][0]


def title(img, text, y, size, col=(255, 255, 255), glow=RED, appear=1.0, maxw=960, shake=0):
    if appear <= 0:
        return
    f = fit_font(text, maxw, size)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_text(lay, (W / 2 + shake, y + 20 * (1 - min(1, appear))), text, f, col, glow=glow, glow_radius=14, stroke=4,
              stroke_fill=(0, 0, 0))
    if appear < 1:
        arr = np.array(lay)
        arr[:, :, 3] = (arr[:, :, 3] * appear).astype(np.uint8)
        lay = Image.fromarray(arr)
    img.alpha_composite(lay)


def chip(img, text, lt, col=RED):
    a = ease_out(lt / 0.35)
    f = font(40, "ExtraBold")
    w = f.getlength(text) + 60
    y = 250 - 30 * (1 - a)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([W / 2 - w / 2, y - 32, W / 2 + w / 2, y + 32], fill=rgba(col, int(235 * a)))
    d.text((W / 2, y), text, font=f, fill=(255, 255, 255, int(255 * a)), anchor="mm")
    img.alpha_composite(lay)


def stamp(img, text, cx, cy, size, k, angle=-12, col=RED):
    if k <= 0:
        return
    s = 1 + 1.2 * (1 - ease_out(k / 0.18))
    f = font(int(size), "Black")
    tw = f.getlength(text)
    lay = Image.new("RGBA", (int(tw + 80), int(size * 1.7)), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.rectangle([6, 6, lay.width - 6, lay.height - 6], outline=rgba(col, 235), width=10)
    d.text((lay.width / 2, lay.height / 2), text, font=f, fill=rgba(col, 235), anchor="mm")
    arr = np.array(lay)
    holes = np.random.RandomState(3).rand(*arr.shape[:2]) < 0.12
    arr[holes, 3] = (arr[holes, 3] * 0.3).astype(np.uint8)
    lay = Image.fromarray(arr).rotate(angle, expand=True, resample=Image.BICUBIC)
    lay = lay.resize((max(1, int(lay.width * s)), max(1, int(lay.height * s))), Image.BILINEAR)
    img.alpha_composite(lay, (int(cx - lay.width / 2), int(cy - lay.height / 2)))


def biohazard(size, col=RED):
    """símbolo universal de riesgo biológico (dominio público), dibujado con máscaras"""
    S = size * 2
    m = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(m)
    c = S / 2
    R, D = S * 0.25, S * 0.14
    for k in range(3):
        a = -math.pi / 2 + k * 2 * math.pi / 3
        x, y = c + math.cos(a) * D, c + math.sin(a) * D
        d.ellipse([x - R, y - R, x + R, y + R], fill=255)
    for k in range(3):
        a = -math.pi / 2 + k * 2 * math.pi / 3
        x, y = c + math.cos(a) * D * 1.55, c + math.sin(a) * D * 1.55
        r = R * 0.72
        d.ellipse([x - r, y - r, x + r, y + r], fill=0)
    d.ellipse([c - S * 0.06, c - S * 0.06, c + S * 0.06, c + S * 0.06], fill=0)
    d.ellipse([c - S * 0.2, c - S * 0.2, c + S * 0.2, c + S * 0.2], outline=255, width=int(S * 0.035))
    for k in range(3):
        a = math.pi / 2 + k * 2 * math.pi / 3
        x, y = c + math.cos(a) * S * 0.1, c + math.sin(a) * S * 0.1
        d.line([(c, c), (x, y)], fill=0, width=int(S * 0.03))
    m = m.resize((size, size), Image.LANCZOS)
    lay = Image.new("RGBA", (size, size), rgba(col, 255))
    lay.putalpha(m)
    return lay


def soldier(d, cx, cy, s, col):
    """soldado con casco y gafas de visión nocturna, de pie"""
    d.ellipse([cx - 44 * s, cy - 300 * s, cx + 44 * s, cy - 210 * s], fill=col)
    d.chord([cx - 54 * s, cy - 320 * s, cx + 54 * s, cy - 230 * s], 180, 360, fill=col)
    d.rectangle([cx - 20 * s, cy - 335 * s, cx + 20 * s, cy - 300 * s], fill=col)
    d.polygon([(cx - 90 * s, cy - 200 * s), (cx + 90 * s, cy - 200 * s), (cx + 70 * s, cy - 20 * s), (cx - 70 * s, cy - 20 * s)], fill=col)
    d.rectangle([cx - 60 * s, cy - 30 * s, cx - 15 * s, cy + 200 * s], fill=col)
    d.rectangle([cx + 15 * s, cy - 30 * s, cx + 60 * s, cy + 200 * s], fill=col)
    d.line([(cx - 85 * s, cy - 190 * s), (cx - 110 * s, cy - 60 * s), (cx + 40 * s, cy - 110 * s)], fill=col, width=int(30 * s))
    d.rectangle([cx - 30 * s, cy - 130 * s, cx + 170 * s, cy - 100 * s], fill=col)  # fusil


def woman(d, cx, cy, s, col, ponytail=True):
    d.ellipse([cx - 38 * s, cy - 290 * s, cx + 38 * s, cy - 205 * s], fill=col)
    if ponytail:
        d.polygon([(cx + 20 * s, cy - 280 * s), (cx + 70 * s, cy - 250 * s), (cx + 60 * s, cy - 160 * s), (cx + 30 * s, cy - 230 * s)], fill=col)
    d.polygon([(cx - 75 * s, cy - 195 * s), (cx + 75 * s, cy - 195 * s), (cx + 55 * s, cy - 10 * s), (cx - 55 * s, cy - 10 * s)], fill=col)
    d.rectangle([cx - 50 * s, cy - 20 * s, cx - 12 * s, cy + 200 * s], fill=col)
    d.rectangle([cx + 12 * s, cy - 20 * s, cx + 50 * s, cy + 200 * s], fill=col)
    d.line([(cx + 70 * s, cy - 185 * s), (cx + 150 * s, cy - 120 * s), (cx + 230 * s, cy - 125 * s)], fill=col, width=int(26 * s))
    d.rectangle([cx + 200 * s, cy - 140 * s, cx + 270 * s, cy - 115 * s], fill=col)  # pistola/linterna


def zombie_hands(d, t, y0, col=(70, 80, 70, 255), n=7, seed=2):
    rnd = random.Random(seed)
    for i in range(n):
        x = 80 + i * (920 / (n - 1)) + rnd.uniform(-20, 20)
        reach = 120 + 60 * math.sin(t * 2 + i * 1.3)
        top = y0 - reach
        d.line([(x, y0 + 200), (x + 10, top)], fill=col, width=34)
        d.ellipse([x - 30, top - 40, x + 40, top + 20], fill=col)
        for f in range(4):
            d.line([(x - 20 + f * 18, top - 20), (x - 26 + f * 20, top - 80)], fill=col, width=10)


def ruined_city(seed=1, base=1180, col=(12, 6, 8, 255)):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rnd = random.Random(seed)
    x = -20
    while x < W:
        w = rnd.randrange(80, 170)
        h = rnd.randrange(250, 620)
        top = base - h
        pts = [(x, base), (x, top)]
        for k in range(4):  # bordes rotos
            pts.append((x + w * (k + 1) / 5, top + rnd.uniform(-40, 50)))
        pts += [(x + w, top + rnd.uniform(0, 80)), (x + w, base)]
        d.polygon(pts, fill=col)
        for r in range(int(h / 70)):
            for c in range(int(w / 50)):
                if rnd.random() < 0.12:
                    wx, wy = x + 15 + c * 50, top + 40 + r * 70
                    d.rectangle([wx, wy, wx + 20, wy + 30], fill=(255, 120, 60, 200))
        x += w + rnd.randrange(-10, 20)
    d.rectangle([0, base, W, H], fill=col)
    return lay


def follow_button(img, k, y, col=RED, txtcol=(255, 255, 255)):
    s = 1 + 0.06 * math.sin(k * 8)
    b = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(b)
    w, h = 520 * s, 130 * s
    bd.rounded_rectangle([540 - w / 2, y - h / 2, 540 + w / 2, y + h / 2], radius=65, fill=rgba(col, 255))
    bd.text((540, y), "SÍGUEME  +", font=font(int(70 * s), "Black"), fill=rgba(txtcol, 255), anchor="mm")
    img.alpha_composite(neon_glow_layer(b, 20, 1))


def poll(img, lt, question, opts, y0=540):
    title(img, question, 400, 80)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (n, txt, col) in enumerate(opts):
        a = ease_out((lt - 0.2 - i * 0.22) / 0.35)
        y = y0 + i * 130
        x = 140 - 80 * (1 - a)
        d.rounded_rectangle([x, y - 50, x + 800, y + 50], radius=50, fill=(10, 10, 12, int(230 * a)),
                            outline=rgba(col, int(255 * a)), width=4)
        d.text((x + 60, y), n, font=font(56, "Black"), fill=rgba(col, int(255 * a)), anchor="mm")
        d.text((x + 120, y), txt, font=font(52, "Black"), fill=(255, 255, 255, int(255 * a)), anchor="lm")
    img.alpha_composite(lay)


def make_frame_fn(scenes, groups, total, draw, accent=RED, bg=BG):
    def frame(t):
        sc, si = scenes[-1], len(scenes) - 1
        for i, s in enumerate(scenes):
            if s["t0"] <= t < s["t1"]:
                sc, si = s, i
                break
        lt = t - sc["t0"]
        img = Image.fromarray(bg).convert("RGBA")
        stage = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        draw[sc["kind"]](stage, sc, lt, t)
        if lt < 0.25 and si > 0:
            s = 1.07 - 0.07 * ease_out(lt / 0.25)
            stage = stage.resize((int(W * s), int(H * s)), Image.BILINEAR).crop(
                (int((W * s - W) / 2), int((H * s - H) / 2), int((W * s - W) / 2) + W, int((H * s - H) / 2) + H))
        img.alpha_composite(stage)
        chip(img, sc["chip"], lt, sc.get("chip_col", accent))
        draw_captions(img, groups, t, y=1330)
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 14, int(W * t / total), H], fill=rgba(accent, 255))
        arr = np.asarray(img.convert("RGB")).astype(np.float32) * VIG
        g = GRAIN[int(t * FPS) % len(GRAIN)]
        arr += np.repeat(np.repeat(g, 2, 0), 2, 1)[..., None]
        if random.Random(int(t * FPS)).random() < 0.04:
            arr *= 0.88
        if si > 0 and lt < 0.13:
            arr = rgb_split(np.clip(arr, 0, 255).astype(np.uint8), 20).astype(np.float32)
            arr = arr * (0.45 + 0.55 * lt / 0.13)
        return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    return frame


def horror_score(total, root=38, bpm=70, seed=0):
    """partitura de survival horror: dron grave, pulso de latido, cuerdas disonantes y campanitas"""
    rng = np.random.RandomState(seed)
    n = int(total * MSR) + MSR
    tt = np.arange(n) / MSR
    out = np.zeros(n, dtype=np.float32)
    for m, dt in ((root, 0.0), (root, 0.004), (root + 7, -0.003), (root + 13, 0.002)):
        out += osc_saw(note_hz(m), n, dt) * 0.045
    out = lowpass(out, 320) * (0.7 + 0.3 * np.sin(2 * np.pi * 0.06 * tt)).astype(np.float32)
    out += lowpass(rng.randn(n).astype(np.float32), 500) * 0.06
    beat = 60 / bpm
    b = 0.0
    while b < total:
        for off, g in ((0, 1.0), (0.24, 0.65)):
            k = int(0.25 * MSR)
            kt = np.arange(k) / MSR
            place(out, (np.sin(2 * np.pi * 50 * kt) * np.exp(-kt * 16) * 0.3 * g).astype(np.float32), b + off)
        b += beat
    # cuerdas disonantes que entran y salen
    for st in np.arange(2.0, total, 8.0):
        nb = int(5.0 * MSR)
        pad = np.zeros(nb, dtype=np.float32)
        for m in (root + 24, root + 25, root + 31):
            for dt in (-0.003, 0.003):
                pad += osc_saw(note_hz(m), nb, dt) * 0.014
        place(out, lowpass(pad, 2200) * adsr(nb, 1.8, 0.5, 0.8, 1.8), st)
    # campanita (caja de música rota)
    notes = [root + 36, root + 39, root + 43, root + 42]
    for i, st in enumerate(np.arange(4.0, total, 3.0)):
        nk = int(1.2 * MSR)
        kt = np.arange(nk) / MSR
        f = note_hz(notes[i % 4])
        bell = (np.sin(2 * np.pi * f * kt) + 0.3 * np.sin(2 * np.pi * f * 2.76 * kt)) * np.exp(-kt * 3.5) * 0.03
        place(out, bell.astype(np.float32), st)
    return out[: int(total * MSR)]


def run(scenes, draw, out_name, cache, voice="em_alex", speed=1.1, accent=RED, sfx_fn=None, cover_t=1.5, root=38):
    os.makedirs(os.path.dirname(out_name), exist_ok=True)
    os.makedirs(cache, exist_ok=True)
    v, words, total = build_timeline(scenes, voice=voice, speed=speed, cache_dir=cache)
    print(f"duración: {total:.1f}s")
    groups = caption_groups(words)
    music = horror_score(total, root=root)
    sfx = np.zeros_like(music)
    place(sfx, sfx_sting(), 0.0, 0.8)
    for sc in scenes[1:]:
        place(sfx, sfx_whoosh(0.45, up=False), max(0, sc["t0"] - 0.28), 0.6)
        place(sfx, sfx_glitch(0.22), sc["t0"], 0.5)
    if sfx_fn:
        sfx_fn(sfx, scenes)
    wav = os.path.join(cache, "mix.wav")
    mix_and_write(v, music, sfx, wav, duck=0.42)
    frame = make_frame_fn(scenes, groups, total, draw, accent=accent)
    if len(sys.argv) > 1 and sys.argv[1] == "--preview":
        k = 0
        for sc in scenes:
            for a, b in sc["line_spans"]:
                frame(a + (b - a) * 0.85).save(os.path.join(cache, f"prev_{k:02d}.png"))
                k += 1
        return
    render_video(frame, total, wav, out_name)
    frame(cover_t).save(out_name.replace(".mp4", "_portada.png"))
    print("OK", out_name)
