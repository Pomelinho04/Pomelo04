-- Números del juego. Cambia aquí la dificultad sin tocar el resto del código.
local Config = {}

Config.DINERO_INICIAL = 50
Config.MAX_CRIATURAS = 150
Config.TAM_EQUIPO = 3
Config.HUECOS_TERRENO = 8 -- las que más dinero dan se colocan solas en tu terreno
Config.INICIALES = { "mecherito", "tortugota", "ranacol" }

Config.ALCANCE_INICIAL = 60
Config.ALCANCE_MAX = 260
Config.ESPERA_DISPARO = 1 -- segundos entre disparos
Config.FONDO_LINEA = 11 -- fondo de la plataforma de tiro
Config.MEDIO_ANCHO_LINEA = 50
Config.TIEMPO_ANIMACION = 0.9 -- segundos en sacar el arma y apuntar
Config.ZOOM = 18 -- campo de visión de la mira: menos = más aumento
-- Vida de los bichos en el carril. Cada disparo quita 1 + nivel del rifle.
Config.VIDA_RAREZA = { ["Común"] = 1, ["Poco común"] = 3, ["Raro"] = 6, ["Épico"] = 10, ["Legendario"] = 18 }
Config.ESPERA_ENTRENAR = 0.35
Config.ESPERA_TURNO = 0.4

Config.ANCHO_CARRIL = 80
Config.MAX_POR_ZONA = 7
Config.VIDA_CRIATURA = 45 -- segundos antes de marcharse

-- Frecuencia con la que aparece cada rareza en el carril
Config.PESO_RAREZA = { ["Común"] = 50, ["Poco común"] = 26, ["Raro"] = 14, ["Épico"] = 6, ["Legendario"] = 1.5 }
Config.RAREZAS = { "Común", "Poco común", "Raro", "Épico", "Legendario" }

-- Lo que puede salir del huevo, de más fácil a más difícil.
-- peso: probabilidad en %   mult: multiplica el dinero que da
Config.VARIANTES = {
	{ nombre = "Normal", peso = 60, escala = 1, mult = 1, color = { 235, 235, 235 } },
	{ nombre = "Grande", peso = 22, escala = 1.15, mult = 1.5, color = { 130, 230, 130 } },
	{ nombre = "Muy grande", peso = 10, escala = 1.3, mult = 2.5, color = { 100, 180, 255 } },
	{ nombre = "Gigante", peso = 5, escala = 1.5, mult = 4, color = { 190, 120, 255 } },
	{ nombre = "Enorme", peso = 2, escala = 1.7, mult = 7, color = { 255, 120, 200 } },
	{ nombre = "Gigantesco", peso = 0.8, escala = 2, mult = 15, color = { 255, 130, 60 } },
	{ nombre = "Terraplano", peso = 0.2, escala = 1.2, mult = 50, color = { 255, 215, 60 }, plano = true },
}

Config.ALCANCE_POR_MIRA = 15
Config.MEJORAS = {
	rifle = { nombre = "Francotirador", texto = "+1 de daño y recarga más rápida", base = 100, factor = 3, max = 8, orden = 1 },
	mira = { nombre = "Alcance", texto = "+15 de alcance (se suma al entrenado)", base = 120, factor = 3, max = 8, orden = 2 },
	suerte = { nombre = "Suerte", texto = "Más variantes grandes en los huevos", base = 150, factor = 3, max = 8, orden = 3 },
}

-- desde/hasta: distancia a la línea de tiro. Necesitas ese alcance para llegar.
Config.ZONAS = {
	{
		nombre = "Pradera", desde = 12, hasta = 58, nivelMin = 1, nivelMax = 4, color = { 110, 190, 90 },
		especies = { "ranacol", "chispacho", "ranaselva", "voltacho", "ciervolux" },
	},
	{
		nombre = "Pantano", desde = 66, hasta = 116, nivelMin = 5, nivelMax = 9, color = { 70, 120, 95 },
		especies = { "tortugota", "setin", "tortugon", "cocodron", "pulpombra" },
	},
	{
		nombre = "Volcán", desde = 126, hasta = 176, nivelMin = 10, nivelMax = 16, color = { 120, 60, 50 },
		especies = { "mecherito", "pedrolo", "pedrolon", "dragonazo", "fenixardo" },
	},
	{
		nombre = "Cumbre Estelar", desde = 188, hasta = 256, nivelMin = 17, nivelMax = 25, color = { 170, 190, 230 },
		especies = { "pinguinieve", "lobelido", "buhoscuro", "fantasmon", "michigalactico" },
	},
}

-- Rivales, en orden. equipo = { especie, nivel }
Config.LIDERES = {
	{ nombre = "Lola, la Jardinera", premio = 200, equipo = { { "ranacol", 3 } } },
	{ nombre = "Nico Mareas", premio = 800, equipo = { { "tortugota", 7 }, { "tortugota", 8 } } },
	{ nombre = "Vera Voltio", premio = 3000, equipo = { { "chispacho", 9 }, { "chispacho", 10 }, { "voltacho", 10 } } },
	{ nombre = "Bruno Lava", premio = 12000, equipo = { { "pedrolo", 14 }, { "dragonazo", 15 }, { "dragonazo", 16 } } },
	{ nombre = "Campeona Nébula", premio = 50000, equipo = { { "pedrolon", 20 }, { "fantasmon", 20 }, { "michigalactico", 21 } } },
}

return Config
