--!strict
-- Todos los números que se tocan para ajustar el juego están aquí.

local Config = {
	Fury = {
		Max = 100,
		PromptEvery = 2.5, -- segundos entre tirones
		PromptWindow = 1, -- segundos para reaccionar
		LatencyGrace = 0.25, -- margen extra en el servidor por la conexión
		Success = -20,
		Fail = 10,
		Hit = 30,
		StolenExtra = 2, -- Furia/s añadida si es robado
		RageAt = 70, -- desde aquí se hincha y tiembla la cámara
	},

	WalkSpeed = 16,
	CarrySpeedFactor = 0.8,
	PickupDistance = 14,
	HoldWild = 1,
	HoldSteal = 2,
	FleeSpeed = 45, -- velocidad del monstruo al escapar
	WildRespawn = 8,
	BotRefill = 8,

	Bat = { Range = 9, Cooldown = 3, Knockback = 45 },

	RarityOrder = { "Comun", "PocoComun", "Raro", "Epico", "Legendario", "Mitico", "Secreto" },
	Rarities = {
		Comun = { Label = "Común", Monster = "Mocolino", Fury = 2, Color = "#78C85A" },
		PocoComun = { Label = "Poco común", Monster = "Globosapo", Fury = 3, Color = "#46BEBE" },
		Raro = { Label = "Raro", Monster = "Cactusaurio", Fury = 4.5, Color = "#4678F0" },
		Epico = { Label = "Épico", Monster = "Relampagato", Fury = 6, Color = "#A050E6" },
		Legendario = { Label = "Legendario", Monster = "Krakenito", Fury = 6.5, Color = "#F5B428" },
		Mitico = { Label = "Mítico", Monster = "Fénix Glacial", Fury = 8.5, Color = "#8CE6FF" },
		Secreto = { Label = "Secreto", Monster = "El Pomelo Ancestral", Fury = 10, Color = "#FF7896" },
	} :: { [string]: { Label: string, Monster: string, Fury: number, Color: string } },

	Map = {
		-- 214 entre centros: unos 199 studs de hueco a puerta, 16 s cargando.
		BaseX = { -107, 107 },
		BaseColors = { "#5096FF", "#FF8250" },
		BaseHalfSize = 15,
		WildZ = -120,
		WildSpacing = 18,
		MonsterSize = 3,
	},
	-- Lo que guarda la base sin dueño, para poder practicar robos a solas.
	BotRarities = { "Comun", "Raro", "Epico", "Legendario", "Mitico", "Secreto" },
}

return Config
