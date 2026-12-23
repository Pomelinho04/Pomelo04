-- Todas las especies. Para añadir una: copia un bloque, cambia los datos
-- y ponla en alguna zona de Config.ZONAS.
--   ingreso: dinero por segundo a nivel 0   (su dibujo está en Figuras.luau)
return {
	mecherito = { nombre = "Mecherito", tipo = "fuego", rareza = "Común", ingreso = 2, vida = 45, ataque = 52, defensa = 43, velocidad = 55, color = { 245, 130, 60 }, evoluciona = { a = "dragonazo", nivel = 14 } },
	dragonazo = { nombre = "Dragonazo", tipo = "fuego", rareza = "Rara", ingreso = 12, vida = 75, ataque = 82, defensa = 70, velocidad = 80, color = { 205, 65, 45 }, escala = 1.5 },
	tortugota = { nombre = "Tortugota", tipo = "agua", rareza = "Común", ingreso = 2, vida = 50, ataque = 48, defensa = 50, velocidad = 45, color = { 95, 190, 215 }, evoluciona = { a = "tortugon", nivel = 14 } },
	tortugon = { nombre = "Tortugón", tipo = "agua", rareza = "Rara", ingreso = 12, vida = 85, ataque = 76, defensa = 80, velocidad = 65, color = { 45, 105, 175 }, escala = 1.5 },
	ranacol = { nombre = "Ranacol", tipo = "planta", rareza = "Común", ingreso = 2, vida = 50, ataque = 47, defensa = 50, velocidad = 48, color = { 120, 200, 110 }, evoluciona = { a = "ranaselva", nivel = 14 } },
	ranaselva = { nombre = "Ranaselva", tipo = "planta", rareza = "Rara", ingreso = 12, vida = 82, ataque = 78, defensa = 80, velocidad = 68, color = { 55, 145, 85 }, escala = 1.5 },
	chispacho = { nombre = "Chispacho", tipo = "electrico", rareza = "Poco común", ingreso = 5, vida = 40, ataque = 56, defensa = 40, velocidad = 85, color = { 255, 205, 70 }, evoluciona = { a = "voltacho", nivel = 16 } },
	voltacho = { nombre = "Voltacho", tipo = "electrico", rareza = "Rara", ingreso = 18, vida = 68, ataque = 88, defensa = 62, velocidad = 105, color = { 240, 150, 40 }, escala = 1.5 },
	pedrolo = { nombre = "Pedrolo", tipo = "roca", rareza = "Poco común", ingreso = 5, vida = 55, ataque = 55, defensa = 70, velocidad = 25, color = { 155, 140, 120 }, evoluciona = { a = "pedrolon", nivel = 16 } },
	pedrolon = { nombre = "Pedrolón", tipo = "roca", rareza = "Rara", ingreso = 18, vida = 92, ataque = 85, defensa = 105, velocidad = 35, color = { 115, 100, 92 }, escala = 1.6 },
	fantasmon = { nombre = "Fantasmón", tipo = "sombra", rareza = "Épica", ingreso = 45, vida = 80, ataque = 98, defensa = 75, velocidad = 95, color = { 105, 65, 160 }, escala = 1.4 },
	michigalactico = { nombre = "Michigaláctico", tipo = "luz", rareza = "Legendaria", ingreso = 150, vida = 105, ataque = 105, defensa = 95, velocidad = 100, color = { 235, 225, 255 }, escala = 1.9 },
}
