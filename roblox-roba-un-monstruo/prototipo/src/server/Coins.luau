-- Ingresos por segundo, ventas y compra de redes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Bases = require(script.Parent.Bases)
local Data = require(script.Parent.Data)
local Remotes = ReplicatedStorage.Remotes

local Coins = {}

-- Los atributos solo sirven para mostrarlos: el valor real está en Data.
local function publish(player, data)
	player:SetAttribute("Coins", data.Coins)
	player:SetAttribute("Net", data.Net)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Monedas.Value = data.Coins
	end
end

function Coins.setup(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local value = Instance.new("IntValue")
	value.Name = "Monedas"
	value.Parent = stats
	stats.Parent = player
	player:SetAttribute("NoSave", not Data.canSave(player))
	publish(player, Data.get(player))
end

function Coins.add(player, amount)
	local data = Data.get(player)
	if data then
		data.Coins += amount
		publish(player, data)
	end
end

function Coins.net(player)
	local data = Data.get(player)
	return if data then data.Net else 0
end

function Coins.buyNet(player)
	local data = Data.get(player)
	local nextNet = data and Config.Nets[data.Net + 1]
	if not nextNet then
		return
	end
	if data.Coins < nextNet.Cost then
		Remotes.Notice:FireClient(player, "Te faltan monedas para la red " .. data.Net + 1, "bad")
		return
	end
	data.Coins -= nextNet.Cost
	data.Net += 1
	publish(player, data)
	Data.saveSoon(player)
	Remotes.Notice:FireClient(player, "¡Red " .. data.Net .. "! Ya puedes cazar en: " .. nextNet.Zone, "good")
end

-- Llamar cada segundo. Un monstruo que está siendo robado no produce.
function Coins.step()
	for _, player in Players:GetPlayers() do
		local base = Bases.of(player)
		if base and Data.get(player) then
			local income = 0
			for _, monster in base.monsters do
				if monster.state == "Home" then
					income += Config.Rarities[monster.rarity].Income
				end
			end
			player:SetAttribute("Income", income)
			Coins.add(player, income)
		end
	end
end

return Coins
