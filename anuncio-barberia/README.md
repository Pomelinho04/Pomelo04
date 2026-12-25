# Anuncio de barbería

## Versión HATABULBA (la buena): `videos/anuncio_hatabulba.mp4`

33 s, 1080×1920, 30 fps, −14 LUFS. Portada: `videos/anuncio_hatabulba_portada.png`. Script: `tools/hatabulba.py`.

| Tiempo | Clip | Contenido |
|--------|------|-----------|
| 0–3 s | **Animado: logo** | Insignia con la H y tijeras que cortan, nombre en neón con parpadeo, franja de barbero y «BARBER SHOP» |
| 3–6 s | Grabado | «NO ES SOLO UN CORTE», con zoom a la cara |
| 6–9 s | Grabado | Imagen congelada con destello y «MASAJE CAPILAR INCLUIDO» |
| 9–13 s | **Animado: servicios** | Máquina, navaja y peine en neón; etiquetas DEGRADADOS · BARBA · DISEÑOS · CEJAS a la vez que la voz |
| 13–16 s | Grabado | «CADA DETALLE CUENTA» |
| 16–19 s | Grabado | Primer plano del pelo, «SALES COMO NUEVO» |
| 19–24 s | **Animado: carta de precios** | Pizarra de neón con los servicios y precios, que entran uno a uno |
| 24–28 s | **Animado: ¿por qué nosotros?** | Tres tarjetas: CON CITA (sin esperas), MASAJE (incluido), AMBIENTE (el mejor) |
| 28–33 s | **Animado: cierre** | Logo, «RESERVA TU CITA», Instagram y horario |

Identidad propia: negro, naranja neón y rosa neón (como las luces del local) con la franja roja, blanca y azul de barbero.
Las transiciones son barridos diagonales con esa franja. El fondo de los clips animados es el propio local, desenfocado.
La música es un beat original de 94 BPM y hay efectos de tijera, zumbido de neón y blips.

**Datos que tienes que comprobar:** los precios, el horario y el Instagram (`@hatabulba`) son de ejemplo.
Cámbialos en el bloque `NEGOCIO` de `tools/hatabulba.py` (también puedes añadir teléfono y dirección) y vuelve a renderizar:

```bash
python3 hatabulba.py /ruta/al/IMG_4971.mp4            # → ../videos/anuncio_hatabulba.mp4
python3 hatabulba.py /ruta/al/IMG_4971.mp4 --preview  # fotogramas de muestra
```

---

## Primera versión (genérica): `videos/anuncio_barberia.mp4`

`videos/anuncio_barberia.mp4`: anuncio vertical de 21 s (1080×1920, 30 fps, −14 LUFS), listo para TikTok, Reels o Shorts.
La portada es `videos/anuncio_barberia_portada.png`.

## Estructura

| Tiempo | Plano (del vídeo original) | Rótulo | Voz en off |
|--------|----------------------------|--------|------------|
| 0–3 s | Plano general, empieza el masaje | ¿OTRA VEZ IGUAL? | «¿Sales de la barbería igual que entraste?» |
| 3–6 s | Manos en el pelo | ATENCIÓN PERSONALIZADA | «Aquí te cuidamos de verdad.» |
| 6–10 s | Masaje capilar | MASAJE CAPILAR | «Masaje capilar incluido.» |
| 10–13 s | Retoque junto a la oreja | CADA DETALLE CUENTA | «Cada detalle cuenta…» |
| 13–16 s | Primer plano del pelo | ACABADO PERFECTO | «…y el resultado se nota.» |
| 16–21 s | Tarjeta final sobre el último plano desenfocado | Nombre, lema, «RESERVA TU CITA», contacto | «Barbería. Tu estilo, en buenas manos. Reserva tu cita.» |

Lleva gradación de color cálida, zoom lento en cada plano, cortes con destello y efecto de tijera, y subtítulos palabra a palabra.
Los rótulos llevan la franja de barbero (rojo, blanco y azul). La música es un beat original de 92 BPM.
El audio original del móvil se ha quitado: solo suenan la voz en off, la música y los efectos.

## Personalizarlo

Cambia el bloque `MARCA` al principio de `tools/anuncio.py` (nombre, lema, contacto y dirección) y vuelve a renderizar:

```bash
export KOKORO_DIR=/ruta/al/modelo/kokoro   # kokoro-v1.0.onnx + voices-v1.0.bin
cd anuncio-barberia/tools
python3 anuncio.py /ruta/al/IMG_4971.mp4            # → ../videos/anuncio_barberia.mp4
python3 anuncio.py /ruta/al/IMG_4971.mp4 --preview  # fotogramas de muestra en ../.cache/
```

Los textos de cada plano, y el segundo del original donde empieza cada uno, están en la lista `SHOTS`.
El vídeo original no está en el repositorio.
