"""Motor de montaje para vídeos verticales (TikTok 1080x1920).

Flujo: guion (escenas -> frases) -> voz (Kokoro TTS local) -> línea de tiempo
-> música y efectos sintetizados -> fotogramas dibujados con PIL/numpy -> ffmpeg.
Todo el material visual y sonoro se genera aquí: no se usa ningún recurso de Rockstar.
"""
import hashlib
import math
import os
import random
import subprocess
import sys
from multiprocessing import Pool

import numpy as np
import soundfile as sf
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1080, 1920
FPS = 30
SR = 24000          # frecuencia de la voz (Kokoro)
MSR = 44100         # frecuencia del máster de audio

VOICE_DIR = os.environ.get(
    "KOKORO_DIR",
    "/tmp/claude-0/-home-user-Pomelo04/c8a11276-53fb-5776-b4ae-74c44958d6a0/scratchpad/voices",
)

INTER = "/usr/share/fonts/opentype/inter/"
MONO = "/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-ExtraBold.ttf"
_font_cache = {}


def font(size, weight="Black", display=True, path=None):
    size = max(1, int(size))
    key = (size, weight, display, path)
    if key not in _font_cache:
        p = path or f"{INTER}{'InterDisplay' if display else 'Inter'}-{weight}.otf"
        _font_cache[key] = ImageFont.truetype(p, size)
    return _font_cache[key]


def mono(size):
    return font(size, path=MONO)


# ---------------------------------------------------------------- easing
def clamp(x, a=0.0, b=1.0):
    return max(a, min(b, x))


def ease_out(x):
    x = clamp(x)
    return 1 - (1 - x) ** 3


def ease_in_out(x):
    x = clamp(x)
    return 3 * x * x - 2 * x * x * x


def ease_back(x):
    x = clamp(x)
    c1, c3 = 1.70158, 2.70158
    return 1 + c3 * (x - 1) ** 3 + c1 * (x - 1) ** 2


def lerp(a, b, t):
    return a + (b - a) * t


# ---------------------------------------------------------------- voz
_kokoro = None


def tts(text, voice, speed):
    global _kokoro
    if _kokoro is None:
        from kokoro_onnx import Kokoro
        _kokoro = Kokoro(f"{VOICE_DIR}/kokoro-v1.0.onnx", f"{VOICE_DIR}/voices-v1.0.bin")
    samples, sr = _kokoro.create(text, voice=voice, speed=speed, lang="es")
    assert sr == SR
    samples = np.asarray(samples, dtype=np.float32)
    # recorta silencios de los extremos
    env = np.abs(samples) > 0.01
    idx = np.where(env)[0]
    if len(idx):
        a = max(0, idx[0] - int(0.02 * SR))
        b = min(len(samples), idx[-1] + int(0.06 * SR))
        samples = samples[a:b]
    return samples


def _weight(word):
    vowels = sum(ch in "aeiouáéíóúüAEIOUÁÉÍÓÚ" for ch in word)
    w = max(1, vowels) + 0.25 * len(word) / 3
    if word.endswith((",", ";", ":")):
        w += 1.6
    if word.endswith((".", "?", "!", "…")):
        w += 1.0
    return w


