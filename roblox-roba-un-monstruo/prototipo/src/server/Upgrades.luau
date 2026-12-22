-- Mejoras por niveles: velocidad y robar más rápido. Se pierden al renacer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Remotes = ReplicatedStorage.Remotes

local Upgrades = {}

function Upgrades.walkSpeed(player)
	local data = Data.get(player)
	return Config.WalkSpeed + (if data then data.Speed else 0) * Config.Upgrades.Speed.Step
end

-- El cliente también la fija (por el sprint); esto la deja bien en el servidor.
function Upgrades.apply(player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = Upgrades.walkSpeed(player)
	end
end

function Upgrades.buy(player, kind)
	local data, rule = Data.get(player), Config.Upgrades[kind]
	if not data or data[kind] >= rule.Max then
		return
	end
	local cost = Economy.upgradeCost(rule, data[kind])
	if data.Coins < cost then
		return
	end
	data.Coins -= cost
	data[kind] += 1
	Coins.publish(player)
	Data.saveSoon(player)
	local value = Economy.upgradeText(kind, Config, data[kind])
	if kind == "Speed" then
		Upgrades.apply(player)
		Remotes.Notice:FireClient(player, "👟 ¡Más rápido! Velocidad " .. value, "good")
	else
		Remotes.Notice:FireClient(player, "🖐 Ahora robas en " .. value, "good")
	end
end

return Upgrades
