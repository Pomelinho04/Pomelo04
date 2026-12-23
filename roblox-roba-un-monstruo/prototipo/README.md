# Roba un Monstruo

Captura monstruos, llévalos a tu base sin que se escapen, gana monedas y compra redes para cazar más lejos.

**¿Vas a publicarlo?** Sigue los pasos de [`PUBLICAR.md`](PUBLICAR.md).

## Probarlo

Necesitas un ordenador con Roblox Studio.

1. Descarga `RobaUnMonstruo.rbxlx` y ábrelo con Roblox Studio.
2. Pulsa **Play**. A solas ya puedes capturar en el bosque. Para robar hace falta otro jugador.
3. Para probar alarma y bate, inicia desde las opciones de prueba de Studio un servidor local con **2 a 6 jugadores**.

## Controles

| Acción | Ordenador | Móvil | Mando |
|---|---|---|---|
| Capturar, robar o vender | Mantener E | Mantener el botón | Mantener X |
| Calmar al monstruo | Pulsar la letra que salga: Q, E o Z | Tocar la letra | Cruceta: izquierda Q, derecha E, abajo Z |
| Correr, también cargando | Mantener Shift | Botón «Correr» | L3 |
| Bate | 1 y clic | Tocar el bate y la pantalla | Equipar y R2 |
| Cambiar de bate o aura | B o botón «Skins» | Botón «Skins» | — |

En móvil, los botones y las ventanas se encogen solos (`Ui.shrink`).

Entra en tu base con el monstruo para quedártelo. Con todos los huecos llenos, vende uno.

Las mejoras son **placas en el suelo de tu base**: písalas para usarlas. Brillan cuando puedes, y hay que salir y volver a pisar para repetir.

- **Red** (azul): abre la siguiente zona del mapa.
- **Hueco** (verde): sitio para otro monstruo. Con los 12 de abajo completos, cada compra añade un trozo del piso 2 y luego del 3, hasta 28.
- **Velocidad** (turquesa): 10 niveles. Cada compra suma 1 a tu velocidad, de 16 a 26. También corres y cargas más rápido.
- **Cerrojo** (naranja): cierra la base 60 s y tarda 20 s en recargar. **Quien esté dentro y no sea el dueño muere**; si llevaba un monstruo, este vuelve a su sitio.
- **Renacer** (morada): +50 % de ingresos para siempre y un premio único. Pide confirmación, porque empiezas de cero: solo conservas el pase, el índice, los bates y las auras. El primero cuesta 500.000 y cada uno sube 500.000: 1.000.000, 1.500.000...

## Precios y mejoras

Capturar un salvaje cuesta monedas; si se escapa, se devuelven. Robar es gratis. Con la base vacía, los comunes normales también.

| | Común | Poco común | Raro | Épico | Legendario | Mítico | Secreto |
|---|---|---|---|---|---|---|---|
| Normal | 20 | 120 | 600 | 3.000 | 15.000 | 80.000 | 500.000 |
| Dorado (×5) | 100 | 600 | 3.000 | 15.000 | 75.000 | 400.000 | 2.500.000 |
| Arcoíris (×10) | 200 | 1.200 | 6.000 | 30.000 | 150.000 | 800.000 | 5.000.000 |

En **⬆️ Mejorar monstruos** cada uno sube a ×2, ×5, ×10 y ×30. Cuesta 150, 600, 2.000 y 10.000 segundos de lo que da sin mejorar. La mejora va con el monstruo: si lo roban, se la llevan. Los números están en `Config > Rarities`, `Variants` y `Boosts`.

## Dorados, arcoíris e índice

Hay 17 monstruos: los siete de siempre y diez dinosaurios. Los de la misma rareza salen por igual y dan lo mismo. La lista está en `Config > Species`; su clave es lo que se guarda en la partida, así que no se cambia.

