--!strict
-- Cuentas de la economía, sin nada de Roblox dentro: así se pueden probar solas.
local Economy = {}

export type Data = { Coins: number, Net: number, Monsters: { string } }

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
-- Monsters tiene siempre un texto por hueco; "" es un hueco vacío.
function Economy.sanitize(raw: any, slots: number, maxNet: number, isRarity: (any) -> boolean): Data
	local source = if type(raw) == "table" then raw else {}
	local function whole(value: any, low: number, high: number): number
		if type(value) ~= "number" or value ~= value then
			return low
		end
		return math.clamp(math.floor(value), low, high)
	end
	local saved = if type(source.Monsters) == "table" then source.Monsters else {}
	local monsters = {}
	for slot = 1, slots do
		monsters[slot] = if isRarity(saved[slot]) then saved[slot] else ""
	end
	return {
		Coins = whole(source.Coins, 0, 1e15),
		Net = whole(source.Net, 1, maxNet),
		Monsters = monsters,
	}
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
