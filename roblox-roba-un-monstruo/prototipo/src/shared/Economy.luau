--!strict
-- Cuentas de la economía, sin nada de Roblox dentro: así se pueden probar solas.
local Economy = {}

export type Data = {
	Coins: number,
	Net: number,
	Slots: number,
	Rebirths: number,
	Speed: number, -- niveles de mejora
	Steal: number,
	Bats: { string }, -- bates conseguidos
	Bat: string, -- el que lleva
	Auras: { string },
	Aura: string, -- "" es ninguna
	PassXp: number,
	PassFree: number, -- niveles ya entregados
	PassPaid: number,
	Monsters: { string }, -- un texto por hueco posible; "" es vacío
	Favorites: { number }, -- huecos favoritos, del más antiguo al más nuevo
}
export type RebirthRules = { BaseCost: number, CostGrowth: number, IncomeBonus: number, ExtraFavoriteAt: { number } }
export type UpgradeRule = { Max: number, BaseCost: number, Growth: number, Step: number }
export type Limits = {
	StartSlots: number,
	MaxSlots: number,
	MaxNet: number,
	Rebirth: RebirthRules,
	Upgrades: { Speed: UpgradeRule, Steal: UpgradeRule },
	Bats: { [string]: any },
	DefaultBat: string,
	Auras: { [string]: any },
	MaxPass: number,
}

function Economy.rebirthCost(rules: RebirthRules, rebirths: number): number
	return math.floor(rules.BaseCost * rules.CostGrowth ^ rebirths)
end

-- Lo que cuesta pasar del nivel `level` al siguiente.
function Economy.upgradeCost(rule: UpgradeRule, level: number): number
	return rule.BaseCost * rule.Growth ^ level
end

function Economy.multiplier(rules: RebirthRules, rebirths: number): number
	return 1 + rules.IncomeBonus * rebirths
end

function Economy.favoriteLimit(rules: RebirthRules, rebirths: number): number
	local limit = 1
	for _, needed in rules.ExtraFavoriteAt do
		if rebirths >= needed then
			limit += 1
		end
	end
	return limit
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
function Economy.sanitize(raw: any, limits: Limits, isRarity: (any) -> boolean): Data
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
		monsters[slot] = if isRarity(saved[slot]) then saved[slot] else ""
		if monsters[slot] ~= "" then
			slots = math.max(slots, slot) -- nunca se pierde un monstruo por falta de hueco
		end
	end

	local rebirths = whole(source.Rebirths, 0, 1000)
	local favorites: { number } = {}
	for _, slot in (if type(source.Favorites) == "table" then source.Favorites else {}) :: { any } do
		local valid = type(slot) == "number" and monsters[slot] ~= nil and monsters[slot] ~= ""
		if valid and not table.find(favorites, slot) and #favorites < Economy.favoriteLimit(limits.Rebirth, rebirths) then
			table.insert(favorites, slot)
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
	local bats = owned({ limits.DefaultBat }, source.Bats, limits.Bats)
	local auras = owned({}, source.Auras, limits.Auras)
	return {
		Coins = whole(source.Coins, 0, 1e15),
		Net = whole(source.Net, 1, limits.MaxNet),
		Slots = slots,
		Rebirths = rebirths,
		Speed = whole(source.Speed, 0, limits.Upgrades.Speed.Max),
		Steal = whole(source.Steal, 0, limits.Upgrades.Steal.Max),
		Bats = bats,
		Bat = if type(source.Bat) == "string" and table.find(bats, source.Bat) then source.Bat else limits.DefaultBat,
		Auras = auras,
		Aura = if type(source.Aura) == "string" and table.find(auras, source.Aura) then source.Aura else "",
		PassXp = whole(source.PassXp, 0, 1e9),
		PassFree = whole(source.PassFree, 0, limits.MaxPass),
		PassPaid = whole(source.PassPaid, 0, limits.MaxPass),
		Monsters = monsters,
		Favorites = favorites,
	}
end

-- Lo que da una mejora en ese nivel: "18" de velocidad o "1,6 s" para robar.
function Economy.upgradeText(kind: string, config: any, level: number): string
	if kind == "Speed" then
		return tostring(config.WalkSpeed + level * config.Upgrades.Speed.Step)
	end
	local seconds = config.HoldSteal - level * config.Upgrades.Steal.Step
	return (string.gsub(string.format("%.1f s", seconds), "%.", ","))
end

-- El multiplicador de ingresos para enseñarlo: 1.5 -> "×1,5"
function Economy.times(rules: RebirthRules, rebirths: number): string
	return "×" .. (string.gsub(tostring(Economy.multiplier(rules, rebirths)), "%.", ","))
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
