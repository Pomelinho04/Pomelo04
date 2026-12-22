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
assert(#Config.BotRarities == Config.Slots)

local function isRarity(v) return type(v) == "string" and Config.Rarities[v] ~= nil end
local function clean(raw) return Economy.sanitize(raw, 6, 5, isRarity) end
local new = clean(nil)
assert(new.Coins == 0 and new.Net == 1 and #new.Monsters == 6 and new.Monsters[1] == "")
local bad = clean({ Coins = 0 / 0, Net = 99, Monsters = { "Raro", "NoExiste", 7 } })
assert(bad.Coins == 0 and bad.Net == 5 and bad.Monsters[1] == "Raro" and bad.Monsters[2] == "" and bad.Monsters[3] == "")
assert(clean({ Coins = -5, Net = "x" }).Coins == 0)

assert(Economy.format(950) == "950" and Economy.format(1500) == "1,5K")
assert(Economy.format(12000000) == "12M" and Economy.format(999999) == "999,9K")
print("OK")
