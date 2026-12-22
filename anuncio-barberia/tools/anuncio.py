"""Anuncio vertical de barbería (TikTok / Reels / Shorts) a partir de un vídeo grabado con el móvil.

Uso:  python3 anuncio.py /ruta/al/video.mp4 [--preview]

Para personalizarlo, cambia el bloque MARCA de abajo y vuelve a ejecutar.
"""
import math
import os
import random
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
from engine import *  # noqa

# ------------------------------------------------------------------ MARCA (edita aquí)
MARCA = dict(
    nombre="BARBERÍA",                      # nombre del negocio
    lema="Tu estilo, en buenas manos",
    cta="RESERVA TU CITA",
    contacto="Escríbenos por mensaje directo",  # p. ej. «Tel. 600 000 000» o «@tubarberia»
    direccion="",                           # p. ej. «C/ Mayor 12 · Madrid» (vacío = no se muestra)
)

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "videos")
CACHE = os.path.join(ROOT, ".cache")

GOLD = (222, 180, 100)
CREAM = (246, 238, 222)
INK = (14, 12, 10)
POLE_R, POLE_B = (200, 30, 40), (30, 70, 170)

# guion: (texto en pantalla, texto que lee la voz, tramo del vídeo original [ini, fin] en segundos, rótulo)
SHOTS = [
    ("¿Sales de la barbería igual que entraste?", "¿Sales de la barbería igual que entraste?", (0.4, None), "¿OTRA VEZ IGUAL?"),
    ("Aquí te cuidamos de verdad.", "Aquí te cuidamos de verdad.", (5.0, None), "ATENCIÓN PERSONALIZADA"),
    ("Masaje capilar incluido.", "Masaje capilar incluido.", (13.0, None), "MASAJE CAPILAR"),
    ("Cada detalle cuenta…", "Cada detalle cuenta...", (18.0, None), "CADA DETALLE CUENTA"),
    ("…y el resultado se nota.", "y el resultado se nota.", (21.6, None), "ACABADO PERFECTO"),
]
END_LINE = (f"{MARCA['nombre'].capitalize()}. {MARCA['lema']}. Reserva tu cita.",
            f"{MARCA['nombre'].capitalize()}. {MARCA['lema']}. Reserva tu cita.")
MIN_SHOT = 3.2
END_DUR_MIN = 4.2


# ------------------------------------------------------------------ lectura del vídeo
class Source:
    """lee el vídeo original fotograma a fotograma (ya girado, escalado a 1080x1920, 30 fps)"""

    def __init__(self, path):
        cmd = ["ffmpeg", "-v", "error", "-i", path, "-vf",
               f"fps={FPS},scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}",
               "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
        self.p = subprocess.Popen(cmd, stdout=subprocess.PIPE)
        self.idx = -1
        self.cur = None
        dur = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                             "-of", "default=nw=1:nk=1", path]).decode())
        self.duration = dur

    def frame(self, i):
        n = W * H * 3
        while self.idx < i:
            buf = self.p.stdout.read(n)
            if len(buf) < n:
                break
            self.cur = np.frombuffer(buf, dtype=np.uint8).reshape(H, W, 3)
            self.idx += 1
        return self.cur


def grade(arr):
    """look de barbería: contraste, calidez y sombras profundas"""
    a = arr.astype(np.float32) / 255
    a = np.clip((a - 0.5) * 1.12 + 0.5, 0, 1)
    a = a ** 1.08
    a[..., 0] *= 1.05
    a[..., 2] *= 0.94
    lum = a.mean(axis=2, keepdims=True)
    a = lum + (a - lum) * 0.92
    return np.clip(a * 255, 0, 255)


VIG = vignette_mask(0.5)


# ------------------------------------------------------------------ gráficos
def pole_stripe(w, h, t, speed=120):
    """franja de barbero (rojo, blanco, azul) que se desplaza"""
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    period = 90
    off = (t * speed) % period
    cols = [POLE_R, (250, 250, 250), POLE_B, (250, 250, 250)]
    x = -h - period + off
    k = 0
    while x < w + h:
        c = cols[k % 4]
        d.polygon([(x, h), (x + h, 0), (x + h + period / 4, 0), (x + period / 4, h)], fill=(*c, 255))
        x += period / 4
        k += 1
    return img


