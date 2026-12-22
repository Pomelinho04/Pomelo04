# Anuncio de barbería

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
