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
	SprintSpeed = 24, -- con Shift; cargando no se corre
	CarrySpeedFactor = 0.8,
	PickupDistance = 14,
	HoldWild = 1,
	HoldSteal = 2,
	FleeSpeed = 45, -- velocidad del monstruo al escapar
	WildRespawn = 8,
	BotRefill = 30,
	StartSlots = 6,
	SlotCosts = { 100, 600, 4000, 25000, 100000, 300000 }, -- huecos 7 a 12
	Rebirth = {
		BaseCost = 1000000,
		CostGrowth = 2,
		IncomeBonus = 0.5,
		ExtraFavoriteAt = { 3, 6 }, -- renaceres que dan otro favorito
	},
	FavoriteCooldown = 60, -- para que no se cambie de favorito al ver llegar al ladrón
	Protect = {
		ShieldTime = 90, -- escudo tras sufrir un robo
		MaxLosses = 3, -- por sesión
		RevengeTime = 300,
		RevengeFury = 0.5, -- la Furia sube a la mitad al recuperar lo tuyo
	},
	Lock = { Duration = 60, Cooldown = 120 },
	SellSeconds = 30, -- vender da estos segundos de ingresos

	Bat = { Range = 9, Cooldown = 3, Knockback = 45, SwingTime = 0.4 }, -- Cooldown: entre golpes que aciertan

	RarityOrder = { "Comun", "PocoComun", "Raro", "Epico", "Legendario", "Mitico", "Secreto" },
	Rarities = {
		Comun = { Label = "Común", Monster = "Mocolino", Income = 1, Fury = 2, Color = "#78C85A" },
		PocoComun = { Label = "Poco común", Monster = "Globosapo", Income = 4, Fury = 3, Color = "#46BEBE" },
		Raro = { Label = "Raro", Monster = "Cactusaurio", Income = 15, Fury = 4.5, Color = "#4678F0" },
		Epico = { Label = "Épico", Monster = "Relampagato", Income = 60, Fury = 6, Color = "#A050E6" },
		Legendario = { Label = "Legendario", Monster = "Krakenito", Income = 250, Fury = 6.5, Color = "#F5B428" },
		Mitico = { Label = "Mítico", Monster = "Fénix Glacial", Income = 1000, Fury = 8.5, Color = "#8CE6FF" },
		Secreto = { Label = "Secreto", Monster = "El Pomelo Ancestral", Income = 5000, Fury = 10, Color = "#FF7896" },
	} :: { [string]: { Label: string, Monster: string, Income: number, Fury: number, Color: string } },

	Map = {
		-- 214 entre centros: unos 199 studs de hueco a puerta, 16 s cargando.
		BaseX = { -107, 107 },
		BaseColors = { "#5096FF", "#FF8250" },
		BaseHalfSize = 15,
		-- Una zona por red. Las Cuevas son dobles: cada base tiene una cerca.
		Zones = {
			{ Centers = { { 0, 0 } }, Radius = 36, Nests = 4 },
			{ Centers = { { 0, -135 } }, Radius = 42, Nests = 4 },
			{ Centers = { { -150, -185 }, { 150, -185 } }, Radius = 34, Nests = 3 },
			{ Centers = { { 0, 185 } }, Radius = 44, Nests = 4 },
			{ Centers = { { 0, -275 } }, Radius = 46, Nests = 4 },
		},
		PlateSize = 6,
		MonsterSize = 3,
	},
	-- Lo que guarda la base sin dueño, para practicar robos a solas.
	-- Solo baratos: uno raro aquí se saltaría media partida.
	BotRarities = { "Comun", "Comun", "Comun", "Comun", "PocoComun", "PocoComun" },

	-- La red N abre la zona N. Weights: % de cada rareza, en el orden de RarityOrder.
	Nets = {
		{ Zone = "Pradera", Cost = 0, Color = "#7BC96F", Weights = { 70, 25, 5, 0, 0, 0, 0 } },
		{ Zone = "Pantano", Cost = 400, Color = "#4F7A4A", Weights = { 25, 50, 22, 3, 0, 0, 0 } },
		{ Zone = "Cuevas", Cost = 5000, Color = "#6B6B78", Weights = { 0, 30, 50, 18, 2, 0, 0 } },
		{ Zone = "Volcán", Cost = 40000, Color = "#A8432F", Weights = { 0, 0, 40, 45, 14, 1, 0 } },
		{ Zone = "Abismo", Cost = 300000, Color = "#33245C", Weights = { 0, 0, 0, 50, 42, 7.8, 0.2 } },
	},

	Save = {
		StoreName = "Partidas_v1", -- cambiarlo empieza de cero para todos
		AutoSave = 60, -- segundos
		MinGap = 10, -- mínimo entre dos guardados del mismo jugador
		LockTimeout = 180, -- un bloqueo sin renovar caduca (servidor caído)
		LoadAttempts = 6,
		RetryDelay = 5,
		SaveAttempts = 3,
	},
}

return Config