def scissors(cx, cy, s, ang_open, col=CREAM):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for side in (-1, 1):
        a = side * ang_open
        dx, dy = math.cos(a), math.sin(a)
        tip = (cx + dx * 150 * s, cy + dy * 150 * s)
        d.polygon([(cx, cy - 8 * s * side), tip, (cx, cy + 8 * s * side)], fill=(*col, 255))
        hx, hy = cx - math.cos(-a) * 80 * s, cy - math.sin(-a) * 80 * s
        d.line([(cx, cy), (hx, hy)], fill=(*col, 255), width=int(10 * s))
        r = 30 * s
        d.ellipse([hx - r, hy - r, hx + r, hy + r], outline=(*col, 255), width=int(9 * s))
    d.ellipse([cx - 9 * s, cy - 9 * s, cx + 9 * s, cy + 9 * s], fill=(*GOLD, 255))
    return lay


def label(img, text, k, y=1500):
    """rótulo tipo cartel: franja de barbero + texto grande con entrada lateral"""
    if k <= 0:
        return
    a = ease_out(k / 0.35)
    f = fit_font(text, 800, 80)
    tw = f.getlength(text)
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    x = W / 2 - 160 * (1 - a)
    pad = 36
    d.rectangle([x - tw / 2 - pad, y - 70, x + tw / 2 + pad, y + 70], fill=(*INK, int(225 * a)))
    stripe = pole_stripe(int(tw + 2 * pad), 14, k)
    lay.alpha_composite(stripe, (int(x - tw / 2 - pad), int(y + 70)))
    d.text((x, y), text, font=f, fill=(*CREAM, int(255 * a)), anchor="mm")
    img.alpha_composite(fade(lay, clamp(k / 0.15)))


def fade(lay, a):
    if a >= 1:
        return lay
    arr = np.array(lay)
    arr[:, :, 3] = (arr[:, :, 3] * max(0.0, a)).astype(np.uint8)
    return Image.fromarray(arr)


def corner_logo(img, t):
    f = font(34, "Black")
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    text = MARCA["nombre"]
    w = f.getlength(text) + 40
    d.rectangle([60, 140, 60 + w, 196], fill=(*INK, 200))
    d.text((80, 168), text, font=f, fill=(*GOLD, 255), anchor="lm")
    lay.alpha_composite(pole_stripe(int(w), 8, t), (60, 196))
    img.alpha_composite(lay)


def end_card(img, k, t):
    """tarjeta final sobre el último plano desenfocado"""
    dark = Image.new("RGBA", (W, H), (*INK, int(200 * clamp(k / 0.4))))
    img.alpha_composite(dark)
    a = ease_back(k / 0.5)
    img.alpha_composite(fade(scissors(540, 560, 1.3, 0.18 + 0.25 * abs(math.sin(t * 5)) * clamp(1.5 - k)), clamp(k / 0.3)))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    name = MARCA["nombre"]
    f = fit_font(name, 940, 170)
    glow_text(lay, (540, 820 + 30 * (1 - a)), name, f, CREAM, glow=GOLD, glow_radius=18, stroke=3, stroke_fill=INK)
    sw = int(min(940, f.getlength(name)))
    lay.alpha_composite(pole_stripe(sw, 18, t), (int(540 - sw / 2), 920))
    if k > 0.5:
        b = ease_out((k - 0.5) / 0.4)
        d.text((540, 1010), MARCA["lema"], font=fit_font(MARCA["lema"], 900, 56, "SemiBold"), fill=(*GOLD, int(255 * b)), anchor="mm")
    if k > 1.0:
        b = ease_back((k - 1.0) / 0.4)
        s = 1 + 0.04 * math.sin(t * 7)
        bw, bh = 640 * s * b, 130 * s * b
        d.rounded_rectangle([540 - bw / 2, 1180 - bh / 2, 540 + bw / 2, 1180 + bh / 2], radius=int(65 * b) + 1, fill=(*GOLD, 255))
        if b > 0.6:
            d.text((540, 1180), MARCA["cta"], font=fit_font(MARCA["cta"], 580 * s, int(64 * s), "Black"), fill=(*INK, 255), anchor="mm")
    if k > 1.4:
        b = ease_out((k - 1.4) / 0.4)
        d.text((540, 1320), MARCA["contacto"], font=fit_font(MARCA["contacto"], 900, 46, "Bold"), fill=(*CREAM, int(255 * b)), anchor="mm")
        if MARCA["direccion"]:
            d.text((540, 1390), MARCA["direccion"], font=fit_font(MARCA["direccion"], 900, 40, "Medium"),
                   fill=(*CREAM, int(200 * b)), anchor="mm")
    img.alpha_composite(lay)


