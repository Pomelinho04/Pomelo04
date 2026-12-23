# Roba un Monstruo: diseño del juego

**En una frase:** captura monstruos que dan dinero, roba los de tus rivales y que no se te escapen por el camino.

| | |
|---|---|
| Género | Simulador de colección con robo entre jugadores |
| Servidor | 2 a 6 jugadores, 6 bases (las libres están vacías) |
| Plataforma principal | Móvil (todo se juega con el pulgar y un botón) |
| Sesión prevista | 15-40 minutos |
| Lo que lo hace distinto | **La Furia:** el monstruo que llevas lucha por escapar |

## 1. Bucle de juego

1. Sales al bosque y capturas un monstruo con tu red.
2. Lo llevas a tu base mientras controlas su Furia.
3. En la base genera monedas cada segundo.
4. Mejoras la red y compras huecos para tener monstruos más raros.
5. Robas a otros jugadores y defiendes lo tuyo.
6. Renaces: empiezas de nuevo con más ingresos para siempre.

**Primeros 60 segundos.** El jugador aparece junto a un monstruo común. Una flecha le dice que lo capture, otra le lleva a su base y las monedas empiezan a subir. Sin ventanas de texto. Esa primera captura no puede fallar.

## 2. La Furia (mecánica central)

Mientras cargas un monstruo, una barra sobre su cabeza sube de 0 a 100.

- Cada 2,5 s sale una letra (Q, E o Z) cerca del centro. Tienes 1 s para pulsarla, o tocarla en móvil. Equivocarse o no llegar a tiempo es un fallo.
- Con la Furia al 100 %, el monstruo explota, te lanza hacia atrás sin matarte y vuelve a su sitio.
- **Acierto:** −20 de Furia. **Fallo:** +10.
- **Golpe de otro jugador:** lo pierdes al momento.
- **A 100 se escapa.** Si era salvaje, vuelve al bosque. Si era robado, vuelve corriendo a la base de su dueño.
- Cargando te mueves al 80 % de velocidad y no puedes golpear.

| Rareza | Furia/s salvaje | Furia/s robado | Fallos que puedes permitirte en un robo de 16 s |
|---|---|---|---|
| Común | 2 | 4 | 4 |
| Poco común | 3 | 5 | 3 |
| Raro | 4,5 | 6,5 | 3 |
| Épico | 6 | 8 | 2 |
| Legendario | 6,5 | 8,5 | 2 |
| Mítico | 8,5 | 10,5 | 1 |
| Secreto | 10 | 12 | 0 |

Los fallos permitidos salen de `prototipo/tests/furia.luau`: 16 s, reacción de 0,5 s, sin golpes y en el peor orden posible. Las bases vecinas deben quedar a unos 200 studs: a velocidad de carga (12,8 studs/s) son unos 16 s.

**Que se vea:** a partir de 70 el monstruo se hincha, se pone rojo y tiembla la cámara. Es el momento que la gente grabará.

## 3. Robo y defensa

**Robar:** entra en una base abierta, mantén pulsado 2 s sobre un monstruo y llévatelo. El dueño recibe una alarma y ve al ladrón con una línea roja. El robo cuenta al cruzar tu puerta.

**Defender:**
- **Cerrojo:** cierra la base 60 s; luego tarda 20 s en recargar. Mata a cualquiera que esté dentro y no sea el dueño.
- **Bate:** gratis para todos, pero no se puede usar mientras cargas. Un golpe quita el monstruo y tumba 3 s; después hay 3 s de gracia. Tras acertar, recarga de 3 s; fallar no la gasta.
- **PvP opcional:** entre dos que lo activan, el bate quita vida (tres golpes). Cambiar de modo exige 30 s sin cambios ni peleas.
- **Trampas:** hasta 2 en tu base; frenan al ladrón 2 s.

**Para que perder no eche a la gente:**
- Tras sufrir un robo, tu base queda protegida 90 s.
- Máximo 3 monstruos perdidos por sesión.
- **Quien ataca pierde su protección:** robar a otro jugador quita los 90 s y el límite de 3. Así nadie roba siendo intocable. Vengarse no cuenta como atacar.
- **Venganza:** durante 5 minutos, recuperar lo tuyo genera la mitad de Furia y se salta las protecciones del ladrón, pero no su cerrojo. Recuperarlo resta una pérdida y no da venganza al otro.
- Desconectado no te roban nada. Si alguien se va a mitad de un robo, el monstruo vuelve a su dueño.
- Hace falta un hueco libre para robar.

