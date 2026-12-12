"""Exporta los guiones (con tiempos reales) a ../guiones/*.md"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import engine, video_requiem_dlc as v1, video_veronica as v2

VIS = {
 "re1": dict(hook="Expediente confidencial de O. E. SPENCER sobre un símbolo de riesgo biológico, con sello «FALLECIDO». Después cae un sello verde «¿VIVO?».",
             announce="Símbolo de riesgo biológico girando y título ECHOES OF SPENCER. Aparece un calendario: 19 MARZO 2027.",
             canine="Silueta de soldado con visión nocturna que brilla en verde, rótulo CANINE · ESCUADRÓN HOUND WOLF y barras de perfil: cautela, combate e información.",
             mission="Pantalla de transmisión de Chris que teclea «OBJETIVO: EXTRAER A SPENCER» y un pin en RACCOON CITY. Después, ciudad en ruinas con cielo rojo y un soldado solo.",
             edition="Tarjetas de la ANNIVERSARY EDITION (juego base, Deluxe Kit, Echoes of Spencer). Después, una tira de película con 3 episodios de RE FRAGMENTS.",
             cta="Encuesta «¿SPENCER ESTÁ VIVO?» y botón SÍGUEME."),
 "re2": dict(hook="Isla con prisión a contraluz, luna, reflector y relámpagos. Título RESIDENT EVIL VERONICA y sello «CONFIRMADO».",
             remake="Pantalla pixelada «2000 · DREAMCAST» → pantalla moderna «2027 · RE ENGINE».",
             date="Hojas de otoño cayendo, «OTOÑO 2027» y etiquetas de plataformas.",
             camera="Ojo tachado (teaser en 1ª persona). Después, pasillo oscuro con Claire de espaldas y linterna: «3ª PERSONA», «COMO RE2 Y RE4 REMAKE».",
             story="Silueta de Claire con sello «CAPTURADA». Caen los barrotes de la celda y asoman manos de zombi: «ISLA ROCKFORT».",
             cast="Steve apuntando con su pistola (luz azul y punto de mira). Después, Alfred con casaca larga y rifle (luz roja).",
             rumor="Mapa de la isla con un círculo que se expande, «¿ISLA SEMIABIERTA?» y sello amarillo «SIN CONFIRMAR».",
             cta="Gafas de sol con reflejo rojo, «¿VOLVERÁ WESKER?», botones SÍ/NO y SÍGUEME."),
}

def export(mod, key, title, speed, fname):
    scenes = [dict(s) for s in mod.SCENES]
    _, _, total = engine.build_timeline(scenes, voice="em_alex", speed=speed, cache_dir=mod.CACHE)
    L = [f"# {title}", "", f"Duración: **{total:.1f} s** · Voz: Kokoro `em_alex` (velocidad {speed}) · 1080×1920", ""]
    for i, sc in enumerate(scenes, 1):
        L += [f"## {i}. {sc['chip']}  ·  {sc['t0']:.1f}s – {sc['t1']:.1f}s", "", f"**Visual:** {VIS[key][sc['kind']]}", ""]
        for (cap, _), (a, b) in zip(sc["lines"], sc["line_spans"]):
            L.append(f"- `{a:5.1f}s` **VOZ:** {cap}")
        L.append("")
    L += ["---", "", "Música original sintetizada: dron grave, latido, cuerdas disonantes y caja de música. Se atenúa automáticamente cuando habla la voz. Efectos: whoosh y glitch en cada cambio de escena, y golpes y sellos en los momentos clave."]
    open(os.path.join(os.path.dirname(__file__), "..", "guiones", fname), "w").write("\n".join(L) + "\n")

export(v1, "re1", "Vídeo 1: Echoes of Spencer, el DLC de Resident Evil Requiem", 1.12, "re1_echoes_of_spencer_dlc.md")
export(v2, "re2", "Vídeo 2: Resident Evil Veronica: todo lo que enseñó Capcom", 1.12, "re2_resident_evil_veronica.md")