En cualquier red, **1 de cada 150** monstruos salvajes sale dorado. Da **5 veces más** monedas, se avisa a todo el servidor y se puede robar. Los dorados salen por igual entre las especies de la zona.

El **índice** guarda los que has tenido alguna vez, también los robados, y no se pierde al renacer:

- Los 17 normales: **Espada del rey dragón**, el único bate «Único legendario».
- 10 dorados distintos: **Aura dorada**.

Otras dos pestañas enseñan los arcoíris y todas las auras, con cómo se consigue cada una.

**Arcoíris:** 1 de cada 30.000 salvajes. Cambia de color sin parar y da **25 veces más**. El servidor avisa de cuál ha salido, pero no de dónde. Aun con la renovación, puede tardar decenas de horas en salir uno. Para verlos más, baja `Config > Variants > Rainbow > Odds`.

**Renovación:** cada 5 minutos se cambian todos los salvajes por otros nuevos, sin avisar. Se quedan los que alguien lleva y los dorados o arcoíris con un jugador cerca. Está en `Config > WildRefresh`.

## Tienda con Robux

| Artículo | Precio | Tipo en Roblox | Dónde va su número en `Config > Shop` |
|---|---|---|---|
| 10.000 monedas | 25 | Producto para desarrolladores | `Packs[1].ProductId` |
| 75.000 monedas | 99 | Producto para desarrolladores | `Packs[2].ProductId` |
| 500.000 monedas | 299 | Producto para desarrolladores | `Packs[3].ProductId` |
| Ingresos ×2 para siempre | 20 | Pase | `Double.GamePassId` |

Con el número a 0 sale como «Próximamente»; en Studio se entrega gratis para probar. Las monedas se confirman a Roblox solo cuando la partida está guardada, así que no se pierden ni se dan dos veces.

Con monedas se abren cajas al azar. Por eso cada caja enseña la probabilidad de cada rareza y de cada bate. En las cuentas donde Roblox restringe los premios al azar de pago no se venden monedas ni ingresos ×2, ni se pueden abrir cajas.

Al cargar, equivocarse de letra o dejar pasar el segundo sube la Furia. Si llega al 100 %, el monstruo explota, te lanza hacia atrás (no te mata) y vuelve a su sitio.

Cargando un monstruo llevas los brazos en alto y te quedas sin bate hasta soltarlo.

## Bate y modo PvP

Un golpe **quita el monstruo** a quien lo lleve, que vuelve a su sitio, y lo **tumba 3 segundos**. Al levantarse hay 3 segundos en que no se le puede volver a tumbar, salvo que agarre otro monstruo.

El botón de la derecha activa el **PvP**. Se empieza sin él. Entre dos jugadores que lo tienen activado, el bate quita vida en vez de tumbar: tres golpes matan. Si solo lo tiene uno, no hay daño. Quien lo tiene lleva ⚔️ sobre la cabeza.

Para cambiar de modo deben pasar **30 segundos** desde el último cambio y desde el último golpe de una pelea. Al aparecer hay 5 segundos de escudo, que se pierde si atacas. Los números están en `Config > Bat` y `Config > Pvp`.

## Cajas y bates

Delante de cada base hay tres cajas que se pagan con monedas del juego:

| Caja | Precio | Común | Raro | Épico | Legendario | Mítico |
|---|---|---|---|---|---|---|
| Básica | 1.000 | 75 % | 22 % | 3 % | — | — |
| Brillante | 10.000 | 25 % | 50 % | 21 % | 4 % | — |
| Legendaria | 300.000 | — | — | 45 % | 45 % | 10 % |

Salen 13 bates distintos. Si sale uno repetido, vuelve el 25 % del precio. Todos pegan igual: la rareza cambia la estela, las chispas, la luz y la onda del golpe.

## Eventos climáticos

Empieza uno cada 5 minutos, con 10 segundos de aviso. Nunca hay dos a la vez ni se repite el anterior. El tiempo que falta sale encima de las monedas. Llegan y se van poco a poco, en unos 12 segundos. **Tu base y las demás son refugio.**