# ------------------------------------------------------------------ música (original)
def barber_beat(total, bpm=92, seed=3):
    rng = np.random.RandomState(seed)
    n = int(total * MSR) + MSR
    out = np.zeros(n, dtype=np.float32)
    beat = 60 / bpm
    prog = [(57, 60, 64, 67), (53, 57, 60, 64), (50, 53, 57, 60), (52, 56, 59, 62)]  # Am7 Fmaj7 Dm7 E7
    kt = np.arange(int(0.35 * MSR)) / MSR
    kick = (np.sin(2 * np.pi * np.cumsum(50 + 110 * np.exp(-kt * 28)) / MSR) * np.exp(-kt * 7) * 0.7).astype(np.float32)
    sn = int(0.25 * MSR)
    snare = lowpass(rng.randn(sn).astype(np.float32), 4000) * np.exp(-np.arange(sn) / MSR * 16) * 0.35
    snare += (np.sin(2 * np.pi * 190 * np.arange(sn) / MSR) * np.exp(-np.arange(sn) / MSR * 30) * 0.2).astype(np.float32)
    hh = int(0.04 * MSR)
    hat = rng.randn(hh).astype(np.float32) * np.exp(-np.arange(hh) / MSR * 90) * 0.09
    hat = hat - lowpass(hat, 7000)
    b, j = 0.0, 0
    while b < total + beat:
        bar, pos = divmod(j, 4)
        chord = prog[bar % 4]
        if pos == 0:
            L = int(beat * 4 * MSR)
            lt = np.arange(L) / MSR
            ep = np.zeros(L, dtype=np.float32)
            for m in chord:  # piano eléctrico suave
                f = note_hz(m)
                ep += (np.sin(2 * np.pi * f * lt) * (0.6 + 0.4 * np.sin(2 * np.pi * 4.5 * lt)) * np.exp(-lt * 0.9) * 0.05).astype(np.float32)
            place(out, ep, b)
            bl = int(beat * 1.6 * MSR)
            blt = np.arange(bl) / MSR
            bass = np.sin(2 * np.pi * note_hz(chord[0] - 24) * blt) * np.exp(-blt * 1.5) * 0.32
            place(out, bass.astype(np.float32), b)
        if pos == 2:
            bl = int(beat * 0.9 * MSR)
            blt = np.arange(bl) / MSR
            place(out, (np.sin(2 * np.pi * note_hz(chord[0] - 24) * blt) * np.exp(-blt * 2.5) * 0.25).astype(np.float32), b + beat * 0.5)
        if pos in (0,) or (pos == 2 and j % 8 == 6):
            place(out, kick, b)
        if pos == 2 and j % 8 != 6:
            place(out, kick, b + beat * 0.75, 0.7)
        if pos in (1, 3):
            place(out, snare, b)
        for h8 in range(2):
            swing = 0.08 * beat if h8 else 0
            place(out, hat, b + h8 * beat / 2 + swing, 0.8 if h8 == 0 else 0.5)
        b += beat
        j += 1
    return out[: int(total * MSR)]


def sfx_snip():
    n = int(0.12 * MSR)
    t = np.arange(n) / MSR
    s = np.random.randn(n).astype(np.float32) * np.exp(-t * 60) * 0.4
    s += (np.sin(2 * np.pi * 3200 * t) * np.exp(-t * 50) * 0.2).astype(np.float32)
    return s - lowpass(s, 2000)


