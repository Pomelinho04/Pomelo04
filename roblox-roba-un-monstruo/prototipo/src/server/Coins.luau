-- Ingresos por segundo, ventas y compra de redes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Bases = require(script.Parent.Bases)
local Data = require(script.Parent.Data)
local Night = require(script.Parent.Night)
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
	player:SetAttribute("Bat", data.Bat)
	player:SetAttribute("Bats", table.concat(data.Bats, ","))
	player:SetAttribute("Aura", data.Aura)
	player:SetAttribute("Auras", table.concat(data.Auras, ","))
	player:SetAttribute("Index", table.concat(data.Index, ","))
	player:SetAttribute("PassXp", data.PassXp)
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
		return
	end
	data.Coins -= cost
	data.Slots += 1
	Coins.publish(player)
	Bases.refresh(Bases.of(player))
	Data.saveSoon(player)
	Remotes.Notice:FireClient(player, (if data.Slots > Config.GroundSlots then "¡Nuevo trozo de piso! " else "") .. "Ya tienes " .. data.Slots .. " huecos", "good")
end

-- Lo que le cuesta capturar un salvaje. Con la base vacía, los comunes son gratis: así nadie se queda atascado.
function Coins.captureCost(player, monster)
	local base = Bases.of(player)
	if monster.rarity == Config.RarityOrder[1] and monster.variant == "" and base and next(base.monsters) == nil then
		return 0
	end
	return Economy.captureCost(Config, monster.rarity, monster.variant)
end

-- Lo que se gana al vender un monstruo.
function Coins.salePrice(player, monster)
	local data = Data.get(player)
	local bonus = Economy.multiplier(Config.Rebirth, if data then data.Rebirths else 0)
	return math.floor(Economy.monsterIncome(Config, monster.rarity, monster.variant, monster.level) * Config.SellSeconds * bonus)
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
					income += Economy.monsterIncome(Config, monster.rarity, monster.variant, monster.level)
				end
			end
			income = math.floor(income * Economy.multiplier(Config.Rebirth, data.Rebirths) * (if player:GetAttribute("DoubleCoins") then 2 else 1) * Economy.friendBonus(Config.Friends, player:GetAttribute("Friends") or 0) * Night.bonus())
			player:SetAttribute("Income", income)
			Coins.add(player, income)
		end
	end
end

return Coins
