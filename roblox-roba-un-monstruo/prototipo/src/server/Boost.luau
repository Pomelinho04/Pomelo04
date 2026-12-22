-- Mejora un monstruo de tu base: ×2, ×5, ×10 y ×30. La mejora va con él, también si te lo roban.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Bases = require(script.Parent.Bases)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Monsters = require(script.Parent.Monsters)
local Missions = require(script.Parent.Missions)
local Remotes = ReplicatedStorage.Remotes

local Boost = {}

-- `entry` es lo que el jugador veía en ese hueco: si ha cambiado mientras tanto, no se gasta nada.
function Boost.request(player, slot, entry)
	local data, base = Data.get(player), Bases.of(player)
	if not data or not base or type(slot) ~= "number" then
		return
	end
	local monster = base.monsters[slot]
	if not monster or monster.state ~= "Home" or Economy.entry(Config, monster.species, monster.variant, monster.level) ~= entry then
		return
	end
	local cost = Economy.boostCost(Config, monster.rarity, monster.variant, monster.level)
	if not cost or data.Coins < cost then
		return
	end
	data.Coins -= cost
	Monsters.setLevel(monster, monster.level + 1)
	Bases.sync(base)
	Coins.publish(player)
	Data.saveSoon(player)
	Missions.add(player, "Boost")
	Remotes.Notice:FireClient(player, "⬆️ " .. monster.part.Name .. " ahora da ×" .. Economy.boost(Config, monster.level), "good")
end

return Boost
