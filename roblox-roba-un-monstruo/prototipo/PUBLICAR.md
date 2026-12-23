# Publicar Roba un Monstruo

Hazlo en un ordenador, con Roblox Studio y tu cuenta. Los nombres de los menús pueden cambiar un poco.

## 1. Pruébalo antes

1. Abre `RobaUnMonstruo.rbxlx` en Studio y pulsa **Play**.
2. Captura un monstruo, llévalo a tu base, compra en una placa y abre una caja.
3. Escucha la música unos minutos y espera a un evento (5 min) y a un jefe (7 min y medio).
4. Mira la ventana **Output**: no debe haber líneas rojas. Si las hay, no publiques todavía.

## 2. Súbelo en privado

1. **File > Publish to Roblox** y crea una experiencia nueva. Nombre: `Roba un Monstruo`.
2. En `create.roblox.com`, entra en tu experiencia y pon:
   - **Jugadores por servidor: 6.** Es obligatorio: solo hay 6 bases.
   - **Dispositivos:** ordenador, móvil y tableta.
   - **Icono y miniaturas:** los de la carpeta `publicar`.
3. En Studio, en los ajustes de la experiencia, apartado de seguridad, activa el acceso de Studio a los servicios de API. Así puedes probar el guardado.

## 3. Pon a la venta los artículos

En `create.roblox.com`, en monetización, crea estos cinco. Copia el número de cada uno en `ReplicatedStorage > Shared > Config`, donde ahora hay un 0:

| Artículo | Tipo | Robux | Dónde va el número |
|---|---|---|---|
| Pase premium | Pase | 80 | `Pass > GamePassId` |
| Ingresos ×2 | Pase | 20 | `Shop > Double > GamePassId` |
| 10.000 monedas | Producto para desarrolladores | 25 | `Shop > Packs`, primer `ProductId` |
| 75.000 monedas | Producto para desarrolladores | 99 | segundo `ProductId` |
| 500.000 monedas | Producto para desarrolladores | 299 | tercer `ProductId` |

Después, publica otra vez. Lo que siga con un 0 sale como «Próximamente», así que también puedes publicar sin vender nada.

## 4. Rellena el cuestionario de contenido

Roblox lo pide para poner la edad. Contesta la verdad sobre lo que hay en el juego:

- Violencia leve de dibujos animados: golpes con bates, jugadores que caen y reaparecen. No hay sangre.
- **Objetos al azar de pago: sí.** Las cajas se abren con monedas, y las monedas se venden por Robux. El juego ya enseña las probabilidades y no deja abrir cajas ni comprar monedas donde Roblox lo restringe.
- No hay apuestas, ni texto escrito por jugadores aparte del chat de Roblox.

## 5. Hazlo público

Roblox pide requisitos a la cuenta que publica: antigüedad mínima, comprobación de edad y, para llegar a los más pequeños, verificación y a veces un pago. Cambian a menudo. Lo que te falte te saldrá al intentar hacerlo público; si eres menor, hazlo con tu padre, madre o tutor.

Antes de abrirlo a todos, juega una partida de verdad con dos o más amigos. Comprueba:

- Al salir y volver a entrar, sigues teniendo tus monstruos y monedas.
- Los amigos dan el +10 %.
- Una compra pequeña llega.

## Texto para la página del juego

> 👹 ¡Captura monstruos, llévalos a tu base y defiéndelos!
>
> 🥅 Caza dinosaurios y criaturas en 5 zonas
> 😌 Cálmalos por el camino… ¡o explotan!
> 🥷 Roba los de otros jugadores y que no te pillen
> 👹 Jefe gigante cada 15 minutos
> 🌋 Volcanes, huracanes y meteoritos
> 🔴 Luna roja: monedas ×1,5
> 🏆 Clasificación mundial
> ✨ Encuentra los dorados y los rarísimos arcoíris
> 👥 Juega con amigos y gana más monedas

## Después de publicar

- Para actualizar, cambia el juego en Studio y vuelve a **Publish to Roblox**. Las partidas se conservan.
- No cambies `StoreName` ni `Stores` en `Config`: borraría el progreso o las clasificaciones de todos.
- No cambies las claves de monstruos y bates; sus nombres visibles, sí.
