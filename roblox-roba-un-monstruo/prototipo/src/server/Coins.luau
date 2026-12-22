-- Ingresos por segundo, ventas y compra de redes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Bases = require(script.Parent.Bases)
local Data = require(script.Parent.Data)
local Remotes = ReplicatedStorage.Remotes

local Coins = {}

-- Los atributos solo sirven para mostrarlos: el valor real está en Data.
function Coins.publish(player)
	local data = Data.get(player)
	player:SetAttribute("Coins", data.Coins)
	player:SetAttribute("Net", data.Net)
	player:SetAttribute("Slots", data.Slots)
	player:SetAttribute("Rebirths", data.Rebirths)
	player:SetAttribute("Speed", data.Speed)
	player:SetAttribute("Steal", data.Steal)
	player:SetAttribute("Bat", data.Bat)
	player:SetAttribute("Bats", table.concat(data.Bats, ","))
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Monedas.Value = data.Coins
		stats.Renaceres.Value = data.Rebirths
	end
end

function Coins.setup(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, name in { "Monedas", "Renaceres" } do
		local value = Instance.new("IntValue")
		value.Name = name
		value.Parent = stats
	end
	stats.Parent = player
	player:SetAttribute("NoSave", not Data.canSave(player))
	Coins.publish(player)
end

function Coins.add(player, amount)
	local data = Data.get(player)
	if data then
		data.Coins += amount
		Coins.publish(player)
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
	Coins.publish(player)
	Data.saveSoon(player)
	Remotes.Notice:FireClient(player, "¡Red " .. data.Net .. "! Ya puedes cazar en: " .. nextNet.Zone, "good")
end

function Coins.buySlot(player)
	local data = Data.get(player)
	local cost = data and Config.SlotCosts[data.Slots - Config.StartSlots + 1]
	if not cost then
		return
	end
	if data.Coins < cost then
		Remotes.Notice:FireClient(player, "Te faltan monedas para otro hueco", "bad")
		return
	end
	data.Coins -= cost
	data.Slots += 1
	Coins.publish(player)
	Bases.refresh(Bases.of(player))
	Data.saveSoon(player)
	Remotes.Notice:FireClient(player, (if data.Slots > Config.GroundSlots then "¡Nuevo trozo de piso! " else "") .. "Ya tienes " .. data.Slots .. " huecos", "good")
end

-- Lo que se gana al vender un monstruo.
function Coins.salePrice(player, rarity)
	local data = Data.get(player)
	local bonus = Economy.multiplier(Config.Rebirth, if data then data.Rebirths else 0)
	return math.floor(Config.Rarities[rarity].Income * Config.SellSeconds * bonus)
end

-- Llamar cada segundo. Un monstruo que está siendo robado no produce.
function Coins.step()
	for _, player in Players:GetPlayers() do
		local base = Bases.of(player)
		local data = Data.get(player)
		if base and data then
			local income = 0
			for _, monster in base.monsters do
				if monster.state == "Home" then
					income += Config.Rarities[monster.rarity].Income
				end
			end
			income = math.floor(income * Economy.multiplier(Config.Rebirth, data.Rebirths))
			player:SetAttribute("Income", income)
			Coins.add(player, income)
		end
	end
end

return Coins
