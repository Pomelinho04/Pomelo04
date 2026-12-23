-- Todas las especies. Cada una vive en un solo bioma (Config.ZONAS) y tiene una sola rareza.
--   ingreso: dinero por segundo a nivel 0   (su dibujo está en Figuras.luau)
return {
	ranacol = { nombre = "Ranacol", tipo = "planta", rareza = "Común", ingreso = 2, vida = 48, ataque = 50, defensa = 47, velocidad = 50, color = { 120, 200, 110 }, escala = 1, evoluciona = { a = "ranaselva", nivel = 14 } },
	chispacho = { nombre = "Chispacho", tipo = "electrico", rareza = "Poco común", ingreso = 4, vida = 40, ataque = 56, defensa = 40, velocidad = 85, color = { 255, 205, 70 }, escala = 1, evoluciona = { a = "voltacho", nivel = 22 } },
	ranaselva = { nombre = "Ranaselva", tipo = "planta", rareza = "Raro", ingreso = 9, vida = 80, ataque = 78, defensa = 78, velocidad = 68, color = { 55, 145, 85 }, escala = 1.2 },
	voltacho = { nombre = "Voltacho", tipo = "electrico", rareza = "Épico", ingreso = 22, vida = 68, ataque = 92, defensa = 66, velocidad = 105, color = { 240, 150, 40 }, escala = 1.2 },
	ciervolux = { nombre = "Ciervolux", tipo = "luz", rareza = "Legendario", ingreso = 70, vida = 105, ataque = 105, defensa = 95, velocidad = 100, color = { 250, 225, 190 }, escala = 1.3 },
	tortugota = { nombre = "Tortugota", tipo = "agua", rareza = "Común", ingreso = 4, vida = 48, ataque = 50, defensa = 47, velocidad = 50, color = { 95, 190, 215 }, escala = 1, evoluciona = { a = "tortugon", nivel = 16 } },
	setin = { nombre = "Setín", tipo = "planta", rareza = "Poco común", ingreso = 8, vida = 48, ataque = 56, defensa = 52, velocidad = 62, color = { 235, 215, 190 }, escala = 1 },
	tortugon = { nombre = "Tortugón", tipo = "agua", rareza = "Raro", ingreso = 18, vida = 80, ataque = 78, defensa = 78, velocidad = 68, color = { 45, 105, 175 }, escala = 1.2 },
	cocodron = { nombre = "Cocodrón", tipo = "agua", rareza = "Épico", ingreso = 44, vida = 82, ataque = 94, defensa = 78, velocidad = 88, color = { 95, 140, 75 }, escala = 1.2 },
	pulpombra = { nombre = "Pulpombra", tipo = "sombra", rareza = "Legendario", ingreso = 140, vida = 105, ataque = 105, defensa = 95, velocidad = 100, color = { 90, 60, 140 }, escala = 1.3 },
	mecherito = { nombre = "Mecherito", tipo = "fuego", rareza = "Común", ingreso = 8, vida = 45, ataque = 52, defensa = 43, velocidad = 55, color = { 245, 130, 60 }, escala = 1, evoluciona = { a = "dragonazo", nivel = 24 } },
	pedrolo = { nombre = "Pedrolo", tipo = "roca", rareza = "Poco común", ingreso = 16, vida = 55, ataque = 55, defensa = 70, velocidad = 25, color = { 155, 140, 120 }, escala = 1, evoluciona = { a = "pedrolon", nivel = 20 } },
	pedrolon = { nombre = "Pedrolón", tipo = "roca", rareza = "Raro", ingreso = 36, vida = 88, ataque = 82, defensa = 100, velocidad = 35, color = { 115, 100, 92 }, escala = 1.2 },
	dragonazo = { nombre = "Dragonazo", tipo = "fuego", rareza = "Épico", ingreso = 88, vida = 82, ataque = 94, defensa = 78, velocidad = 88, color = { 205, 65, 45 }, escala = 1.2 },
	fenixardo = { nombre = "Fenixardo", tipo = "fuego", rareza = "Legendario", ingreso = 280, vida = 105, ataque = 105, defensa = 95, velocidad = 100, color = { 235, 70, 60 }, escala = 1.3 },
	pinguinieve = { nombre = "Pingüinieve", tipo = "agua", rareza = "Común", ingreso = 16, vida = 48, ataque = 50, defensa = 47, velocidad = 50, color = { 50, 65, 110 }, escala = 1 },
	lobelido = { nombre = "Lobélido", tipo = "luz", rareza = "Poco común", ingreso = 32, vida = 48, ataque = 56, defensa = 52, velocidad = 62, color = { 190, 215, 240 }, escala = 1 },
	buhoscuro = { nombre = "Búhoscuro", tipo = "sombra", rareza = "Raro", ingreso = 72, vida = 80, ataque = 78, defensa = 78, velocidad = 68, color = { 85, 70, 110 }, escala = 1.2 },
	fantasmon = { nombre = "Fantasmón", tipo = "sombra", rareza = "Épico", ingreso = 176, vida = 82, ataque = 94, defensa = 78, velocidad = 88, color = { 105, 65, 160 }, escala = 1.2 },
	michigalactico = { nombre = "Michigaláctico", tipo = "luz", rareza = "Legendario", ingreso = 560, vida = 105, ataque = 105, defensa = 95, velocidad = 100, color = { 235, 225, 255 }, escala = 1.3 },
}
