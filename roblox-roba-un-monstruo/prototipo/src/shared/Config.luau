--!strict
-- Todos los números que se tocan para ajustar el juego están aquí.

local Config = {
	Fury = {
		Max = 100,
		PromptEvery = 2.5, -- segundos entre letras
		PromptWindow = 1, -- segundos para reaccionar
		LatencyGrace = 0.25, -- margen extra en el servidor por la conexión
		Success = -20,
		Fail = 10,
		StolenExtra = 2, -- Furia/s añadida si es robado
		RageAt = 70, -- desde aquí se hincha y tiembla la cámara
	},

	WalkSpeed = 16,
	SprintFactor = 1.5, -- con Shift, también cargando
	CarrySpeedFactor = 0.8,
	PickupDistance = 14,
	HoldWild = 1,
	HoldSteal = 2,
	FleeSpeed = 45, -- velocidad del monstruo al escapar
	-- Cada Every segundos se cambian todos los salvajes por otros, sin avisar. First cae lejos de eventos y jefes.
	-- Un dorado o arcoíris con un jugador a menos de Near se queda.
	WildRefresh = { First = 100, Every = 300, Near = 40 },
	WildRespawn = 8,
	StartSlots = 6,
	GroundSlots = 12, -- a partir de aquí se construyen los pisos
	SlotCosts = {
		100, 600, 4000, 25000, 100000, 300000, -- huecos 7 a 12
		400000, 500000, 650000, 800000, 1e6, 1.3e6, 1.6e6, 2e6, -- piso 2, trozo a trozo
		3e6, 4e6, 5e6, 6.5e6, 8e6, 1e7, 1.3e7, 1.6e7, -- piso 3
	},
	-- Mejoras por niveles. Se pierden al renacer. Coste del nivel n: BaseCost × Growth^(n-1)
	Upgrades = {
		Speed = { Max = 10, BaseCost = 250, Growth = 3, Step = 1 }, -- studs/s andando
	},
	Rebirth = {
		BaseCost = 500000, -- el primero
		CostStep = 500000, -- lo que sube cada uno
		IncomeBonus = 0.5,
	},
	Protect = {
		ShieldTime = 90, -- escudo tras sufrir un robo
		MaxLosses = 3, -- por sesión
		RevengeTime = 300,
		RevengeFury = 0.5, -- la Furia sube a la mitad al recuperar lo tuyo
	},
	-- El precio de verdad se pone en la web de Roblox; aquí solo se muestra si no se puede consultar.
	Pass = {
		GamePassId = 2128963211, -- número del pase creado en create.roblox.com; con 0 no se vende
		Price = 80,
		XpStep = 150, -- el nivel n cuesta n × esto
		Xp = { Capture = 10, PerRarity = 5, Steal = 40, Rebirth = 150 },
	},
	-- Tienda con Robux. Los números se crean en create.roblox.com; con 0 no se vende.
	Shop = {
		Packs = { -- productos para desarrolladores
			{ ProductId = 0, Name = "Bolsa", Icon = "💰", Coins = 10000, Price = 25 },
			{ ProductId = 0, Name = "Cofre", Icon = "🧰", Coins = 75000, Price = 99 },
			{ ProductId = 0, Name = "Tesoro", Icon = "💎", Coins = 500000, Price = 299 },
		},
		Double = { GamePassId = 2132803068, Price = 20 }, -- pase: ingresos ×2 para siempre
	},
	-- Monstruos especiales: uno de cada Odds salvajes, en todas las redes.
	-- Income y Cost: por cuánto se multiplica lo que da y lo que cuesta. Mark: cómo se guarda; no cambiarlo.
	-- Zone: si el aviso a todo el servidor dice dónde está.
	VariantOrder = { "Golden", "Rainbow" },
	Variants = {
		Golden = { Odds = 150, Income = 5, Cost = 5, Mark = "*", Suffix = " dorado", Icon = "✨", Color = "#FFD21F", Zone = true },
		Rainbow = { Odds = 30000, Income = 25, Cost = 10, Mark = "^", Suffix = " arcoíris", Icon = "🌈", Color = "#FF6BE6", Zone = false },
	} :: { [string]: { Odds: number, Income: number, Cost: number, Mark: string, Suffix: string, Icon: string, Color: string, Zone: boolean } },
	-- Mejoras de cada monstruo. Cuestan Seconds segundos de lo que da sin mejorar.
	Boosts = {
		{ Times = 2, Seconds = 150 },
		{ Times = 5, Seconds = 600 },
		{ Times = 10, Seconds = 2000 },
		{ Times = 30, Seconds = 10000 },
	},
	-- Eventos climáticos: uno cada Every segundos, con Warning segundos de aviso.
	-- Fade: segundos que tarda en llegar a toda su fuerza, y en irse.
	Weather = { Every = 300, Warning = 10, Fade = 12 },
	-- Día y noche, en segundos. Start: por dónde empieza un servidor nuevo.
	-- RedChance: de 0 a 1, noches con luna roja. RedBonus: por cuánto multiplica los ingresos.
	Day = { Day = 300, Night = 180, Start = 30, RedChance = 0.25, RedBonus = 1.5 },
	-- Clasificaciones mundiales. Every: segundos entre lecturas. No cambiar Stores: se empezaría de cero.
	Ranking = { Every = 120, Size = 10, Stores = { Rebirths = "Top_Renaceres_v1", Played = "Top_Tiempo_v1" } },
	-- Jefe gigante. First cae a mitad entre dos eventos, para que no coincidan.
	Boss = {
		First = 450, Every = 900, Time = 125, Warning = 15,
		Health = 600, HealthPerPlayer = 400, Damage = 10, -- por golpe de bate
		Scale = 8, Reach = 19, Speed = 9, Sight = 120, BaseGap = 48,
		StompEvery = 3.5, StompRange = 40, StompDamage = 40,
		-- Premio para quien haga al menos MinDamage: Coins, o Seconds de sus ingresos si es más. El que más pega, × BestBonus.
		MinDamage = 50, Coins = 1000, Seconds = 120, BestBonus = 1.5,
		Kinds = {
			{ Species = "Magmarex", Name = "Magmarex el Titán" },
			{ Species = "Triceratoncho", Name = "Triceratón de Guerra" },
			{ Species = "Espinorrey", Name = "Espinorrey Colosal" },
			{ Species = "Rexito", Name = "Rexote el Hambriento" },
		},
	},
	Friends = { Bonus = 0.1, Max = 5 }, -- ingresos de más por cada amigo en el servidor
	FuryBlast = { Push = 70, Up = 45, Stun = 0.9 }, -- explosión al llegar la Furia al máximo
	Lock = { Duration = 60, Cooldown = 20 },
	SellSeconds = 30, -- vender da estos segundos de ingresos

	-- Un golpe quita el monstruo y tumba Stun segundos. Cooldown: entre golpes que aciertan.
	-- Grace: al levantarse, segundos en que no se le puede volver a tumbar si va con las manos vacías.
	Bat = { Range = 9, Cooldown = 3, Knockback = 45, SwingTime = 0.4, Stun = 3, Grace = 3 },
	-- Modo PvP: entre dos que lo tienen activado, el bate quita vida en vez de tumbar.
	-- Switch: segundos desde el último cambio o el último golpe de pelea hasta poder cambiar de modo.
	Pvp = { Switch = 30, Damage = 34, Cooldown = 1, Knockback = 25, Shield = 5 },

	RarityOrder = { "Comun", "PocoComun", "Raro", "Epico", "Legendario", "Mitico", "Secreto" },
	-- Cost: lo que cuesta capturar uno salvaje. Robar es gratis.
	Rarities = {
		Comun = { Label = "Común", Income = 1, Cost = 20, Fury = 2, Color = "#78C85A" },
		PocoComun = { Label = "Poco común", Income = 4, Cost = 120, Fury = 3, Color = "#46BEBE" },
		Raro = { Label = "Raro", Income = 15, Cost = 600, Fury = 4.5, Color = "#4678F0" },
		Epico = { Label = "Épico", Income = 60, Cost = 3000, Fury = 6, Color = "#A050E6" },
		Legendario = { Label = "Legendario", Income = 250, Cost = 15000, Fury = 6.5, Color = "#F5B428" },
		Mitico = { Label = "Mítico", Income = 1000, Cost = 80000, Fury = 8.5, Color = "#8CE6FF" },
		Secreto = { Label = "Secreto", Income = 5000, Cost = 500000, Fury = 10, Color = "#FF7896" },
	} :: { [string]: { Label: string, Income: number, Cost: number, Fury: number, Color: string } },
	-- Monstruos de cada rareza: salen por igual y dan lo mismo.
	-- La clave es lo que se guarda en la partida: no cambiarla. Los siete primeros se llaman como su rareza.
	SpeciesOrder = {
		"Comun", "Rexito", "Huevosaurio", "PocoComun", "Triceratoncho", "Cuellilargo",
		"Raro", "Estegochispa", "Anquilomazo", "Epico", "Velocirrayo", "Pterotrueno",
		"Legendario", "Espinorrey", "Mitico", "Magmarex", "Secreto",
	},
	Species = {
		Comun = { Rarity = "Comun", Name = "Mocolino" },
		Rexito = { Rarity = "Comun", Name = "Rexito" },
		Huevosaurio = { Rarity = "Comun", Name = "Huevosaurio" },
		PocoComun = { Rarity = "PocoComun", Name = "Globosapo" },
		Triceratoncho = { Rarity = "PocoComun", Name = "Triceratoncho" },
		Cuellilargo = { Rarity = "PocoComun", Name = "Cuellilargo" },
		Raro = { Rarity = "Raro", Name = "Cactusaurio" },
		Estegochispa = { Rarity = "Raro", Name = "Estegochispa" },
		Anquilomazo = { Rarity = "Raro", Name = "Anquilomazo" },
		Epico = { Rarity = "Epico", Name = "Relampagato" },
		Velocirrayo = { Rarity = "Epico", Name = "Velocirrayo" },
		Pterotrueno = { Rarity = "Epico", Name = "Pterotrueno" },
		Legendario = { Rarity = "Legendario", Name = "Krakenito" },
		Espinorrey = { Rarity = "Legendario", Name = "Espinorrey" },
		Mitico = { Rarity = "Mitico", Name = "Fénix Glacial" },
		Magmarex = { Rarity = "Mitico", Name = "Magmarex" },
		Secreto = { Rarity = "Secreto", Name = "El Pomelo Ancestral" },
	} :: { [string]: { Rarity: string, Name: string } },

	Map = {
		-- Seis bases en círculo, a 190 studs de sus vecinas y del centro.
		Bases = {
			{ 190, 0 }, { 95, 164.5 }, { -95, 164.5 }, { -190, 0 }, { -95, -164.5 }, { 95, -164.5 },
		},
		BaseColors = { "#5096FF", "#FF8250", "#5BD66B", "#FF5C8A", "#FFC93C", "#A875FF" },
		Radius = 425,
		BaseHalfSize = 15,
		-- Una zona por red. Cada base tiene una copia cerca y a la misma distancia que las demás.
		Zones = {
			{ Centers = { { 143, 82.5 }, { -143, 82.5 }, { 0, -165 } }, Radius = 32, Nests = 4 },
			{ Centers = { { 0, 245 }, { -212, -122.5 }, { 212, -122.5 } }, Radius = 40, Nests = 4 },
			{ Centers = { { 251, 145 }, { -251, 145 }, { 0, -290 } }, Radius = 32, Nests = 3 },
			{ Centers = { { 0, 345 }, { -299, -172.5 }, { 299, -172.5 } }, Radius = 38, Nests = 4 },
			{ Centers = { { 0, 0 } }, Radius = 50, Nests = 7 },
		},
		PlateSize = 4.8,
		Plates = {
			{ "Red", "#4FA8FF" }, { "Hueco", "#5BD66B" }, { "Velocidad", "#3DDBD9" },
			{ "Cerrojo", "#FFB52E" }, { "Renacer", "#C77DFF" },
		},
		MonsterSize = 3,
	},
	-- La red N abre la zona N. Weights: % de cada rareza, en el orden de RarityOrder.
	Nets = {
		{ Zone = "Pradera", Text = "#8BEA5C", Cost = 0, Color = "#7BC96F", Weights = { 70, 25, 5, 0, 0, 0, 0 } },
		{ Zone = "Pantano", Text = "#B5C94A", Cost = 400, Color = "#4F7A4A", Weights = { 25, 50, 22, 3, 0, 0, 0 } },
		{ Zone = "Cuevas", Text = "#8FD8FF", Cost = 5000, Color = "#6B6B78", Weights = { 0, 30, 50, 18, 2, 0, 0 } },
		{ Zone = "Volcán", Text = "#FF7A2B", Cost = 40000, Color = "#A8432F", Weights = { 0, 0, 40, 45, 14, 1, 0 } },
		{ Zone = "Abismo", Text = "#C77DFF", Cost = 300000, Color = "#33245C", Weights = { 0, 0, 0, 50, 42, 7.8, 0.2 } },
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