## 4. Monstruos

Todos son originales. La versión inicial lleva 20:

| Rareza | Monedas/s | Monstruos |
|---|---|---|
| Común | 1 | Mocolino, Rexito, Huevosaurio |
| Poco común | 4 | Globosapo, Triceratoncho, Cuellilargo |
| Raro | 15 | Cactusaurio, Estegochispa, Anquilomazo |
| Épico | 60 | Relampagato, Velocirrayo, Pterotrueno |
| Legendario | 250 | Krakenito, Espinorrey |
| Mítico | 1.000 | Fénix Glacial, Magmarex |
| Secreto | 5.000 | El Pomelo Ancestral |

Vender uno da 30 s de sus ingresos. El **índice** guarda los que has tenido.

## 5. Mapa

Seis bases en círculo, a 190 studs de sus vecinas. Cada red abre una zona. Pradera, Pantano, Cuevas y Volcán tienen tres copias, y toda base queda a la misma distancia de la suya. El Abismo es único y está en el centro: ahí coincide todo el servidor. Los caminos quedan sin obstáculos; el resto del decorado choca. Rodea todo una cordillera.

**Correr:** con Shift, un 50 % más rápido, también cargando (cargar sigue restando un 20 %). Un robo entre vecinos baja así de unos 16 s a unos 10 s; si resulta demasiado fácil, sube la `Fury` de las rarezas.

**Bases:** plataforma lisa con el color del jugador. Red, huecos, velocidad, cerrojo y renacer son placas del suelo que se pisan.

| Zona | Red | Precio | Común | Poco común | Raro | Épico | Legendario | Mítico | Secreto |
|---|---|---|---|---|---|---|---|---|---|
| Pradera | 1 | Gratis | 70 % | 25 % | 5 % | | | | |
| Pantano | 2 | 400 | 25 % | 50 % | 22 % | 3 % | | | |
| Cuevas | 3 | 5.000 | | 30 % | 50 % | 18 % | 2 % | | |
| Volcán | 4 | 40.000 | | | 40 % | 45 % | 14 % | 1 % | |
| Abismo | 5 | 300.000 | | | | 50 % | 42 % | 7,8 % | 0,2 % |

Un viaje completo debería durar entre 40 s (Pradera) y 90 s (Abismo).

**Clima, cada 5 minutos:** lluvia (inofensiva), tormenta eléctrica, meteoritos, huracán o erupción de los volcanes, de uno en uno y con aviso. Crece y mengua poco a poco. Los cuatro últimos matan fuera de las bases.

**Capturar cuesta monedas:** de 20 (común) a 500.000 (secreto); los dorados, ×5, y los arcoíris, ×10. Si se escapa, se devuelven. Robar es gratis, y los comunes también con la base vacía.

**Arcoíris:** 1 de cada 30.000 salvajes, con ingresos ×25. Se avisa de cuál es, no de dónde está.

**Dorados:** 1 de cada 150 salvajes en todas las redes, con ingresos ×5 y aviso al servidor. El índice premia tener los 17 normales (unas 360 capturas) y 10 dorados distintos (unas 2.200).

**Noche y luna roja (hecho):** 5 minutos de día y 3 de noche. Una de cada cuatro noches es de luna roja: ×1,5 de monedas para todos.

**Clasificaciones (hecho):** los 10 con más renacimientos y los 10 con más tiempo jugado, en carteles junto a cada base.

**Visitante de la Luna Roja, cada 10 minutos (pendiente):** durante 90 s aparece un monstruo Legendario o mejor en el centro. Solo hay uno y todo el servidor lo quiere.

## 6. Economía y renacer

Empiezas con 6 huecos y puedes llegar a 28. Precios del 7.º al 12.º: 100, 600, 4.000, 25.000, 100.000 y 300.000.

**Pisos:** del 13.º al 20.º se construye el piso 2 trozo a trozo (de 400.000 a 2 M) y del 21.º al 28.º, el piso 3 (de 3 M a 16 M).

