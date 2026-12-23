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
Config.FONDO_LINEA = 11 -- hasta dónde llega, hacia atrás, la zona de tiro
Config.ZOOM = 18 -- campo de visión de la mira: menos = más aumento
-- Vida de los bichos en el carril. Cada disparo quita 1 + nivel del rifle.
Config.VIDA_RAREZA = { ["Común"] = 1, ["Poco común"] = 3, ["Rara"] = 6, ["Épica"] = 10, ["Legendaria"] = 18 }
Config.ESPERA_ENTRENAR = 0.35
Config.ESPERA_TURNO = 0.4

Config.ANCHO_CARRIL = 80
Config.MAX_POR_ZONA = 7
Config.VIDA_CRIATURA = 45 -- segundos antes de marcharse

Config.MEJORAS = {
	rifle = { nombre = "Rifle mejor", texto = "+1 de daño por disparo", base = 100, factor = 3, max = 8 },
	suerte = { nombre = "Suerte", texto = "+1% de doradas (dan x3)", base = 150, factor = 3, max = 8 },
}

-- desde/hasta: distancia a la línea de tiro. Necesitas ese alcance para llegar.
Config.ZONAS = {
	{
		nombre = "Pradera", desde = 12, hasta = 58, nivelMin = 1, nivelMax = 4, color = { 110, 190, 90 },
		especies = { ranacol = 40, tortugota = 30, mecherito = 30, chispacho = 8 },
	},
	{
		nombre = "Pantano", desde = 66, hasta = 116, nivelMin = 5, nivelMax = 9, color = { 70, 120, 95 },
		especies = { tortugota = 35, ranacol = 25, chispacho = 25, pedrolo = 20, tortugon = 3 },
	},
	{
		nombre = "Volcán", desde = 126, hasta = 176, nivelMin = 10, nivelMax = 16, color = { 120, 60, 50 },
		especies = { mecherito = 35, pedrolo = 30, dragonazo = 10, chispacho = 15, fantasmon = 4 },
	},
	{
		nombre = "Cumbre Estelar", desde = 188, hasta = 256, nivelMin = 17, nivelMax = 25, color = { 170, 190, 230 },
		especies = { voltacho = 20, pedrolon = 20, tortugon = 20, ranaselva = 20, fantasmon = 12, michigalactico = 2 },
	},
}

-- Rivales, en orden. equipo = { especie, nivel }
Config.LIDERES = {
	{ nombre = "Lola, la Jardinera", premio = 200, equipo = { { "ranacol", 3 } } },
	{ nombre = "Nico Mareas", premio = 800, equipo = { { "tortugota", 7 }, { "tortugota", 8 } } },
	{ nombre = "Vera Voltio", premio = 3000, equipo = { { "chispacho", 9 }, { "chispacho", 10 }, { "voltacho", 10 } } },
	{ nombre = "Bruno Lava", premio = 12000, equipo = { { "pedrolo", 16 }, { "dragonazo", 17 }, { "dragonazo", 18 } } },
	{ nombre = "Campeona Nébula", premio = 50000, equipo = { { "pedrolon", 20 }, { "fantasmon", 20 }, { "michigalactico", 21 } } },
}

return Config
