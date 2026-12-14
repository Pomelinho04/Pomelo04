"""Exporta los guiones (con tiempos reales) a ../guiones/*.md"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import engine, video1, video2

VIS = {
 "v1": dict(hook="Ciudad en llamas bajo la luna con una horda de zombis de ojos rojos. Sello «PRIMER DÍA»; después, título y «LA HISTORIA COMPLETA» a máquina.",
            arrive="«RACCOON CITY · SEPT. 1998» a máquina sobre los edificios. Expedientes de Leon y Claire (silueta, nombre tecleado). Fachada de la comisaría R.P.D. con explosión.",
            origin="Virus G morado. Soldados con fogonazos. Jeringuilla que se vacía y un ojo gigante que se abre («MUTACIÓN»). Virus T verde y ratas de ojos rojos cruzando.",
            rpd="Comisaría con zombis. Silueta gigante con abrigo y sombrero que avanza (MR. X) con temblor. Expediente de Brian Irons con sello «CORRUPTO».",
            ada="Expediente de Ada Wong con sello «ESPÍA». Siluetas de Claire y Sherry bajo la luna; aparece un virus en Sherry y el sello «INFECTADA».",
            ending="Pasillo del laboratorio con alarma roja y «N.E.S.T.» a máquina. Vacuna azul y sello «SHERRY A SALVO». Silueta roja que se desvanece («¿SIGUE VIVA?»). Tren y explosión («AUTODESTRUCCIÓN»).",
            cta="Misil sobre la ciudad y fogonazo blanco («FIN DE RACCOON CITY»). Silueta roja de Ada, «¿Y ADA? → RESIDENT EVIL 4» y botón SÍGUEME."),
 "v2": dict(hook="Aldea con campanario y hoguera bajo la luna, silueta de Leon y sello «MISIÓN: RESCATE»; después, título.",
            spain="Expediente de Ashley con sello «DESAPARECIDA». Aldeanos de ojos rojos y tentáculos de la plaga («LA PLAGA», «OBEDECEN»).",
            cult="Encapuchados con ojos rojos y su líder en el centro. «LOS ILUMINADOS», el plan tecleado y el sello «CLASIFICADO».",
            journey="Ruta en tres paradas: aldea → castillo → isla militar. Expediente de Luis y la silueta del mercader con ojos brillantes. Leon y Ashley con tentáculos y el sello «INFECTADOS».",
            old="Expedientes de Ada (sello «VIVA») y Krauser (sello «TRAIDOR»). Dos cuchillos que chocan con un destello («DUELO A CUCHILLO»).",
            ending="Expediente de Luis con sello «FALLECIDO». Haz azul que hace desaparecer la plaga («PLAGA ELIMINADA»). Ojo gigante que estalla («ADIÓS, SADDLER»). Helicóptero, la isla explota y huida en moto de agua.",
            cta="Silueta roja de Ada con una cápsula ámbar y el sello «TRAICIÓN» («SOLO EN EL REMAKE»). Encuesta RE2 / RE4, «PRÓXIMO: RESIDENT EVIL 3» y botón SÍGUEME."),
}

def export(mod, key, title, fname):
    scenes = [dict(s) for s in mod.SCENES]
    _, _, total = engine.build_timeline(scenes, voice="em_alex", speed=1.14, cache_dir=mod.CACHE)
    L = [f"# {title}", "", f"Duración: **{total:.1f} s** · Voz: Kokoro `em_alex` (velocidad 1.14) · 1080×1920", ""]
    for i, sc in enumerate(scenes, 1):
        L += [f"## {i}. {sc['chip']}  ·  {sc['t0']:.1f}s – {sc['t1']:.1f}s", "", f"**Visual:** {VIS[key][sc['kind']]}", ""]
        for (cap, spoken), (a, b) in zip(sc["lines"], sc["line_spans"]):
            L.append(f"- `{a:5.1f}s` **VOZ:** {cap}")
        L.append("")
    L += ["---", "", "Música: original y sintetizada (dron grave, viento, latido y un piano en menor con eco). Se atenúa automáticamente cuando habla la voz. "
          "Efectos: whoosh y glitch en cada cambio de escena, tecleo de máquina de escribir en los expedientes, disparos, golpes de terror y explosiones."]
    open(os.path.join(os.path.dirname(__file__), "..", "guiones", fname), "w").write("\n".join(L) + "\n")

export(video1, "v1", "Vídeo 1: La historia de Resident Evil 2", "video1_historia_re2.md")
export(video2, "v2", "Vídeo 2: La historia de Resident Evil 4", "video2_historia_re4.md")