**Mejoras:** velocidad (10 niveles desde 250). Cada nivel cuesta el triple y suma 1. Se pierde al renacer.

**Mejoras de monstruos:** ×2, ×5, ×10 y ×30, por 150, 600, 2.000 y 10.000 segundos de sus ingresos. Van con el monstruo, también si lo roban.

**Cajas de bates:** 1.000, 10.000 y 300.000 de monedas, con las probabilidades a la vista. Solo cambian aspecto y efectos, nunca la fuerza.

**Pase de batalla:** 8 niveles, gratis y premium (80 Robux). El premium solo da bates y auras fijos: ni monedas, ni cajas, ni ventajas.

**Tienda:** tres bolsas de monedas (25, 99 y 299 Robux) e ingresos ×2 (20). Se ocultan donde Roblox restringe los premios al azar de pago, porque con monedas se abren cajas.

**Renacer** cuesta 500.000 y **500.000 más** cada vez.
- Pierdes todo lo demás: monstruos, monedas, red, huecos, pisos y mejoras.
- Conservas: el pase, el índice, los bates y las auras.
- Ganas: +50 % de ingresos base por renacer (×1,5, ×2, ×2,5...).
- Cada renacer da un premio único: un bate o un aura hasta el 10, y después una caja legendaria.

### Ritmo medido en el prototipo

Un bot jugó 12 partidas sobre el código real: 70 % de viajes sin fallos en la Furia y siempre el mejor monstruo a la vista. Medianas:

| Red 2 | Red 3 | Red 4 | Red 5 | 12 huecos | Primer renacer |
|---|---|---|---|---|---|
| min 4 | min 10 | min 17 | min 24 | min 29 | min 30 |

| Renacer | 1 | 2 | 3 |
|---|---|---|---|
| Minutos desde el anterior | 30 | 31 | 26 |

Cada vuelta empieza de cero, con ingresos más altos y un precio mayor. El resultado varía mucho con la suerte (el primero fue de 28 a 36 minutos).

Las redes subieron de precio porque, con los originales (150, 1.500, 12.000 y 90.000), se llegaba a la red 5 en unos 9 minutos.

**Límites:** el bot juega solo, sin robos entre jugadores, y decide mejor que una persona nueva. Hay que reajustar con gente real.

## 7. Volver mañana

- **Ingresos sin conexión:** 25 % de lo normal, con un máximo de 4 horas.
- **Racha diaria** de 7 días; fallar un día no la reinicia.
- **Misiones (hechas):** 3 diarias y 3 semanales. Solo dan experiencia del pase, para no romper la economía.
- **Jefe gigante (hecho):** cada 15 minutos. Hay que juntarse para vencerlo y siempre hay un motivo para quedarse un rato más.
- **Amigos (hecho):** +10 % de ingresos por cada amigo en el servidor, hasta +50 %.
- **Tablas:** más robos de la semana y mayores ingresos por segundo.
- **Actualización semanal:** 1 o 2 monstruos nuevos, con cuenta atrás dentro del juego.

## 8. Dinero real

Precios orientativos.

| Producto | Tipo | Robux |
|---|---|---|
| Ingresos ×2 | Pase | 20 |
| +2 huecos | Pase | 199 |
| Bates con aspecto especial | Pase | 99 |
| Paquete inicial (monedas y adorno) | Una vez | 49 |
| Luna Roja para todo el servidor | Producto | 79 |

**Reglas:** no se venden huevos sorpresa, ruletas ni suerte. Tampoco inmunidad al robo, ni ventajas en la Furia. La Luna Roja de pago trae un monstruo **anunciado antes de comprar**, no uno al azar. Como cualquiera puede capturarlo, la compra debe avisar de que no garantiza conseguirlo.

Si algún día se añade azar pagado (directamente o con monedas compradas), habrá que mostrar las probabilidades y respetar `ArePaidRandomItemsRestricted`. Por eso el paquete inicial **no puede dar monedas que sirvan para comprar azar**.

## 9. Interfaz