| Evento | Dura | Peligro |
|---|---|---|
| Lluvia | 60 s | Ninguno |
| Tormenta eléctrica | 60 s | Hasta 80 rayos. Los rayos matan dentro del círculo marcado en el suelo |
| Lluvia de meteoritos | 60 s | Hasta 110. Matan dentro del círculo, que es más grande |
| Huracán | 60 s | También caen rayos. Te arrastra desde 65 studs. De cerca solo se escapa corriendo; tocarlo mata |
| Erupción volcánica | 60 s | Los tres volcanes lanzan hasta 320 bombas de lava por todo el mapa. Mata el impacto y también el charco, que dura 7 s |

Cada evento tiene su sonido. Están en `src/client/Sounds.luau`: para cambiar uno, basta con cambiar su número; para subirlo o bajarlo, su `Volume`.

El tiempo entre eventos está en `Config > Weather`; todo lo demás, en `Climate`.

## Noche y luna roja

Cada vuelta son 5 minutos de día y 3 de noche, igual para todo el servidor. Una de cada cuatro noches sale la **luna roja**: todos ganan **×1,5 de monedas** hasta que amanece. Se avisa al salir y se ve la cuenta atrás debajo del botón de PvP. Los números están en `Config > Day`; para verla enseguida al probar, pon `RedChance = 1` y `Start = 290` (y luego déjalos como estaban).

## Clasificaciones

A cada lado de la entrada de las bases hay un cartel con los 10 primeros de todo el juego: **más renacimientos** y **más tiempo jugado**. Se renuevan cada 2 minutos y tu nombre sale en dorado. El tiempo se cuenta desde esta versión. Necesitan el guardado activado; sin él solo salen los jugadores presentes.

## Jefes gigantes

Llega uno cada 15 minutos; el primero, a los 7 minutos y medio, para no coincidir con los eventos. Se avisa 15 segundos antes y su cuenta atrás sale junto a la del evento. Hay cuatro (Magmarex, Triceratón, Espinorrey y Rexote) y no se repite el anterior.

- Aparece en un punto al azar, persigue a quien esté cerca y nunca entra en las bases. Arriba salen su vida, la dirección y la distancia.
- Se le pega con el bate. Tiene 600 de vida más 400 por jugador, y cada golpe quita 10.
- Pisa donde estás: sal del círculo morado antes de 1,6 segundos o pierdes 40 de vida.
- Si no lo vencéis en unos 2 minutos, se marcha.
- **Premio:** 2 minutos de tus ingresos, con un mínimo de 1.000 monedas, para quien le dé al menos 5 golpes. El que más pega cobra la mitad más.

Todo está en `Config > Boss`.

## Música y primeros pasos

Suenan cinco canciones en orden al azar y otra distinta con el jefe. Bajan solas durante los eventos y se quitan con 🔊. Son de APM Music, que Roblox tiene licenciada para sus juegos. Se cambian en `src/client/Music.luau`.

Quien entra por primera vez ve una línea hasta el monstruo más cercano y luego hasta su base, y después cuatro consejos cortos. Está en `src/client/Guide.luau`.

## Jugar con amigos

Cada amigo de Roblox que esté en tu mismo servidor te da **+10 % de ingresos**, hasta +50 %. Sale junto a tus ingresos con 👥. En las pruebas locales de Studio los jugadores no son amigos de verdad, así que solo se ve con el juego publicado. Está en `Config > Friends`.

## Premios por renacer

| Renacer | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 y más |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Premio | Piruleta | Aura de chispas | Guitarra | Aura de fuego | Martillo | Aura de sombra | Sable | Aura arcoíris | Tridente | Aura suprema | Caja legendaria gratis |

## Pase de batalla

Tiene 8 niveles. Se sube capturando (+10 a +40 según la rareza), robando a otro jugador (+40 más) y renaciendo (+150). Los premios llegan solos.

