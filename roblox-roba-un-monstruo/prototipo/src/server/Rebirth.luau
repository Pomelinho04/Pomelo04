-- Renacer: se pierde todo menos el pase, el índice, los bates y las auras, a cambio de más ingresos para siempre.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Bases = require(script.Parent.Bases)
local Carry = require(script.Parent.Carry)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Missions = require(script.Parent.Missions)
local Pass = require(script.Parent.Pass)
local Rewards = require(script.Parent.Rewards)
local Upgrades = require(script.Parent.Upgrades)
local Remotes = ReplicatedStorage.Remotes

local Rebirth = {}

-- Sin esperas dentro: o se hace entero o no se hace.
function Rebirth.request(player)
	local data, base = Data.get(player), Bases.of(player)
	if not data or not base then
		return
	end
	if data.Coins < Economy.rebirthCost(Config.Rebirth, data.Rebirths) then
		Remotes.Notice:FireClient(player, "Te faltan monedas para renacer", "bad")
		return
	end
	if Carry.isCarrying(player) then
		Remotes.Notice:FireClient(player, "Antes entrega el monstruo que llevas", "bad")
		return
	end

	Bases.clear(base)
	data.Rebirths += 1
	data.Coins = 0
	data.Net = 1
	data.Slots = Config.StartSlots
	data.Speed = 0
	data.Monsters = table.create(#base.slots, "")
	Bases.refresh(base)
	Upgrades.apply(player)
	Coins.publish(player)
	Data.saveSoon(player)
	Remotes.Notice:FireClient(
		player,
		"¡Has renacido! Ingresos " .. Economy.times(Config.Rebirth, data.Rebirths),
		"good"
	)
	Rewards.onRebirth(player)
	Pass.addXp(player, Config.Pass.Xp.Rebirth)
	Missions.add(player, "Rebirth")
end

return Rebirth
