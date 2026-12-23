# Caza Criaturas

Juego de Roblox: lanza orbes a las criaturas que cruzan el carril, captúralas,
gana dinero con ellas, evoluciónalas y vence a los 5 líderes.

## Jugarlo

1. Descarga `CazaCriaturas.rbxlx` y ábrelo con **Roblox Studio** (PC o Mac).
2. Pulsa **Play** (F5).

## Publicarlo

1. En Studio: *File > Publish to Roblox*.
2. En la configuración del juego, pon **8 jugadores como máximo** (hay 8 terrenos).
3. Para que se guarde la partida al probar en Studio, activa
   *Game Settings > Security > Enable Studio Access to API Services*.

## Cambiar cosas

| Quiero... | Archivo |
|---|---|
| Dificultad, precios, zonas, líderes | `src/shared/Config.luau` |
| Añadir o cambiar criaturas | `src/shared/Criaturas.luau` |
| Aspecto de las criaturas | `src/shared/Modelo.luau` |
| Reglas del combate | `src/shared/Combate.luau` |

En Studio están en *ReplicatedStorage > Shared*. Si editas los archivos de `src`,
vuelve a generar el juego con [Rojo](https://rojo.space): `rojo build -o CazaCriaturas.rbxlx`.
Los cambios hechos dentro de Studio no pasan solos a `src`.
