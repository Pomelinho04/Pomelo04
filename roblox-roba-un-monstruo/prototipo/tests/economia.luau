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

local function isMonster(v) return type(v) == "string" and (Economy.parse(Config, v)) ~= "" end
local function clean(raw) return Economy.sanitize(raw, { StartSlots = 6, MaxSlots = 12, MaxNet = 5, Rebirth = Config.Rebirth, Upgrades = Config.Upgrades, Bats = Bats.Items, DefaultBat = Bats.Default, Auras = Auras.Items, MaxPass = #Prizes.Pass }, isMonster) end
local new = clean(nil)
assert(new.Coins == 0 and new.Net == 1 and #new.Monsters == 12 and new.Slots == 6 and new.Rebirths == 0 and #new.Index == 0 and new.Monsters[1] == "")
local bad = clean({ Coins = 0 / 0, Net = 99, Monsters = { "Raro", "NoExiste", 7 } })
assert(bad.Coins == 0 and bad.Net == 5 and bad.Monsters[1] == "Raro" and bad.Monsters[2] == "" and bad.Monsters[3] == "")
assert(clean({ Coins = -5, Net = "x" }).Coins == 0)

-- Partida antigua (sin huecos ni renaceres).
local old = clean({ Coins = 70, Net = 3, Monsters = { "Raro", "", "Epico", "", "", "" } })
assert(old.Coins == 70 and old.Net == 3 and old.Slots == 6 and old.Monsters[3] == "Epico")
-- Especies: 7 de siempre y 10 dinosaurios
assert(#Config.SpeciesOrder == 17 and Prizes.Index.Normal.Need == 17 and Prizes.Index.Golden.Need == 10)
for _, rarity in Config.RarityOrder do
	assert(Config.Species[rarity].Rarity == rarity, "las partidas antiguas guardan la rareza")
end
do
	local seen, listed = {}, 0
	for _, id in Config.SpeciesOrder do
		listed += if Config.Species[id] and not string.find(id, "[%*,]") then 1 else 0
	end
	local total = 0
	for _ in Config.Species do total += 1 end
	assert(listed == 17 and total == 17)
	for _, rarity in Config.RarityOrder do
		for i = 0, 99 do
			local id = Economy.pickSpecies(Config, rarity, i / 100)
			assert(Config.Species[id].Rarity == rarity)
			seen[id] = true
		end
	end
	for id in Config.Species do assert(seen[id], id) end
end
-- Dorados, índice y compras
local gold = clean({ Monsters = { "Raro*", "x*", "*" }, Index = { "Raro", "Raro*", "Raro", "x", 3 }, Favorites = { 1 }, Receipts = { "a", 5 } })
assert(gold.Monsters[1] == "Raro*" and gold.Monsters[2] == "" and gold.Monsters[3] == "" and #gold.Index == 2 and #gold.Receipts == 1)
assert(Economy.entry(Config, "Raro", "Golden", 0) == "Raro*")
for _, species in Config.SpeciesOrder do
	for _, variant in { "", "Golden", "Rainbow" } do
		for level = 0, #Config.Boosts do
			local a, b, c = Economy.parse(Config, Economy.entry(Config, species, variant, level))
			assert(a == species and b == variant and c == level)
		end
	end
end
for _, wrong in { "", "Raro+9", "Raro+22", "Raro**", "+1", "Raro *", "raro" } do assert(Economy.parse(Config, wrong) == "", wrong) end
assert(Economy.monsterIncome(Config, "Raro", "Golden", 0) == 15 * 5 and Economy.monsterIncome(Config, "Raro", "Rainbow", 4) == 15 * 25 * 30)
-- Capturar cuesta más cuanto más da; vender un normal no devuelve lo que costó
for i, rarity in Config.RarityOrder do
	local cost = Economy.captureCost(Config, rarity, "")
	assert(i == 1 or cost > Economy.captureCost(Config, Config.RarityOrder[i - 1], ""))
	assert(Economy.captureCost(Config, rarity, "Golden") > cost and Economy.captureCost(Config, rarity, "Rainbow") > Economy.captureCost(Config, rarity, "Golden"))
end
-- Mejoras ×2, ×5, ×10 y ×30, cada una más cara
do
	local last = 0
	for level, times in { 2, 5, 10, 30 } do
		local cost = Economy.boostCost(Config, "Raro", "", level - 1) :: number
		assert(Economy.boost(Config, level) == times and cost > last)
		last = cost
	end
	assert(Economy.boostCost(Config, "Raro", "", 4) == nil)
end
for _, net in Config.Nets do
	for i = 0, 99 do
		local rarity = Config.Species[Economy.pickSpecial(Config, net.Weights, i / 100)].Rarity
		assert(net.Weights[table.find(Config.RarityOrder, rarity)] > 0)
	end
end
local list = { "", "", "", "", "", "", "", "", "Mitico" }
assert(clean({ Slots = 6, Monsters = list }).Slots == 9, "no se pierde un monstruo por falta de hueco")

-- Bates, mejoras y huecos.
assert(old.Speed == 0 and old.Bat == "Madera" and #old.Bats == 1, "partidas antiguas")
local bats = clean({ Bats = { "Lava", "Lava", "Falso", 3 }, Bat = "Galaxia", Speed = 99 })
assert(#bats.Bats == 2 and bats.Bat == "Madera" and bats.Speed == Config.Upgrades.Speed.Max)
assert(clean({ Bats = { "Lava" }, Bat = "Lava" }).Bat == "Lava")
assert(#PropArt.slots(15) == Config.StartSlots + #Config.SlotCosts, "un sitio por hueco")
for i, slot in PropArt.slots(15) do assert((slot.tile ~= nil) == (i > Config.GroundSlots)) end
assert(Bats.Crates[3].Cost == 300000 and Config.Lock.Cooldown == 20)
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
		assert(not p.Bat or string.sub(item.Rarity, 1, 5) == "Unico")
		seen[id] = true
	end
end
for i, p in Prizes.Rebirth do prize(p, "Renacer " .. i) end
for i, level in Prizes.Pass do
	prize(level.Free, "Pase " .. i)
	prize(level.Paid, "Pase " .. i .. " premium", true)
end
prize(Prizes.Index.Normal, "Índice completo")
prize(Prizes.Index.Golden, "Índice dorado")
for id, item in Bats.Items do assert((string.sub(item.Rarity, 1, 5) == "Unico") == (seen[id] == true), id) end
for id in Auras.Items do assert(seen[id], id) end
local step = Config.Pass.XpStep
assert(Prizes.level(0, step) == 0 and Prizes.level(step - 1, step) == 0 and Prizes.level(step, step) == 1 and Prizes.level(step * 3, step) == 2 and Prizes.level(1e9, step) == #Prizes.Pass)
assert(clean({ PassXp = 50, PassFree = 99, Auras = { "Fuego", "Fuego", "x" }, Aura = "Nieve" }).Aura == "")

local Missions = require("../src/shared/Missions")
-- Misiones: cambian a medianoche y los lunes, y dos periodos seguidos no repiten
local monday = 1767571200 -- lunes 5 de enero de 2026, 00:00 UTC
local d1, w1 = Missions.period(monday)
local d0, w0 = Missions.period(monday - 1)
assert(d1 == d0 + 1 and w1 == w0 + 1 and select(2, Missions.period(monday + 7 * 86400 - 1)) == w1)
local dayLeft, weekLeft = Missions.left(monday + 3600)
assert(dayLeft == 23 * 3600 and weekLeft == 7 * 86400 - 3600)
for _, pool in { Missions.Daily, Missions.Weekly } do
	for number = 20000, 20060 do
		local used = {}
		for _, list in { Missions.pick(pool, number), Missions.pick(pool, number + 1) } do
			assert(#list == 3)
			for _, mission in list do
				assert(not used[mission.Event], mission.Event)
				used[mission.Event] = true
			end
		end
	end
end
for _, raw in { "x", {}, { Day = -3, Week = 0 / 0, Daily = { "a", -1, 2.5 }, Weekly = 7 } } do
	local saved = clean({ Missions = raw }).Missions
	assert(saved.Day == 0 and saved.Week == 0 and #saved.Daily == 3 and #saved.Weekly == 3 and saved.Daily[1] == 0 and saved.Daily[2] == 0)
end
local kept = clean({ Missions = { Day = 9, Week = 2, Daily = { 1, 2, 3 }, Weekly = { 4, 5, 6 } } }).Missions
assert(kept.Day == 9 and kept.Daily[3] == 3 and kept.Weekly[1] == 4)
assert(Economy.friendBonus(Config.Friends, 0) == 1 and math.abs(Economy.friendBonus(Config.Friends, 9) - 1.5) < 1e-9)

local R = Config.Rebirth
assert(Economy.rebirthCost(R, 0) == 500000 and Economy.rebirthCost(R, 1) == 1000000 and Economy.rebirthCost(R, 2) == 1500000)
assert(Economy.multiplier(R, 2) == 2 and Economy.times(R, 1) == "×1,5" and Economy.times(R, 2) == "×2")

assert(Economy.format(950) == "950" and Economy.format(1500) == "1,5K")
assert(Economy.format(12000000) == "12M" and Economy.format(999999) == "999,9K")
print("OK")
