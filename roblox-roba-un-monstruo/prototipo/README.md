# Prototipo de Roba un Monstruo

Sirve para responder una sola pregunta: **¿es divertido cargar un cubo que se quiere escapar?**

## Probarlo

Necesitas un ordenador con Roblox Studio.

1. Descarga `RobaUnMonstruo.rbxlx` y ábrelo con Roblox Studio.
2. Pulsa **Play**. A solas ya puedes capturar en el bosque y robar en la base de práctica.
3. Para probar alarma y bate, inicia desde las opciones de prueba de Studio un servidor local con **2 jugadores**.

## Controles

| Acción | Ordenador | Móvil | Mando |
|---|---|---|---|
| Capturar, robar o soltar | Mantener E | Mantener el botón | Mantener X |
| Responder a la flecha | Q izquierda, E derecha | Botones grandes | L1 / R1 |
| Bate | 1 y clic | Tocar el bate y la pantalla | Equipar y R2 |

Entra en tu base con el monstruo para quedártelo. Con los 6 huecos llenos, suelta uno.

## Qué mirar

Cada intento sale en la ventana **Output**, con el porcentaje de éxito:

`[Prueba] ROBO | Mitico | Furia al máximo | 7.6 s | éxito acumulado 2/3 (67 %)`

- Robos entre personas: la meta es un 35-50 % de éxito.
- Pregunta a quien lo pruebe: «¿otra vez?». Si dice que no, hay que cambiar la Furia antes de seguir.

Todos los números están en `ReplicatedStorage > Shared > Config`. Lo primero que conviene tocar: `PromptEvery`, `PromptWindow`, `Hit` y la `Fury` de cada rareza.

## Qué no incluye todavía

Monedas, redes, guardado, cerrojo, trampas, protecciones, tienda y sonido. Es solo para 2 jugadores.

## Para programar

- `src/`: el código. El `.rbxlx` se genera con `rojo build -o RobaUnMonstruo.rbxlx`; los cambios hechos en Studio no vuelven solos a `src/`.
- `luau tests/furia.luau`: comprueba las reglas de la Furia.
