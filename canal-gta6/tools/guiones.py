"""Exporta los guiones (con tiempos reales) a ../guiones/*.md"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import engine, video1, video2, video3, video4

VIS = {
 "v1": dict(hook="Portal neón girando sobre un horizonte synthwave. Título «PORTAL SECRETO» con glitch.",
            tower="Torre de radio a contraluz frente a un sol retro y palmeras. Luz roja que parpadea y, al activar la corriente, rayos cian.",
            substations="Cuadrícula de 12 subestaciones que se encienden una a una, con contador 00/12 y un «blip» por cada una.",
            letters="Muro de ladrillo con letras azules de neón que aparecen una a una: LIFE IS PASSING ME BY.",
            crt="Tele CRT antigua que teclea el truco LIFEISPASSINGMEBY, «TRUCO ACTIVADO» y un reloj acelerado x60.",
            clock="Silueta de central eléctrica con luna. Botones del 1 al 12 que se pulsan en orden y reloj de 19:00 a 06:00.",
            ps2="El portal crece hasta llenar la pantalla, destello blanco y aparece un club neón pixelado (efecto PS2).",
            reward="Rayos dorados. Camisa hawaiana que aparece con rebote y después una moto de neón que entra deslizando.",
            cta="Portal pequeño, «¿LO HAS ENCONTRADO?» y botón «SÍGUEME +» que late."),
 "v3": dict(hook="Carpeta de expediente «J. S. RUSSO» con sello rojo CLASIFICADO que cae; después entra un tanque.",
            memorial="Muro del memorial con nombres grabados y «JOE S. RUSSO» resaltado, sol de día. Hombre sentado y bocadillo «¿QUÉ PASÓ DE VERDAD?».",
            apartment="Edificio salmón con banderas cubanas (LITTLE CUBA). Después, tres tarjetas de pistas: PLANOS, FOTO (21·11·1965) y CINTA.",
            code="Cinta de casete girando y «NACIÓ: 03·01·1917». Teclado numérico que teclea 010317 con un pitido por tecla y sello verde ACCESO.",
            island="Mapa marino: un barco va de Waning Sands a Sharktooth Island. Después, polaroid del presidente dándole la mano a un alien con «CHILIAD».",
            reward="Bosque con foco de búsqueda («BASE SECRETA»). Aparecen una pistola, un rifle y el tanque, con «PARA SIEMPRE».",
            cta="Expediente con sello «DESDE EL CAP. 3», «COMENTA «BÚNKER»» y botón SÍGUEME."),
 "v4": dict(hook="Radar que barre un mapa con puntos y una lupa. «4 SECRETOS», «EL ÚLTIMO: SIN RESOLVER».",
            painting="Garaje con la persiana medio subida. Entra un caballete con el cuadro y la máscara de jade verde brilla.",
            tree="Roble gigante con musgo (OLD GOLIATH). Cuchillo y lupa sobre las marcas; se graba un corazón J+L y sube la barra RELACIÓN.",
            cat="Pueblo de noche con un gato negro («x2»). El gato camina hacia el bosque bajo la luna y aparecen lápidas con huellas.",
            monument="Cañón rojo con columna, globo dorado agrietado y caballo. Puntos y rayas de morse y un mando que vibra. Tormenta: rayo y globo en llamas. «SIN CONFIRMAR».",
            cta="Encuesta «¿CUÁL CONOCÍAS?» con los 4 secretos y botón SÍGUEME."),
 "v2": dict(hook="Luna llena tras un bosque, niebla, grano y parpadeo. «3 COSAS» en grande, golpe de terror.",
            ufo="Reloj 02:0x y KELLY COUNTY. Después, coche abandonado con las puertas abiertas y los faros hacia el bosque. Al final, ovni con haz verde y tarjeta «Trofeo desbloqueado».",
            elevator="Pasillo con dos ascensores. Cartel amarillo FUERA DE SERVICIO en el de la izquierda. El de la derecha se abre lleno de globos rojos; brillan dos ojos y destello rojo.",
            llorona="Vista desde el coche por una carretera de noche. Reloj de 01:00 a 04:00. Los faros fallan, aparece una figura pálida gateando, la radio muestra una onda de llanto y sale «COCHE EMBRUJADO».",
            cta="Encuesta «¿CUÁL TE DA MÁS MIEDO?» (3 ovni, 2 ascensor, 1 Llorona) y botón «SÍGUEME +»."),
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
    L += ["---", "", "Música: original y sintetizada (" + {"v1": "synthwave a 100 BPM", "v2": "dron de terror con latido y viento", "v3": "pulso de thriller con bajo ostinato y tic-tac", "v4": "caja de música de misterio con pad y bajo"}[key] +
          "). Se atenúa automáticamente cuando habla la voz. Efectos: whoosh y glitch en cada cambio de escena, y golpes de impacto en los sustos."]
    open(os.path.join(os.path.dirname(__file__), "..", "guiones", fname), "w").write("\n".join(L) + "\n")

export(video1, "v1", "Vídeo 1: El portal secreto a la Vice City de 2002", "em_alex", 1.12, "video1_portal_vice_city.md")
export(video2, "v2", "Vídeo 2: 3 cosas que NUNCA debes hacer de noche en GTA 6", "em_alex", 1.06, "video2_3_cosas_de_noche.md")
export(video3, "v3", "Vídeo 3: La conspiración secreta de GTA 6 (búnkeres del presidente Russo)", "em_alex", 1.12, "video3_conspiracion_russo.md")
export(video4, "v4", "Vídeo 4: 4 secretos de GTA 6 que casi nadie ha encontrado", "em_alex", 1.14, "video4_4_secretos_casi_imposibles.md")
