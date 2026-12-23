--!strict
-- Cuentas de la economía, sin nada de Roblox dentro: así se pueden probar solas.
local Economy = {}

export type Data = {
	Coins: number,
	Net: number,
	Slots: number,
	Rebirths: number,
	Speed: number, -- nivel de mejora
	Bats: { string }, -- bates conseguidos
	Bat: string, -- el que lleva
	Auras: { string },
	Aura: string, -- "" es ninguna
	PassXp: number,
	PassFree: number, -- niveles ya entregados
	PassPaid: number,
	Monsters: { string }, -- uno por hueco posible: "Raro", "Raro*" si es dorado, "Raro+2" si está mejorado, "" si está vacío
	Index: { string }, -- los que ha tenido alguna vez, escritos igual pero sin nivel
	Played: number, -- segundos jugados
	Missions: { Day: number, Week: number, Daily: { number }, Weekly: { number } }, -- progreso; Day y Week, de cuándo es
	Receipts: { string }, -- últimas compras con Robux ya entregadas
}
export type RebirthRules = { BaseCost: number, CostStep: number, IncomeBonus: number }
export type UpgradeRule = { Max: number, BaseCost: number, Growth: number, Step: number }
export type Limits = {
	StartSlots: number,
	MaxSlots: number,
	MaxNet: number,
	Rebirth: RebirthRules,
	Upgrades: { Speed: UpgradeRule },
	Bats: { [string]: any },
	DefaultBat: string,
	Auras: { [string]: any },
	MaxPass: number,
}

function Economy.rebirthCost(rules: RebirthRules, rebirths: number): number
	return rules.BaseCost + rules.CostStep * rebirths
end

-- Lo que cuesta pasar del nivel `level` al siguiente.
function Economy.upgradeCost(rule: UpgradeRule, level: number): number
	return rule.BaseCost * rule.Growth ^ level
end

function Economy.multiplier(rules: RebirthRules, rebirths: number): number
	return 1 + rules.IncomeBonus * rebirths
end

-- Multiplicador por jugar con amigos.
function Economy.friendBonus(rules: { Bonus: number, Max: number }, friends: number): number
	return 1 + rules.Bonus * math.min(friends, rules.Max)
end

-- Cómo se guarda un monstruo: su clave de Config.Species, la marca si es especial y "+nivel" si está mejorado.
-- `variant` es una clave de Config.Variants, o "" si es normal.
function Economy.entry(config: any, species: string, variant: string, level: number): string
	return species .. (if variant ~= "" then config.Variants[variant].Mark else "") .. (if level > 0 then "+" .. level else "")
end

-- Devuelve especie, variante y nivel; la especie es "" si el texto no vale.
function Economy.parse(config: any, entry: string): (string, string, number)
	local species, mark, level = string.match(entry, "^(%a+)([%*%^]?)%+?(%d?)$")
	if not species or not config.Species[species] or (tonumber(level) or 0) > #config.Boosts then
		return "", "", 0
	end
	for id, info in config.Variants do
		if info.Mark == mark then
			return species, id, tonumber(level) or 0
		end
	end
	return species, "", tonumber(level) or 0
end

-- Por cuánto multiplica el nivel de mejora de un monstruo.
function Economy.boost(config: any, level: number): number
	return if level > 0 then config.Boosts[level].Times else 1
end

function Economy.monsterIncome(config: any, rarity: string, variant: string, level: number): number
	local special = if variant ~= "" then config.Variants[variant].Income else 1
	return config.Rarities[rarity].Income * special * Economy.boost(config, level)
end

function Economy.captureCost(config: any, rarity: string, variant: string): number
	return config.Rarities[rarity].Cost * (if variant ~= "" then config.Variants[variant].Cost else 1)
end

-- Lo que cuesta la siguiente mejora, o nil si ya no hay más.
function Economy.boostCost(config: any, rarity: string, variant: string, level: number): number?
	local rule = config.Boosts[level + 1]
	return if rule then Economy.monsterIncome(config, rarity, variant, 0) * rule.Seconds else nil
end

function Economy.monsterName(config: any, species: string, variant: string): string
	return config.Species[species].Name .. (if variant ~= "" then config.Variants[variant].Suffix else "")
end

