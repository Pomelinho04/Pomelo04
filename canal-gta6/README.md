# Canal GTA 6: easter eggs y cosas raras

Cuatro vídeos verticales para TikTok, listos para subir:

| # | Archivo | Duración | Tema |
|---|---------|----------|------|
| 1 | `videos/video1_portal_vice_city_2002.mp4` | 54 s | El portal secreto a la Vice City de 2002 (easter egg de Tommy Vercetti) |
| 2 | `videos/video2_3_cosas_de_noche.mp4` | 57 s | 3 cosas que nunca debes hacer de noche en GTA 6 (ovni, ascensor, La Llorona) |
| 3 | `videos/video3_conspiracion_presidente_russo.mp4` | 56 s | La conspiración secreta: la cadena de pistas de los búnkeres del presidente Russo |
| 4 | `videos/video4_4_secretos_casi_imposibles.mp4` | 63 s | 4 secretos que casi nadie ha encontrado (cuadro de Undead Nightmare, Old Goliath, gato negro de Grayson, monumento de Manifest Canyon) |

Formato: 1080×1920, 30 fps, H.264 + AAC, volumen normalizado a unos −14 LUFS (el estándar de TikTok).
Cada vídeo lleva voz en off, subtítulos animados palabra a palabra, ilustraciones animadas, música y efectos.
Cada vídeo tiene su portada sugerida en `videos/videoN_portada.png`.

Guiones completos: [`guiones/`](guiones/).

---

## Por qué estos dos temas

GTA 6 salió el **19 de noviembre de 2026** en PS5 y Xbox Series. En las dos semanas posteriores, la prensa y las webs de guías
(GameSpot, Dexerto, Sportskeeda, Game Rant, PC Gamer, Vice, The Loadout, Vandal…) han publicado guías de easter eggs a diario.
Que haya tantas guías es la mejor señal disponible de lo que la gente está buscando:

- **Tommy Vercetti / portal a Vice City**: es el secreto con más guías dedicadas («tommy vercetti easter egg», «vice city portal»,
  «substation locations»). Además engancha a dos públicos a la vez: quien juega a GTA 6 y quien echa de menos el GTA de PS2.
- **Ovni, payaso del ascensor y La Llorona**: son los tres secretos de «terror» o «cosas raras» más repetidos en las listas.
  El formato «3 cosas que nunca debes hacer…» funciona muy bien en TikTok: tiene cuenta atrás y la gente se queda hasta el número 1.

Otros temas con tirón para los próximos vídeos (están en varias listas, pero no los he verificado a fondo):
el Skunk Ape (el Bigfoot de Leonida, con una cadena de misiones del cazador Kirk), el sombrero de Arthur Morgan
en un mercadillo de Port Gellhorn, el hotel abandonado de inspiración Silent Hill y los huevos pintados en lo alto de la torre más alta de Vice City.

### Vídeos 3 y 4: secretos más difíciles de encontrar

Estos son secretos con muchas menos guías, con pasos encadenados o recién descubiertos (finales de noviembre de 2026):

- **Búnkeres del presidente Russo**: es una cadena de pistas desbloqueable desde el capítulo 3.
  Empieza en el memorial Friends of Freedom (Catalan Boulevard, Downtown), donde José Bermúdez solo aparece de día.
  Sigue en su piso de Little Cuba. El código de la puerta es la fecha de nacimiento de Russo (03/01/1917 → **010317**).
  El búnker está en Sharktooth Island, al norte de Waning Sands, y dentro hay una foto del presidente con un alien en el monte Chiliad.
  Al final llegas a una base del IAA en Mariana County con premio: pistola, rifle y tanque.
  El vídeo solo da el primer código, porque los siguientes **no coinciden entre guías** (la caja fuerte aparece como 2975 o 5297).
  El CTA «comenta búnker» aprovecha eso para pedir comentarios. Si responderás con los demás códigos, compruébalos antes en el juego.
- **Cuadro de Undead Nightmare**: el caballete con Ayauhtéotl y la máscara de jade está en un garaje abierto del edificio más al norte de Rialto Islands. Lo difundió el creador Synth Potato el 29 de noviembre.
- **Old Goliath**: es un árbol del noroeste de Ambrosia. Hay que ir con Jason y Lucia juntos y con un cuchillo, examinar las marcas y grabar un corazón «J+L», lo que sube la relación.
- **Gato negro de Grayson**: hay que encontrarlo dos veces en el pueblo y volver de noche; te guía al cementerio de mascotas al sur de Grayson, un guiño a *Pet Sematary*.
  Las guías no coinciden en el edificio donde espera el gato ni en la recompensa (una habla de un tatuaje), así que el vídeo no lo menciona.
- **Monumento a la Supremacía Leonidiana (Manifest Canyon)**: cerca del monumento el mando vibra y pita. Unos lo atribuyen al escáner WAiNK y otros creen que es un mensaje.
  Los rayos pueden incendiar el globo dorado en las tormentas nocturnas. El vídeo lo presenta como **misterio sin confirmar**, y no como algo resuelto.

### Lo que está contrastado y lo que no

Los datos de los guiones salen de guías de fans publicadas tras el lanzamiento, no de Rockstar. Por eso los guiones evitan los datos en los que esas guías no coinciden:

- **Portal**: la mayoría de guías habla de 12 subestaciones (alguna dice 13), así que el guion dice «unas doce».
  La recompensa (camisa hawaiana y moto) coincide en todas, pero el nombre de la moto varía, así que no se nombra.