# ------------------------------------------------------------------ montaje
def main():
    if len(sys.argv) < 2:
        sys.exit("uso: python3 anuncio.py video.mp4 [--preview]")
    src_path = sys.argv[1]
    preview = "--preview" in sys.argv
    random.seed(1)
    np.random.seed(1)
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(CACHE, exist_ok=True)

    scenes = [dict(kind="shot", lines=[(c, v)], src=s, label=lb) for c, v, s, lb in SHOTS]
    scenes.append(dict(kind="end", lines=[END_LINE], tail=1.6))
    voice, words, total = build_timeline(scenes, voice="em_alex", speed=1.05, cache_dir=CACHE, scene_gap=0.35, lead_in=0.5)
    # cada plano dura lo que su frase, con un mínimo
    t = 0.0
    for sc in scenes:
        dur = sc["t1"] - sc["t0"]
        sc["dur"] = max(dur, MIN_SHOT if sc["kind"] == "shot" else END_DUR_MIN)
    # re-sincroniza la voz con la nueva duración de los planos
    shifts = []
    t = 0.0
    for sc in scenes:
        shifts.append(t - sc["t0"])
        sc["T0"], sc["T1"] = t, t + sc["dur"]
        t += sc["dur"]
    total = t
    track = np.zeros(int(total * SR) + SR, dtype=np.float32)
    for sc, sh in zip(scenes, shifts):
        a, b = int(sc["t0"] * SR), int(min(sc["t1"], sc["t0"] + sc["dur"]) * SR)
        seg = voice[a:b]
        i = int((sc["t0"] + sh) * SR)
        track[i:i + len(seg)] += seg
    voice = track[: int(total * SR)]
    words = [(w, a + shifts[lid], b + shifts[lid], lid) for w, a, b, lid in words]  # una frase por escena
    groups = caption_groups(words)

    # tramos del original: empiezan donde dice SHOTS y duran lo que el plano
    src = Source(src_path)
    last = 0.0
    for sc in scenes:
        if sc["kind"] == "shot":
            s0 = max(sc["src"][0], last)
            s0 = min(s0, src.duration - sc["dur"] - 0.05)
            sc["s0"] = max(last, s0)
            last = sc["s0"] + sc["dur"]
    print(f"duración: {total:.1f}s  ·  tramos: " + ", ".join(f"{s.get('s0', 0):.1f}" for s in scenes if s['kind'] == 'shot'))

    # audio
    music = barber_beat(total)
    sfx = np.zeros_like(music)
    for sc in scenes[1:]:
        place(sfx, sfx_whoosh(0.35, up=True), max(0, sc["T0"] - 0.25), 0.45)
        place(sfx, sfx_snip(), sc["T0"], 0.8)
    place(sfx, sfx_snip(), scenes[-1]["T0"] + 0.2, 0.8)
    place(sfx, sfx_snip(), scenes[-1]["T0"] + 0.45, 0.8)
    wav = os.path.join(CACHE, "mix.wav")
    mix_and_write(voice, music * 0.9, sfx, wav, duck=0.45)

    last_src = [None]

    def frame(ti):
        sc = next((s for s in scenes if s["T0"] <= ti < s["T1"]), scenes[-1])
        lt = ti - sc["T0"]
        if sc["kind"] == "shot":
            fi = int((sc["s0"] + lt) * FPS)
            arr = src.frame(fi)
            last_src[0] = arr
        else:
            arr = last_src[0]
        # zoom lento (ken burns) dentro de cada plano
        z = 1.0 + 0.06 * clamp(lt / max(1, sc["dur"]))
        im = Image.fromarray(arr)
        if z > 1.001:
            cw, ch = int(W / z), int(H / z)
            im = im.crop(((W - cw) // 2, (H - ch) // 2, (W - cw) // 2 + cw, (H - ch) // 2 + ch)).resize((W, H), Image.BILINEAR)
        if sc["kind"] == "end":
            im = im.filter(ImageFilter.GaussianBlur(min(18, 4 + lt * 20)))
        g = grade(np.asarray(im)) * VIG
        img = Image.fromarray(g.astype(np.uint8)).convert("RGBA")
        if sc["kind"] == "shot":
            label(img, sc["label"], lt - 0.15)
            corner_logo(img, ti)
            draw_captions(img, groups, ti, y=1330, hi=GOLD)
        else:
            end_card(img, lt, ti)
        # flash blanco breve en los cortes
        if lt < 0.08 and sc is not scenes[0]:
            img.alpha_composite(Image.new("RGBA", (W, H), (255, 255, 255, int(120 * (1 - lt / 0.08)))))
        d = ImageDraw.Draw(img)
        d.rectangle([0, H - 12, int(W * ti / total), H], fill=(*GOLD, 255))
        return img.convert("RGB")

    if preview:
        for k, sc in enumerate(scenes):
            frame(sc["T0"] + sc["dur"] * 0.7).save(os.path.join(CACHE, f"prev_{k:02d}.png"))
        src.p.kill()
        return
    # render secuencial (el lector del original avanza en orden)
    out = os.path.join(OUT, "anuncio_barberia.mp4")
    n = int(math.ceil(total * FPS))
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-i", wav, "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-maxrate", "10M", "-bufsize", "20M",
           "-pix_fmt", "yuv420p", "-profile:v", "high", "-movflags", "+faststart",
           "-af", "loudnorm=I=-14:TP=-1.5:LRA=11", "-c:a", "aac", "-b:a", "192k", "-ar", "44100", "-shortest", out]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    cover = None
    for i in range(n):
        im = frame(i / FPS)
        if cover is None and i / FPS >= scenes[-1]["T0"] + 2.2:
            cover = im
        p.stdin.write(im.tobytes())
    p.stdin.close()
    p.wait()
    assert p.returncode == 0
    src.p.kill()
    (cover or im).save(os.path.join(OUT, "anuncio_barberia_portada.png"))
    print("OK", out)


if __name__ == "__main__":
    main()
