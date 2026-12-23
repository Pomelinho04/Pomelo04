-- Números del juego. Cambia aquí la dificultad sin tocar el resto del código.
local Config = {}

Config.DINERO_INICIAL = 50
Config.MAX_CRIATURAS = 150
Config.TAM_EQUIPO = 3
Config.HUECOS_TERRENO = 8 -- las que más dinero dan se colocan solas en tu terreno
Config.INICIALES = { "brasito", "gotin", "brotuelo" }

Config.ALCANCE_INICIAL = 60
Config.ALCANCE_MAX = 260
Config.ESPERA_LANZAR = 0.8 -- segundos entre orbes
Config.ESPERA_ENTRENAR = 0.35
Config.ESPERA_TURNO = 0.4

Config.ANCHO_CARRIL = 80
Config.MAX_POR_ZONA = 7
Config.VIDA_CRIATURA = 45 -- segundos antes de marcharse

Config.MEJORAS = {
	orbe = { nombre = "Orbe mejor", texto = "+25% de captura", base = 100, factor = 3, max = 8 },
	suerte = { nombre = "Suerte", texto = "+1% de doradas (dan x3)", base = 150, factor = 3, max = 8 },
}

-- desde/hasta: distancia a la línea de lanzamiento. Necesitas ese alcance para llegar.
Config.ZONAS = {
	{
		nombre = "Pradera", desde = 12, hasta = 58, nivelMin = 1, nivelMax = 4, color = { 110, 190, 90 },
		especies = { brotuelo = 40, gotin = 30, brasito = 30, chispin = 8 },
	},
	{
		nombre = "Pantano", desde = 66, hasta = 116, nivelMin = 5, nivelMax = 9, color = { 70, 120, 95 },
		especies = { gotin = 35, brotuelo = 25, chispin = 25, pedrusco = 20, mareon = 3 },
	},
	{
		nombre = "Volcán", desde = 126, hasta = 176, nivelMin = 10, nivelMax = 16, color = { 120, 60, 50 },
		especies = { brasito = 35, pedrusco = 30, fogarron = 10, chispin = 15, umbrio = 4 },
	},
	{
		nombre = "Cumbre Estelar", desde = 188, hasta = 256, nivelMin = 17, nivelMax = 25, color = { 170, 190, 230 },
		especies = { tronarca = 20, montanon = 20, mareon = 20, selvarco = 20, umbrio = 12, auroral = 2 },
	},
}

-- Rivales, en orden. equipo = { especie, nivel }
Config.LIDERES = {
	{ nombre = "Lola, la Jardinera", premio = 200, equipo = { { "brotuelo", 3 } } },
	{ nombre = "Nico Mareas", premio = 800, equipo = { { "gotin", 7 }, { "gotin", 8 } } },
	{ nombre = "Vera Voltio", premio = 3000, equipo = { { "chispin", 9 }, { "chispin", 10 }, { "tronarca", 10 } } },
	{ nombre = "Bruno Lava", premio = 12000, equipo = { { "pedrusco", 16 }, { "fogarron", 17 }, { "fogarron", 18 } } },
	{ nombre = "Campeona Nébula", premio = 50000, equipo = { { "montanon", 20 }, { "umbrio", 20 }, { "auroral", 21 } } },
}

return Config
