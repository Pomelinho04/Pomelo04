# Canal Resident Evil: Requiem DLC y Resident Evil Veronica

Dos vídeos verticales para TikTok, listos para subir:

| # | Archivo | Duración | Tema |
|---|---------|----------|------|
| 1 | `videos/re1_echoes_of_spencer_dlc.mp4` | 53 s | **Echoes of Spencer**, el DLC de historia de Resident Evil Requiem: qué es, cuándo sale, el protagonista y la misión |
| 2 | `videos/re2_resident_evil_veronica.mp4` | 60 s | **Resident Evil Veronica**, el remake de Code: Veronica: fecha, plataformas, cámara, historia, personajes y un rumor |

Formato: 1080×1920, 30 fps, H.264 + AAC, volumen normalizado (unos −15,5 LUFS).
Cada vídeo lleva voz en off, subtítulos animados palabra a palabra, ilustraciones animadas, música de terror y efectos.
Portadas: `videos/*_portada.png`. Guiones con tiempos: [`guiones/`](guiones/).

---

## Por qué estos temas (y por qué ahora)

Los dos se anunciaron en **The Game Awards el 10 de diciembre de 2026**. Las búsquedas sobre un anuncio se disparan en los días siguientes,
y en TikTok gana quien responde primero a esas preguntas. Las más repetidas en la prensa y en los foros son estas:

- **Echoes of Spencer**: cuándo sale, quién es el protagonista (Canine) y, sobre todo, **cómo puede seguir Spencer en la historia si murió en RE5**.
  Esta última es la pregunta que más debate genera, así que es el gancho del vídeo.
- **Resident Evil Veronica**: cuándo sale, en qué plataformas, si es en primera o tercera persona (el teaser de junio era en primera persona y preocupó a muchos fans),
  quién vuelve y si volverá Wesker.

### Lo que está confirmado y lo que no

Todo lo que dicen los vídeos sale del anuncio oficial y de la prensa que lo cubrió:

- **Echoes of Spencer** sale el **19 de marzo de 2027** y la protagoniza Canine, del escuadrón Hound Wolf.
  La descripción de Capcom dice que es cauteloso, con poca experiencia en combate y que siempre lleva la última información.
  En el tráiler, Chris ordena ir a Raccoon City y extraer a Spencer. La Anniversary Edition sale el mismo día con juego, Deluxe Kit, DLC y los 3 primeros episodios de *Resident Evil Fragments*.
  *No* se ha confirmado si Spencer está vivo: el vídeo lo plantea como pregunta.
- **Resident Evil Veronica** sale en **otoño de 2027** en PS5, Xbox Series, Switch 2 y PC. Es totalmente en tercera persona (lo confirmó el productor Yoshiaki Hirabayashi) y lo hace el equipo de los remakes de RE2 y RE4.
  Steve Burnside y Alfred Ashford salen en el tráiler.
- **Rumor**: que la isla sea semiabierta y más grande que el mapa de Requiem es una filtración, no un anuncio. El vídeo lo marca como «SIN CONFIRMAR».
- No hay precio oficial de Veronica, así que no se menciona.

---

## Publicación (en 1–2 días)

| Vídeo | Cuándo (hora peninsular) | Motivo |
|-------|--------------------------|--------|
| 2 — Resident Evil Veronica | **Domingo 13/12**, 20:00–21:00 | Es el anuncio más esperado (el remake más pedido) y va primero para arrancar el canal con fuerza |
| 1 — Echoes of Spencer | **Lunes 14/12**, 20:00–21:00 | El debate sobre Spencer sigue vivo esa semana |

Puedes programarlos en TikTok Studio (web) o desde la app (Publicar → Más opciones → Programar).

### Resident Evil Veronica: texto para pegar

> Resident Evil Veronica ya tiene ventana de lanzamiento 🧟‍♀️🏝️ Todo lo que enseñó Capcom en The Game Awards. ¿Volverá Wesker?
>
> #residentevil #residentevilveronica #codeveronica #capcom #survivalhorror #gaming

Primer comentario para fijar: «¿Wesker sí o no? 🕶️👇»

### Echoes of Spencer: texto para pegar

> Spencer murió en RE5… ¿entonces por qué Chris va a buscarlo? 🧬 Todo sobre Echoes of Spencer, el DLC de Resident Evil Requiem.
>
> #residentevil #residentevilrequiem #re9 #echoesofspencer #capcom #gaming

Primer comentario para fijar: «¿Vivo, trampa o muerto? Tu teoría 👇»

### Checklist al subir

- [ ] Activa la etiqueta **«Contenido generado por IA»**, porque la voz es sintética.
- [ ] No añadas música de TikTok: el vídeo ya lleva su propia banda sonora.
- [ ] Deja activados los comentarios, el dueto y el stitch: los dos vídeos terminan con una pregunta para el público.
- [ ] Responde a los comentarios durante la primera hora.
- [ ] **Spoilers**: los vídeos no destripan la historia de Requiem. Si los comentarios lo hacen, puedes fijar un aviso.

### Derechos

Todo el material visual, la música y los efectos están generados por código. No hay capturas, logos, tipografías, personajes modelados ni música de Capcom:
los personajes salen como siluetas genéricas, y el símbolo de riesgo biológico es un símbolo universal de dominio público.
Para los siguientes vídeos, si añades **clips cortos de los tráileres oficiales** (unos segundos, comentados) suele subir la retención, pero eso ya entra en tu criterio sobre el uso de material de terceros.

---

## Cómo regenerar o editar

Requisitos: Python 3, ffmpeg, `kokoro-onnx soundfile scipy pillow numpy` y el modelo Kokoro v1.0 (`kokoro-v1.0.onnx` y `voices-v1.0.bin`).

```bash
export KOKORO_DIR=/ruta/al/modelo
cd canal-resident-evil/tools
python3 video_veronica.py --preview   # fotogramas de muestra → ../.cache/re2/
python3 video_veronica.py             # vídeo completo → ../videos/
python3 video_requiem_dlc.py
python3 guiones.py                    # regenera guiones/*.md
```

El texto está en la lista `SCENES` de cada script. La primera cadena es la que se ve en pantalla y la segunda la que lee la voz,
escrita «como suena» (por ejemplo, «Résident Ívil», «Cler Rédfild») para que la voz española lo pronuncie bien.
La estética común (riesgo biológico, siluetas, música, montaje) está en `tools/re_common.py`. El motor de voz, subtítulos y render está en `tools/engine.py`.
