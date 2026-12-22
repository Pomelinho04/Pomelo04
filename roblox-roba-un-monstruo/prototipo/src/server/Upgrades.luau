-- Mejoras por niveles: velocidad y robar más rápido. No se pierden al renacer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Remotes = ReplicatedStorage.Remotes

local Upgrades = {}
local MESSAGES = { Speed = "👟 ¡Corres más! Nivel ", Steal = "🖐 ¡Robas más rápido! Nivel " }

function Upgrades.walkSpeed(player)
	local data = Data.get(player)
	return Config.WalkSpeed + (if data then data.Speed else 0) * Config.Upgrades.Speed.Step
end

function Upgrades.buy(player, kind)
	local data, rule = Data.get(player), Config.Upgrades[kind]
	if not data or data[kind] >= rule.Max then
		return
	end
	local cost = Economy.upgradeCost(rule, data[kind])
	if data.Coins < cost then
		Remotes.Notice:FireClient(player, "Te faltan monedas para esta mejora", "bad")
		return
	end
	data.Coins -= cost
	data[kind] += 1
	Coins.publish(player)
	Data.saveSoon(player)
	Remotes.Notice:FireClient(player, MESSAGES[kind] .. data[kind], "good")
end

return Upgrades
