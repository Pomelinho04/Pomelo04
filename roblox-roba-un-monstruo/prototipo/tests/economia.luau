-- Uso: luau tests/economia.luau   (desde la carpeta prototipo)
local Config = require("../src/shared/Config")
local Economy = require("../src/shared/Economy")

-- Las zonas suman 100 % y el reparto coincide con los pesos.
for zone, net in Config.Nets do
	local total, counts = 0, {}
	for _, w in net.Weights do total += w end
	assert(math.abs(total - 100) < 1e-9, net.Zone .. " suma " .. total)
	assert(#net.Weights == #Config.RarityOrder and Config.Map.ZoneZ[zone])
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
local function clean(raw) return Economy.sanitize(raw, { StartSlots = 6, MaxSlots = 12, MaxNet = 5, Rebirth = Config.Rebirth }, isRarity) end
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

assert(old.PlayTime == 0 and old.NoviceOver == false, "las partidas antiguas estrenan protección")
assert(clean({ PlayTime = 700, NoviceOver = true }).PlayTime == 700 and clean({ NoviceOver = "si" }).NoviceOver == false)

local R = Config.Rebirth
assert(Economy.rebirthCost(R, 0) == R.BaseCost and Economy.rebirthCost(R, 3) == R.BaseCost * 8)
assert(Economy.multiplier(R, 2) == 2)
assert(Economy.favoriteLimit(R, 2) == 1 and Economy.favoriteLimit(R, 3) == 2 and Economy.favoriteLimit(R, 9) == 3)

assert(Economy.format(950) == "950" and Economy.format(1500) == "1,5K")
assert(Economy.format(12000000) == "12M" and Economy.format(999999) == "999,9K")
print("OK")
