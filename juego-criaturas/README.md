# Snipea Bichos

Juego de Roblox: ponte en la línea de tiro con tu francotirador, acierta a los bichos
que cruzan el carril y quédatelos. Dan dinero, evolucionan y luchan contra 5 líderes.

Al subir a la plataforma sacas el arma y apuntas. Cada bicho que tumbas suelta un huevo
con una de 7 variantes: Normal, Grande, Muy grande, Gigante, Enorme, Gigantesco y Terraplano.

**PC:** clic para disparar; clic derecho o Q para salir de la mira.
**Móvil:** arrastra para mover la mira y pulsa DISPARAR.

## Jugarlo

1. Descarga `SnipeaBichos.rbxlx` y ábrelo con **Roblox Studio** (PC o Mac).
2. Pulsa **Play** (F5).

## Publicarlo

1. En Studio: *File > Publish to Roblox*.
2. En la configuración del juego, pon **8 jugadores como máximo** (hay 8 terrenos).
3. Para que se guarde la partida al probar en Studio, activa
   *Game Settings > Security > Enable Studio Access to API Services*.

## Cambiar cosas

| Quiero... | Archivo |
|---|---|
| Dificultad, precios, biomas, variantes del huevo, líderes | `src/shared/Config.luau` |
| Añadir o cambiar criaturas | `src/shared/Criaturas.luau` |
| Dibujo de los bichos | `src/shared/Figuras.luau` |
| Reglas del combate | `src/shared/Combate.luau` |

En Studio están en *ReplicatedStorage > Shared*. Si editas los archivos de `src`,
vuelve a generar el juego con [Rojo](https://rojo.space): `rojo build -o SnipeaBichos.rbxlx`.
Los cambios hechos dentro de Studio no pasan solos a `src`.
