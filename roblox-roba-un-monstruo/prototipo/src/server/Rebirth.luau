-- Renacer: se pierde casi todo a cambio de más ingresos para siempre.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Bases = require(script.Parent.Bases)
local Carry = require(script.Parent.Carry)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Pass = require(script.Parent.Pass)
local Rewards = require(script.Parent.Rewards)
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

	local kept, favorites = {}, {}
	for i, slot in data.Favorites do
		kept[i] = data.Monsters[slot]
		favorites[i] = i
	end

	Bases.clear(base)
	data.Rebirths += 1
	data.Coins = 0
	data.Net = 1
	-- Con pisos construidos, los huecos ya son para siempre.
	if data.Slots <= Config.GroundSlots then
		data.Slots = Config.StartSlots
	end
	data.Favorites = favorites
	Bases.restore(base, kept)
	Coins.publish(player)
	Data.saveSoon(player)
	Remotes.Notice:FireClient(
		player,
		"¡Has renacido! Ingresos " .. Economy.times(Config.Rebirth, data.Rebirths),
		"good"
	)
	Rewards.onRebirth(player)
	Pass.addXp(player, Config.Pass.Xp.Rebirth)
end

return Rebirth
