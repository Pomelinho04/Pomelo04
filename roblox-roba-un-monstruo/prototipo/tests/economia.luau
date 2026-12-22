-- Uso: luau tests/economia.luau   (desde la carpeta prototipo)
local Config = require("../src/shared/Config")
local Economy = require("../src/shared/Economy")
local Bats = require("../src/shared/Bats")
local Auras = require("../src/shared/Auras")
local Prizes = require("../src/shared/Prizes")
local PropArt = require("../src/shared/PropArt")

-- Las zonas suman 100 % y el reparto coincide con los pesos.
for zone, net in Config.Nets do
	local total, counts = 0, {}
	for _, w in net.Weights do total += w end
	assert(math.abs(total - 100) < 1e-9, net.Zone .. " suma " .. total)
	assert(#net.Weights == #Config.RarityOrder and Config.Map.Zones[zone])
	for i = 0, 9999 do
		local r = Economy.pickRarity(Config.RarityOrder, net.Weights, i / 10000)
		counts[r] = (counts[r] or 0) + 1
	end
	for i, r in Config.RarityOrder do
		assert(math.abs((counts[r] or 0) - net.Weights[i] * 100) <= 1, net.Zone .. " " .. r)
	end
end
assert(#Config.BotRarities <= Config.StartSlots)

local function isRarity(v) return type(v) == "string" and Config.Rarities[v] ~= nil end
local function clean(raw) return Economy.sanitize(raw, { StartSlots = 6, MaxSlots = 12, MaxNet = 5, Rebirth = Config.Rebirth, Upgrades = Config.Upgrades, Bats = Bats.Items, DefaultBat = Bats.Default, Auras = Auras.Items, MaxPass = #Prizes.Pass }, isRarity) end
local new = clean(nil)
assert(new.Coins == 0 and new.Net == 1 and #new.Monsters == 12 and new.Slots == 6 and new.Rebirths == 0 and #new.Favorites == 0 and new.Monsters[1] == "")
local bad = clean({ Coins = 0 / 0, Net = 99, Monsters = { "Raro", "NoExiste", 7 } })
assert(bad.Coins == 0 and bad.Net == 5 and bad.Monsters[1] == "Raro" and bad.Monsters[2] == "" and bad.Monsters[3] == "")
assert(clean({ Coins = -5, Net = "x" }).Coins == 0)

-- Partida antigua (sin huecos ni renaceres) y favoritos manipulados.
local old = clean({ Coins = 70, Net = 3, Monsters = { "Raro", "", "Epico", "", "", "" } })
assert(old.Coins == 70 and old.Net == 3 and old.Slots == 6 and old.Monsters[3] == "Epico")
local fav = clean({ Rebirths = 0, Monsters = { "Raro", "", "Epico" }, Favorites = { 2, "x", 99, 3, 3, 1 } })
assert(#fav.Favorites == 1 and fav.Favorites[1] == 3)
local list = { "", "", "", "", "", "", "", "", "Mitico" }
assert(clean({ Slots = 6, Monsters = list }).Slots == 9, "no se pierde un monstruo por falta de hueco")

-- Bates, mejoras y huecos.
assert(old.Speed == 0 and old.Bat == "Madera" and #old.Bats == 1, "partidas antiguas")
local bats = clean({ Bats = { "Lava", "Lava", "Falso", 3 }, Bat = "Galaxia", Speed = 99, Steal = -1 })
assert(#bats.Bats == 2 and bats.Bat == "Madera" and bats.Speed == Config.Upgrades.Speed.Max and bats.Steal == 0)
assert(clean({ Bats = { "Lava" }, Bat = "Lava" }).Bat == "Lava")
assert(#PropArt.slots(15) == Config.StartSlots + #Config.SlotCosts, "un sitio por hueco")
for i, slot in PropArt.slots(15) do assert((slot.tile ~= nil) == (i > Config.GroundSlots)) end
for _, crate in Bats.Crates do
	local total, counts = 0, {}
	for _, w in crate.Weights do total += w end
	assert(total == 100)
	for i = 0, 9999 do
		local r = Bats.Items[Bats.roll(crate, i / 10000, (i * 7 % 100) / 100)].Rarity
		counts[r] = (counts[r] or 0) + 1
	end
	for i, r in Bats.RarityOrder do assert(math.abs((counts[r] or 0) - crate.Weights[i] * 100) <= 1, crate.Name .. " " .. r) end
end
-- Premios fijos: existen, no se repiten, son únicos y el lado de pago no da monedas.
local seen = {}
local function prize(p, source, paid)
	local id = p.Bat or p.Aura
	assert(not (paid and p.Coins), "el lado de pago no puede dar monedas")
	if id then
		local item = if p.Bat then Bats.Items[id] else Auras.Items[id]
		assert(item and not seen[id] and item.Source == source, id .. " " .. source)
		assert(not p.Bat or item.Rarity == "Unico")
		seen[id] = true
	end
end
for i, p in Prizes.Rebirth do prize(p, "Renacer " .. i) end
for i, level in Prizes.Pass do
	prize(level.Free, "Pase " .. i)
	prize(level.Paid, "Pase " .. i .. " premium", true)
end
for id, item in Bats.Items do assert((item.Rarity == "Unico") == (seen[id] == true), id) end
for id in Auras.Items do assert(seen[id], id) end
local step = Config.Pass.XpStep
assert(Prizes.level(0, step) == 0 and Prizes.level(step - 1, step) == 0 and Prizes.level(step, step) == 1 and Prizes.level(step * 3, step) == 2 and Prizes.level(1e9, step) == #Prizes.Pass)
assert(clean({ PassXp = 50, PassFree = 99, Auras = { "Fuego", "Fuego", "x" }, Aura = "Nieve" }).Aura == "")
assert(Config.HoldSteal - Config.Upgrades.Steal.Max * Config.Upgrades.Steal.Step > 0.3)

local R = Config.Rebirth
assert(Economy.rebirthCost(R, 0) == R.BaseCost and Economy.rebirthCost(R, 1) == 1500000 and Economy.rebirthCost(R, 9) % 1 == 0)
assert(Economy.multiplier(R, 2) == 2 and Economy.times(R, 1) == "×1,5" and Economy.times(R, 2) == "×2")
assert(Economy.favoriteLimit(R, 2) == 1 and Economy.favoriteLimit(R, 3) == 2 and Economy.favoriteLimit(R, 9) == 3)

assert(Economy.format(950) == "950" and Economy.format(1500) == "1,5K")
assert(Economy.format(12000000) == "12M" and Economy.format(999999) == "999,9K")
print("OK")