- **Payaso del ascensor**: unas guías dicen de 22:00 a 2:00 y otras «después de medianoche». El guion dice solo «de noche».
- **Ovni**: hay acuerdo en el sitio (al noroeste del motel Starlet, en Kelly County), en la hora (a partir de las 2:00)
  y en el trofeo «The Truth Is Out There».
- **La Llorona**: los pasos coinciden en todas las fuentes (Lummox County, de 1:00 a 4:00, ir solo, llamarla, el llanto por la radio y el coche embrujado).

Si un parche cambia algo, el texto se edita en `tools/video1.py` o `tools/video2.py` y se vuelve a renderizar (ver más abajo).

---

## Publicación (dentro de dos días)

Hoy es jueves 3 de diciembre de 2026, así que la fecha de publicación es el **sábado 5 de diciembre**.

| Vídeo | Cuándo (hora peninsular) | Motivo |
|-------|--------------------------|--------|
| 1 — Portal Vice City | Sábado 5/12, 19:30–20:30 | Fin de semana, mucha gente jugando. Es el tema que más se busca, así que va primero para arrancar el canal |
| 2 — 3 cosas de noche | Domingo 6/12, 21:30–22:30 | El terror funciona mejor de noche. Además, dejar 24 h entre vídeos permite comparar cómo rinde cada uno |

| 3 — Conspiración Russo | Martes 8/12, 19:30–20:30 | Es el más «guía»: la gente lo guarda y comenta «búnker» |
| 4 — 4 secretos | Jueves 10/12, 19:30–20:30 | Cierra la primera semana. El misterio sin resolver genera debate en los comentarios |

Si prefieres subirlos el mismo día, deja al menos 4–6 horas entre uno y otro.
Puedes programarlos desde TikTok Studio (web) o desde la app (Publicar → Más opciones → Programar).

### Vídeo 1: texto para pegar

> El secreto más loco de GTA 6: un portal a la Vice City de 2002 🌴📼 ¿Lo has encontrado ya?
>
> #gta6 #gtavi #gta6easteregg #vicecity #easteregg #gaming

Portada: `video1_portada.png`, o elige en TikTok el fotograma del portal (segundo 1).

### Vídeo 2: texto para pegar

> 3 cosas que NUNCA debes hacer de noche en GTA 6 😨 La número 1 no me deja dormir… ¿Cuál te da más miedo?
>
> #gta6 #gtavi #gta6easteregg #terror #easteregg #gaming

Portada: `video2_portada.png` («3 COSAS…»).

### Vídeo 3: texto para pegar

> GTA 6 esconde una conspiración sobre un presidente asesinado… y acaba con un TANQUE gratis 🪖🛸 Comenta «búnker» y te paso los demás códigos.
>
> #gta6 #gtavi #gta6easteregg #gta6secrets #conspiracion #gaming

Portada: `video3_portada.png` (el expediente CLASIFICADO).

### Vídeo 4: texto para pegar

> 4 secretos de GTA 6 tan escondidos que casi nadie los ha encontrado 🔍 El último sigue SIN resolver… ¿qué crees que es?
>
> #gta6 #gtavi #gta6easteregg #misterio #easteregg #gaming

Portada: `video4_portada.png` («4 SECRETOS»).

### Checklist al subir

- [ ] Activa la etiqueta **«Contenido generado por IA»** (Más opciones). La voz es sintética y TikTok pide declararlo.
- [ ] **No añadas música de TikTok**: el vídeo ya lleva su propia música. Si añades otra, sube su volumen a 0.
- [ ] Deja **activados** los comentarios, el dueto y el stitch: los dos vídeos piden comentarios.
- [ ] Fija el primer comentario. V1: «¿Quieres el orden de las 12 subestaciones? 👇». V2: «3, 2 o 1, ¿cuál te ha dado más miedo?». V3: «Comenta BÚNKER 👇». V4: «¿Morse o escáner? Tu teoría aquí 👇».
- [ ] Contesta los comentarios durante la primera hora: es cuando más empuja el algoritmo.

### Nota sobre derechos

Todo el material visual, la música y los efectos son originales: están generados por código y no usan capturas, logos, tipografía ni música de Rockstar.
Por eso no habrá reclamaciones por derechos de autor. Nombrar el juego y comentar sus secretos es uso normal de canal temático.
Para los próximos vídeos, mezclar estas animaciones con **gameplay grabado por ti** (con la cámara de la PS5 o la Xbox) suele multiplicar la retención.

---

## Cómo regenerar o editar los vídeos

Requisitos: Python 3, ffmpeg y los paquetes `kokoro-onnx soundfile scipy pillow numpy`, además del modelo de voz Kokoro v1.0
(`kokoro-v1.0.onnx` y `voices-v1.0.bin`, de las releases de GitHub de *thewh1teagle/kokoro-onnx*).

```bash
export KOKORO_DIR=/ruta/a/la/carpeta/del/modelo
cd canal-gta6/tools
python3 video1.py            # vídeo completo → ../videos/
python3 video1.py --preview  # solo fotogramas de muestra → ../.cache/v1/
python3 video2.py
python3 video3.py
python3 video4.py
python3 guiones.py           # regenera guiones/*.md con los tiempos reales
```

- El texto de cada escena está en la lista `SCENES` de cada script. La primera cadena es la que se ve en pantalla.
  La segunda es la que lee la voz, escrita «como suena» (por ejemplo, «Ge Te A seis», «Tómi Verchéti») para que la voz española lo pronuncie bien.
- La voz es `em_alex` (Kokoro, español). Puedes cambiarla en `main()` por `em_santa` o, para una voz femenina, `ef_dora`.
- `tools/engine.py` contiene la voz, la línea de tiempo, los subtítulos, la síntesis de música y efectos y el renderizado con ffmpeg.