-- Los especiales salen por igual entre los monstruos de la zona: si no, el secreto sería casi imposible.
function Economy.pickSpecial(config: any, weights: { number }, roll: number): string
	local options = {}
	for _, id in config.SpeciesOrder do
		if weights[table.find(config.RarityOrder, config.Species[id].Rarity) :: number] > 0 then
			table.insert(options, id)
		end
	end
	return options[math.floor(roll * #options) + 1]
end

-- Elige un monstruo de esa rareza. `roll` va de 0 a 1 (sin incluir el 1).
function Economy.pickSpecies(config: any, rarity: string, roll: number): string
	local options = {}
	for _, id in config.SpeciesOrder do
		if config.Species[id].Rarity == rarity then
			table.insert(options, id)
		end
	end
	return options[math.floor(roll * #options) + 1]
end

-- Elige una rareza según los pesos de la zona. `roll` va de 0 a 1 (sin incluir el 1).
function Economy.pickRarity(order: { string }, weights: { number }, roll: number): string
	local total = 0
	for _, weight in weights do
		total += weight
	end
	local left = roll * total
	for i, weight in weights do
		if left < weight then
			return order[i]
		end
		left -= weight
	end
	return order[1]
end

-- Convierte lo que venga del almacén en una partida válida.
-- Sirve también para partidas antiguas, sin huecos ni renaceres.
function Economy.sanitize(raw: any, limits: Limits, isMonster: (any) -> boolean): Data
	local source = if type(raw) == "table" then raw else {}
	local function whole(value: any, low: number, high: number): number
		if type(value) ~= "number" or value ~= value then
			return low
		end
		return math.clamp(math.floor(value), low, high)
	end
	local saved = if type(source.Monsters) == "table" then source.Monsters else {}
	local monsters = {}
	local slots = whole(source.Slots, limits.StartSlots, limits.MaxSlots)
	for slot = 1, limits.MaxSlots do
		monsters[slot] = if isMonster(saved[slot]) then saved[slot] else ""
		if monsters[slot] ~= "" then
			slots = math.max(slots, slot) -- nunca se pierde un monstruo por falta de hueco
		end
	end

	local rebirths = whole(source.Rebirths, 0, 1000)
	local index: { string } = {}
	for _, entry in (if type(source.Index) == "table" then source.Index else {}) :: { any } do
		if isMonster(entry) and not table.find(index, entry) then
			table.insert(index, entry)
		end
	end
	local receipts: { string } = {}
	for _, id in (if type(source.Receipts) == "table" then source.Receipts else {}) :: { any } do
		if type(id) == "string" then
			table.insert(receipts, id)
		end
	end
	local function owned(list: { string }, saved: any, known: { [string]: any }): { string }
		for _, id in (if type(saved) == "table" then saved else {}) :: { any } do
			if type(id) == "string" and known[id] and not table.find(list, id) then
				table.insert(list, id)
			end
		end
		return list
	end
	local missions = if type(source.Missions) == "table" then source.Missions else {}
	local function progress(saved: any): { number }
		local list = if type(saved) == "table" then saved else {}
		return { whole(list[1], 0, 1e6), whole(list[2], 0, 1e6), whole(list[3], 0, 1e6) }
	end
	local bats = owned({ limits.DefaultBat }, source.Bats, limits.Bats)
	local auras = owned({}, source.Auras, limits.Auras)
	return {
		Coins = whole(source.Coins, 0, 1e15),
		Net = whole(source.Net, 1, limits.MaxNet),
		Slots = slots,
		Rebirths = rebirths,
		Speed = whole(source.Speed, 0, limits.Upgrades.Speed.Max),
		Bats = bats,
		Bat = if type(source.Bat) == "string" and table.find(bats, source.Bat) then source.Bat else limits.DefaultBat,
		Auras = auras,
		Aura = if type(source.Aura) == "string" and table.find(auras, source.Aura) then source.Aura else "",
		PassXp = whole(source.PassXp, 0, 1e9),
		PassFree = whole(source.PassFree, 0, limits.MaxPass),
		PassPaid = whole(source.PassPaid, 0, limits.MaxPass),
		Monsters = monsters,
		Index = index,
		Missions = {
			Day = whole(missions.Day, 0, 1e9),
			Week = whole(missions.Week, 0, 1e9),
			Daily = progress(missions.Daily),
			Weekly = progress(missions.Weekly),
		},
		Played = whole(source.Played, 0, 1e9),
		Receipts = receipts,
	}
end

-- 1.5 -> "×1,5"
function Economy.factor(value: number): string
	return "×" .. (string.gsub(tostring(value), "%.", ","))
end

-- El multiplicador de ingresos por renacer, para enseñarlo.
function Economy.times(rules: RebirthRules, rebirths: number): string
	return Economy.factor(Economy.multiplier(rules, rebirths))
end

-- 950 -> "950", 1500 -> "1,5K", 12000000 -> "12M"
function Economy.format(amount: number): string
	for _, unit in { { 1e12, "T" }, { 1e9, "MM" }, { 1e6, "M" }, { 1e3, "K" } } :: { { any } } do
		if amount >= unit[1] then
			local short = math.floor(amount / unit[1] * 10) / 10
			local text = if short % 1 == 0 then string.format("%d", short) else string.format("%.1f", short)
			return (string.gsub(text, "%.", ",")) .. unit[2]
		end
	end
	return string.format("%d", math.floor(amount))
end

return Economy
