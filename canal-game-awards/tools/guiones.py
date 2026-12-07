"""Exporta los guiones (con tiempos reales) a ../guiones/*.md"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import engine, video1, video2

VIS = {
 "v1": dict(hook="Silueta de una armadura mecánica cuyas luces azules se encienden («¿LO NUEVO DE FROMSOFTWARE?»). Después, trofeo dorado genérico y «5 JUEGOS».",
            spyro="Gemas de colores girando alrededor de una llama morada. «SPYRO · A REALM BEYOND» y sello verde CONFIRMADO.",
            kotor="Campo de estrellas y dos espadas de luz (roja y azul) que se encienden y se cruzan. «2021 → ???» y sello RUMOR.",
            jedi="Estrellas a toda velocidad y una espada de luz azul vertical. «¿2027?» y sello SIN CONFIRMAR.",
            witcher="Bosque nevado con dos ojos felinos dorados que parpadean. Tarjeta del teaser de Geoff Keighley (3 DIC) y respuesta de CD Projekt «[GIF de CIRI]».",
            ghost="La armadura mecánica respira con luces fantasmales. Sello rojo FILTRACIÓN, «SOULSLIKE + MECHAS», «¿FINALES 2027 / 2028?» y sello NO CONFIRMADO.",
            cta="Tabla de horarios: España 01:30 (viernes 11), México 18:30, Colombia 19:30 y Argentina 21:30. Botón «SÍGUEME +»."),
 "v2": dict(hook="Trofeo dorado genérico que flota bajo los focos. «¿YA HAY GANADOR?» y sello DATOS RAROS.",
            nominees="«JUEGO DEL AÑO · 6 NOMINADOS» y después 6 tarjetas que aparecen a la vez que la voz las nombra, cada una con un icono abstracto (cañón en espiral, ondas, atardecer con palmeras, trazo de tinta, electrocardiograma, ocarina).",
            dato1="Calendario 17 NOV (NOMINADO) → 19 NOV (A LA VENTA). Contador que sube hasta «8 NOMINACIONES».",
            dato2="Barras de probabilidad que se llenan: GTA VI 95 %, Zelda 5 % y los otros cuatro 1 %.",
            dato3="Ocarina azul con notas. «1998 → 2026», sello «5.º REMAKE NOMINADO» y sello rojo POLÉMICA.",
            dato4="Rejilla de años 2014–2025 con un check azul en cada uno; redoble y aparece 2026 con una X roja.",
            cta="«VOTA ANTES DE 03:00 · JUEVES · HORA DE ESPAÑA». Después, encuesta «¿QUIÉN GANA?» con los 6 nominados y botón SÍGUEME."),
}

def export(mod, key, title, voice, speed, fname):
    scenes = [dict(s) for s in mod.SCENES]
    _, _, total = engine.build_timeline(scenes, voice=voice, speed=speed, cache_dir=mod.CACHE)
    L = [f"# {title}", "", f"Duración: **{total:.1f} s** · Voz: Kokoro `{voice}` (velocidad {speed}) · 1080×1920", ""]
    for i, sc in enumerate(scenes, 1):
        L += [f"## {i}. {sc['chip']}  ·  {sc['t0']:.1f}s – {sc['t1']:.1f}s", "", f"**Visual:** {VIS[key][sc['kind']]}", ""]
        for (cap, spoken), (a, b) in zip(sc["lines"], sc["line_spans"]):
            L.append(f"- `{a:5.1f}s` **VOZ:** {cap}")
        L.append("")
    L += ["---", "", "Música: original y sintetizada (fanfarria de gala: cuerdas, metales y batería a " + {"v1": "116", "v2": "122"}[key] +
          " BPM). Se atenúa automáticamente cuando habla la voz. Efectos: whoosh y golpe en cada cambio de escena, brillos y redoble en las revelaciones."]
    open(os.path.join(os.path.dirname(__file__), "..", "guiones", fname), "w").write("\n".join(L) + "\n")

export(video1, "v1", "Vídeo 1: 5 juegos que se pueden anunciar en los Game Awards 2026", "em_alex", 1.16, "video1_5_anuncios.md")
export(video2, "v2", "Vídeo 2: ¿Quién gana el GOTY 2026? (4 datos raros)", "em_alex", 1.16, "video2_quien_gana_goty.md")
