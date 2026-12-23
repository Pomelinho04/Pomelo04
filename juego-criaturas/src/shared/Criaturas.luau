-- Todas las especies. Para añadir una: copia un bloque, cambia los datos
-- y ponla en alguna zona de Config.ZONAS.
--   captura: probabilidad base (0 a 1)   ingreso: dinero por segundo a nivel 0
return {
	brasito = { nombre = "Brasito", tipo = "fuego", rareza = "Común", captura = 0.45, ingreso = 2, vida = 45, ataque = 52, defensa = 43, velocidad = 55, color = { 240, 110, 50 }, evoluciona = { a = "fogarron", nivel = 14 } },
	fogarron = { nombre = "Fogarrón", tipo = "fuego", rareza = "Rara", captura = 0.15, ingreso = 12, vida = 75, ataque = 82, defensa = 70, velocidad = 80, color = { 200, 50, 30 }, escala = 1.5 },
	gotin = { nombre = "Gotín", tipo = "agua", rareza = "Común", captura = 0.45, ingreso = 2, vida = 50, ataque = 48, defensa = 50, velocidad = 45, color = { 80, 160, 240 }, evoluciona = { a = "mareon", nivel = 14 } },
	mareon = { nombre = "Mareón", tipo = "agua", rareza = "Rara", captura = 0.15, ingreso = 12, vida = 85, ataque = 76, defensa = 80, velocidad = 65, color = { 30, 90, 190 }, escala = 1.5 },
	brotuelo = { nombre = "Brotuelo", tipo = "planta", rareza = "Común", captura = 0.5, ingreso = 2, vida = 50, ataque = 47, defensa = 50, velocidad = 48, color = { 110, 210, 90 }, evoluciona = { a = "selvarco", nivel = 14 } },
	selvarco = { nombre = "Selvarco", tipo = "planta", rareza = "Rara", captura = 0.15, ingreso = 12, vida = 82, ataque = 78, defensa = 80, velocidad = 68, color = { 40, 130, 50 }, escala = 1.5 },
	chispin = { nombre = "Chispín", tipo = "electrico", rareza = "Poco común", captura = 0.3, ingreso = 5, vida = 40, ataque = 56, defensa = 40, velocidad = 85, color = { 250, 215, 60 }, evoluciona = { a = "tronarca", nivel = 16 } },
	tronarca = { nombre = "Tronarca", tipo = "electrico", rareza = "Rara", captura = 0.12, ingreso = 18, vida = 68, ataque = 88, defensa = 62, velocidad = 105, color = { 230, 170, 20 }, escala = 1.5 },
	pedrusco = { nombre = "Pedrusco", tipo = "roca", rareza = "Poco común", captura = 0.3, ingreso = 5, vida = 55, ataque = 55, defensa = 70, velocidad = 25, color = { 150, 135, 115 }, evoluciona = { a = "montanon", nivel = 16 } },
	montanon = { nombre = "Montañón", tipo = "roca", rareza = "Rara", captura = 0.12, ingreso = 18, vida = 92, ataque = 85, defensa = 105, velocidad = 35, color = { 105, 90, 80 }, escala = 1.6 },
	umbrio = { nombre = "Umbrío", tipo = "sombra", rareza = "Épica", captura = 0.07, ingreso = 45, vida = 80, ataque = 98, defensa = 75, velocidad = 95, color = { 85, 50, 130 }, escala = 1.4 },
	auroral = { nombre = "Auroral", tipo = "luz", rareza = "Legendaria", captura = 0.03, ingreso = 150, vida = 105, ataque = 105, defensa = 95, velocidad = 100, color = { 255, 235, 250 }, escala = 1.9 },
}