- **Siempre visible:** monedas, ingresos/s, próximo objetivo y botones de skins y pase. Las mejoras no están en pantalla, sino en las placas de la base.
- **Al cargar:** solo la barra de Furia, la letra y el camino a casa.
- **Menús (izquierda):** Skins, Pase, Tienda e Índice. Encima de las monedas, el tiempo hasta el siguiente evento y el siguiente jefe. Las misiones van dentro del Pase.
- La Furia usa color, icono y vibración, para que no dependa solo del color.

## 10. Plan técnico (Luau)

```
ServerScriptService/
  DataService      guardar y cargar, con bloqueo de sesión
  MonsterService   aparición, captura y venta
  CarryService     carga y Furia
  StealService     robos, alarma y protecciones
  BaseService      huecos, cerrojo y trampas
  EconomyService   ingresos, mejoras y renacer
  EventService     Luna Roja
  ShopService      pases y productos
ReplicatedStorage/
  Config           todos los números de este documento
  Remotes
StarterPlayerScripts/
  CarryController, UIController, EffectsController
```

**Reglas para evitar trampas y duplicados:**
- El servidor decide monedas, Furia, capturas y robos. El cliente solo envía intenciones.
- Comprobar distancia, tiempo y velocidad en cada acción.
- Cada monstruo tiene un ID único y un solo dueño. El cambio de dueño ocurre al completar el robo, nunca antes.
- Las letras de Furia las genera el servidor, que valida la respuesta con margen para la latencia.

```lua
-- ReplicatedStorage/Config
return {
	Fury = { Max = 100, PromptEvery = 2.5, PromptWindow = 1, Success = -20,
		Fail = 10, Hit = 30, StolenExtra = 2, CarrySpeed = 0.8 },
	Rarities = {
		Comun      = { Income = 1,    Fury = 2 },
		PocoComun  = { Income = 4,    Fury = 3 },
		Raro       = { Income = 15,   Fury = 4.5 },
		Epico      = { Income = 60,   Fury = 6 },
		Legendario = { Income = 250,  Fury = 6.5 },
		Mitico     = { Income = 1000, Fury = 8.5 },
		Secreto    = { Income = 5000, Fury = 10 },
	},
	NetCosts = { 0, 400, 5000, 40000, 300000 },
	StartSlots = 6,
	SlotCosts = { 100, 600, 4000, 25000, 100000, 300000 },
	Rebirth = { BaseCost = 1000000, CostGrowth = 1.5, IncomeBonus = 0.5 },
	Lock = { Duration = 60, Cooldown = 120 },
	SellSeconds = 30,
}
```

## 11. Orden de construcción

1. **Prototipo:** 2 bases, cubos como monstruos, captura, Furia y robo. **No seguir hasta que cargar un cubo sea divertido.**
2. **Bucle completo:** ingresos, redes, huecos, guardado y renacer.
3. **Contenido:** mapa, 20 monstruos, sonido y tutorial.
4. **Retención y tienda:** misiones (hechas), jefes (hechos), visitante de la Luna Roja y temporadas del pase.
5. **Prueba cerrada** con 20-50 jugadores, ajuste y lanzamiento.

**Fuera de la primera versión:** intercambios, clanes, mascotas y mutaciones.

## 12. Lanzamiento y medición

**Icono:** un jugador huyendo con un monstruo rojo a punto de estallar.

**Vídeos cortos:** «Robé el Secreto y se escapó a un metro de mi base», «Me robaron y me vengué», «¿Puedes robarlo sin fallar?».

| Qué medir | Objetivo inicial propio | Si no llega |
|---|---|---|
| Completa la primera captura | 90 % | Simplificar el inicio |
| Vuelve al día siguiente | 20 % | Revisar robos sufridos y misiones |
| Sesión media | 15 min | Acelerar las redes 2 y 3 |
| Robos completados con éxito | 35-50 % | Ajustar la Furia |

Son metas de partida, no medias oficiales de Roblox.

## 13. Riesgos

| Riesgo | Respuesta |
|---|---|
| Parecer otro clon | La Furia aparece en icono, tráiler y primer minuto |
| Frustración por robos | Las protecciones de la sección 3 |
| La Furia cansa | Los comunes se enfadan más despacio y perdonan más fallos |
| Abuso entre amigos o cuentas | Límite de robos repetidos a la misma persona |
| Nombre ocupado | Buscarlo en Roblox antes de crear el icono |