def build_timeline(scenes, voice, speed, cache_dir, gap=0.12, scene_gap=0.28, lead_in=0.35):
    """Sintetiza cada frase, calcula tiempos de escena y de cada palabra.

    scenes: lista de dicts {"kind":..., "lines":[(caption, tts_text), ...], ...}
    Devuelve (voice_track float32 @SR, scenes con 't0','t1', words [(word,t0,t1,line_id)])
    """
    os.makedirs(cache_dir, exist_ok=True)
    t = lead_in
    chunks = []
    words = []
    line_id = 0
    for si, sc in enumerate(scenes):
        sc["t0"] = t if si else 0.0
        sc["line_spans"] = []
        for caption, spoken in sc["lines"]:
            fn = os.path.join(cache_dir, hashlib.md5(f"{spoken}|{voice}|{speed}".encode()).hexdigest()[:16] + ".wav")
            if os.path.exists(fn):
                a, _ = sf.read(fn, dtype="float32")
            else:
                a = tts(spoken, voice, speed)
                sf.write(fn, a, SR)
            dur = len(a) / SR
            chunks.append((t, a))
            cw = caption.split()
            ws = [_weight(w) for w in cw]
            tot = sum(ws)
            acc = t
            for w, wt in zip(cw, ws):
                d = dur * wt / tot
                words.append((w, acc, acc + d, line_id))
                acc += d
            sc["line_spans"].append((t, t + dur))
            line_id += 1
            t += dur + gap
        t += scene_gap
        sc["t1"] = t
    total = t + sc.get("tail", 0.6)
    scenes[-1]["t1"] = total
    track = np.zeros(int(total * SR) + SR, dtype=np.float32)
    for t0, a in chunks:
        i = int(t0 * SR)
        track[i:i + len(a)] += a
    return track[: int(total * SR)], words, total


# ---------------------------------------------------------------- síntesis de audio
def _t(n):
    return np.arange(n) / MSR


def osc_saw(freq, n, detune=0.0):
    ph = (np.cumsum(np.full(n, freq * (1 + detune))) / MSR) % 1.0
    return 2 * ph - 1


def lowpass(x, cutoff):
    # filtro de un polo, suficiente para ablandar sierras y ruido
    a = math.exp(-2 * math.pi * cutoff / MSR)
    from scipy.signal import lfilter  # noqa
    return lfilter([1 - a], [1, -a], x).astype(np.float32)


def adsr(n, a=0.01, d=0.1, s=0.7, r=0.1):
    env = np.full(n, s, dtype=np.float32)
    na, nd, nr = int(a * MSR), int(d * MSR), int(r * MSR)
    na = min(na, n)
    env[:na] = np.linspace(0, 1, na)
    e = min(n, na + nd)
    env[na:e] = np.linspace(1, s, e - na)
    if nr and n > nr:
        env[-nr:] *= np.linspace(1, 0, nr)
    return env


def note_hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def sfx_whoosh(dur=0.45, up=True):
    n = int(dur * MSR)
    noise = np.random.randn(n).astype(np.float32)
    out = np.zeros(n, dtype=np.float32)
    # barrido de filtro por bloques
    blocks = 24
    for b in range(blocks):
        s, e = b * n // blocks, (b + 1) * n // blocks
        f = (b / blocks) if up else (1 - b / blocks)
        out[s:e] = lowpass(noise[s:e], 300 + 5000 * f)
    env = np.sin(np.linspace(0, math.pi, n)) ** 2
    return out * env * 0.5


def sfx_boom(dur=1.4):
    n = int(dur * MSR)
    t = _t(n)
    f = 90 * np.exp(-t * 6) + 38
    ph = 2 * np.pi * np.cumsum(f) / MSR
    s = np.sin(ph) * np.exp(-t * 2.6)
    s += lowpass(np.random.randn(n).astype(np.float32), 400) * np.exp(-t * 9) * 0.8
    return (s * 0.9).astype(np.float32)


def sfx_glitch(dur=0.18):
    n = int(dur * MSR)
    s = np.sign(np.sin(2 * np.pi * np.cumsum(np.random.choice([220, 440, 880, 1760], n)) / MSR))
    s *= (np.random.rand(n) > 0.3)
    return (s * 0.18 * np.linspace(1, 0.2, n)).astype(np.float32)


def sfx_blip(freq=1200, dur=0.08):
    n = int(dur * MSR)
    t = _t(n)
    return (np.sin(2 * np.pi * freq * t) * np.exp(-t * 40) * 0.35).astype(np.float32)


def sfx_riser(dur=1.5):
    n = int(dur * MSR)
    t = _t(n)
    f = 200 * (6 ** (t / dur))
    s = np.sin(2 * np.pi * np.cumsum(f) / MSR) * 0.25
    s += lowpass(np.random.randn(n).astype(np.float32), 3000) * 0.25
    return (s * (t / dur) ** 2).astype(np.float32)