**Misiones:** en la pestaña «Misiones» del pase hay 3 diarias (+50 a +90) y 3 semanales (+300 a +400). Solo dan experiencia del pase, nunca monedas. Son las mismas para todos, se cobran solas y cambian a medianoche y los lunes, en hora UTC. Renacer no las borra. Las listas están en `Missions`.

- **Gratis:** monedas, dos bates y un aura.
- **Premium:** cuatro bates y cuatro auras. Quien lo compra tarde recibe los de los niveles ya alcanzados.

Al darle a comprar en Studio sin configurar nada, se activa gratis para probarlo. Para venderlo de verdad:

1. Publica el juego.
2. En `create.roblox.com`, entra en tu juego y crea un **pase** (Pass) en el apartado de monetización. Ponlo a la venta por **80 Robux**.
3. Copia su número de identificación.
4. En Studio, abre `ReplicatedStorage > Shared > Config` y cambia `GamePassId = 0` por ese número. Vuelve a publicar.

Los premios se editan en `Prizes`. No pongas monedas ni cajas en el lado premium: a diferencia de la tienda, el pase no comprueba si la cuenta puede comprar premios al azar.

## Protección contra robos

Las bases sin dueño están vacías: solo se roba a otros jugadores.

- 🛡 **Recién robado:** 90 s de escudo.
- 🛡 **Límite:** como mucho 3 robos por sesión.
- Si atacas a otro jugador, pierdes tu 🛡.
- 🔥 **Venganza:** lo que te roban brilla en naranja 5 minutos. Recuperarlo enfada la mitad al monstruo.

## Activar el guardado

Al abrir el archivo sin publicar, el juego funciona **sin guardar** y lo avisa abajo. Para guardar:

1. Publica el juego en Roblox desde Studio (puede quedarse privado).
2. En la configuración del juego, apartado de seguridad, activa el acceso de Studio a los servicios de API.
3. Limita el servidor a **6 jugadores**: hay 6 bases, y las que no tienen dueño están vacías. Un séptimo solo puede mirar.

Se guarda cada minuto, al salir, tras cada robo entre jugadores y al comprar o renacer. Studio usa los mismos datos que el juego publicado: para empezar de cero, cambia `StoreName` en `Config`.

Si una partida no carga, el juego expulsa al jugador con un aviso en vez de dejarle jugar, para no pisar sus datos. Tras caerse un servidor, puede tardar hasta 3 minutos en dejarle volver.

## Qué mirar

En Studio, cada intento sale en la ventana **Output**, con el porcentaje de éxito:

`[Prueba] ROBO | Mitico | Furia al máximo | 7.6 s | éxito acumulado 2/3 (67 %)`

- Robos entre personas: la meta es un 35-50 % de éxito.
- Pregunta a quien lo pruebe: «¿otra vez?». Si dice que no, hay que cambiar la Furia antes de seguir.

Todos los números están en `ReplicatedStorage > Shared > Config`. Lo primero que conviene tocar: `PromptEvery`, `PromptWindow`, `Hit` y la `Fury` de cada rareza.

## Qué no incluye todavía

Ingresos sin conexión, trampas y temporadas del pase.

## Para programar

- `src/shared/MonsterArt.luau`, `PropArt.luau`, `Bats.luau`, `Auras.luau` y `MapArt.luau`: el aspecto de monstruos, bases, bates y mapa, pieza a pieza. `Bats.luau` tiene también los precios y probabilidades de las cajas. En `vistas/` hay imágenes orientativas; no son capturas de Roblox.
- `src/`: el código. El `.rbxlx` se genera con `rojo build -o RobaUnMonstruo.rbxlx`; los cambios hechos en Studio no vuelven solos a `src/`.
- `luau tests/furia.luau` y `luau tests/economia.luau`: comprueban la Furia y la economía.