def sfx_sting(dur=1.6):
    """golpe de terror: cluster disonante de cuerdas + impacto"""
    n = int(dur * MSR)
    t = _t(n)
    s = np.zeros(n, dtype=np.float32)
    for m in (76, 77, 82, 83, 88):
        f = note_hz(m)
        s += osc_saw(f, n, detune=random.uniform(-0.004, 0.004)) * 0.12
    s = lowpass(s, 4000) * np.exp(-t * 1.6)
    return (s + sfx_boom(dur) * 0.8).astype(np.float32)


def place(track, clip, t0, gain=1.0):
    i = int(t0 * MSR)
    if i >= len(track):
        return
    e = min(len(track), i + len(clip))
    track[i:e] += clip[: e - i] * gain


def resample(x, sr_from, sr_to):
    from scipy.signal import resample_poly
    g = math.gcd(sr_from, sr_to)
    return resample_poly(x, sr_to // g, sr_from // g).astype(np.float32)


def mix_and_write(voice24, music, sfx, out_wav, duck=0.35):
    v = resample(voice24, SR, MSR)
    n = max(len(v), len(music), len(sfx))
    pad = lambda x: np.pad(x, (0, n - len(x)))
    v, music, sfx = pad(v), pad(music), pad(sfx)
    # ducking: baja la música mientras habla la voz
    env = np.abs(v)
    k = int(0.25 * MSR)
    env = np.convolve(env, np.ones(k) / k, mode="same")
    talking = np.clip(env * 25, 0, 1)
    mgain = 1 - (1 - duck) * talking
    mix = v * 1.0 + music * mgain + sfx
    mix /= max(1e-6, np.max(np.abs(mix))) / 0.95
    stereo = np.stack([mix, mix], axis=1)
    sf.write(out_wav, stereo, MSR, subtype="PCM_16")


# ---------------------------------------------------------------- dibujo
def rgba(c, a=255):
    if isinstance(c, str):
        c = c.lstrip("#")
        c = tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
    return (c[0], c[1], c[2], a)


def vgradient(w, h, stops):
    """stops: [(pos, (r,g,b)), ...] -> array HxWx3 uint8"""
    ys = np.linspace(0, 1, h)
    out = np.zeros((h, 3), dtype=np.float32)
    for ch in range(3):
        out[:, ch] = np.interp(ys, [p for p, _ in stops], [c[ch] for _, c in stops])
    return np.repeat(out[:, None, :], w, axis=1).astype(np.uint8)


def glow_text(img, xy, text, fnt, fill, glow=None, glow_radius=18, anchor="mm", stroke=0, stroke_fill=(0, 0, 0)):
    """texto con halo de neón sobre una imagen RGBA"""
    if glow:
        layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        d.text(xy, text, font=fnt, fill=rgba(glow), anchor=anchor, stroke_width=stroke + 6, stroke_fill=rgba(glow))
        layer = layer.filter(ImageFilter.GaussianBlur(glow_radius))
        img.alpha_composite(layer)
        img.alpha_composite(layer)
    d = ImageDraw.Draw(img)
    d.text(xy, text, font=fnt, fill=rgba(fill) if not (isinstance(fill, tuple) and len(fill) == 4) else fill,
           anchor=anchor, stroke_width=stroke, stroke_fill=rgba(stroke_fill))


def fit_font(text, max_w, start, weight="Black", min_size=40):
    s = start
    while s > min_size:
        f = font(s, weight)
        if f.getlength(text) <= max_w:
            return f
        s -= 4
    return font(min_size, weight)


def neon_glow_layer(layer, radius=16, strength=2):
    g = layer.filter(ImageFilter.GaussianBlur(radius))
    out = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    for _ in range(strength):
        out.alpha_composite(g)
    out.alpha_composite(layer)
    return out


def rgb_split(arr, amount):
    if amount <= 0:
        return arr
    out = arr.copy()
    out[:, :, 0] = np.roll(arr[:, :, 0], amount, axis=1)
    out[:, :, 2] = np.roll(arr[:, :, 2], -amount, axis=1)
    return out


def scanlines(arr, strength=0.12):
    arr = arr.astype(np.float32)
    arr[::3] *= (1 - strength)
    return arr


def vignette_mask(strength=0.55):
    ys, xs = np.mgrid[0:H, 0:W]
    d = np.sqrt(((xs - W / 2) / (W * 0.75)) ** 2 + ((ys - H / 2) / (H * 0.7)) ** 2)
    return np.clip(1 - strength * d ** 2.2, 0, 1).astype(np.float32)[:, :, None]


# ---------------------------------------------------------------- subtítulos
def caption_groups(words, max_words=4, max_chars=20):
    """agrupa palabras en bloques cortos estilo TikTok (sin cruzar frases)"""
    groups, cur = [], []
    for w in words:
        if cur and (cur[-1][3] != w[3] or len(cur) >= max_words
                    or sum(len(x[0]) + 1 for x in cur) + len(w[0]) > max_chars
                    or cur[-1][0][-1] in ",.?!:"):
            groups.append(cur)
            cur = []
        cur.append(w)
    if cur:
        groups.append(cur)
    return groups


def draw_captions(img, groups, t, y=1290, hi=(255, 226, 60), base=(255, 255, 255)):
    g = None
    for i, grp in enumerate(groups):
        end = groups[i + 1][0][1] if i + 1 < len(groups) and groups[i + 1][0][3] == grp[0][3] else grp[-1][2] + 0.25
        if grp[0][1] - 0.02 <= t < end:
            g = grp
            break
    if not g:
        return
    f = font(92, "Black")
    texts = [w[0].upper() for w in g]
    space = f.getlength(" ")
    widths = [f.getlength(s) for s in texts]
    total = sum(widths) + space * (len(texts) - 1)
    scale = min(1.0, 860 / total)
    if scale < 1.0:
        f = font(int(92 * scale), "Black")
        space = f.getlength(" ")
        widths = [f.getlength(s) for s in texts]
        total = sum(widths) + space * (len(texts) - 1)
    pop = ease_back((t - g[0][1]) / 0.14)
    d = ImageDraw.Draw(img)
    x = W / 2 - total / 2
    for s, wdt, w in zip(texts, widths, g):
        active = w[1] <= t < w[2] + 0.05
        col = hi if active else base
        yy = y - (8 * (1 - pop))
        d.text((x, yy), s, font=f, fill=rgba(col), anchor="lm", stroke_width=9, stroke_fill=(0, 0, 0, 255))
        x += wdt + space


# ---------------------------------------------------------------- render
_CTX = {}


def _render_one(i):
    fn = _CTX["frame_fn"]
    img = fn(i / FPS)
    if img.mode != "RGB":
        img = img.convert("RGB")
    return img.tobytes()


def render_video(frame_fn, total, audio_wav, out_mp4, workers=4):
    n = int(math.ceil(total * FPS))
    _CTX["frame_fn"] = frame_fn
    cmd = [
        "ffmpeg", "-y", "-loglevel", "error",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
        "-i", audio_wav,
        "-c:v", "libx264", "-preset", "medium", "-crf", "19", "-maxrate", "7M", "-bufsize", "14M", "-pix_fmt", "yuv420p",
        "-profile:v", "high", "-movflags", "+faststart",
        "-af", "loudnorm=I=-14:TP=-1.5:LRA=11",
        "-c:a", "aac", "-b:a", "192k", "-ar", "44100",
        "-shortest", out_mp4,
    ]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    with Pool(workers) as pool:
        for k, buf in enumerate(pool.imap(_render_one, range(n), chunksize=4)):
            p.stdin.write(buf)
            if k % 150 == 0:
                print(f"  frame {k}/{n}", file=sys.stderr, flush=True)
    p.stdin.close()
    p.wait()
    assert p.returncode == 0, "ffmpeg falló"
