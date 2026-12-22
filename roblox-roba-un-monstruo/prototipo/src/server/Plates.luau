-- Placas del suelo de la base: se activan al pisarlas. Hay que salir y volver a pisar para repetir.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Bases = require(script.Parent.Bases)
local Carry = require(script.Parent.Carry)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Upgrades = require(script.Parent.Upgrades)
local Remotes = ReplicatedStorage.Remotes

local Plates = {}
local standing = {} -- [Player] = tipo de placa que pisa

local function offerRebirth(player)
	local data = Data.get(player)
	local missing = Economy.rebirthCost(Config.Rebirth, data.Rebirths) - data.Coins
	if missing > 0 then
		Remotes.Notice:FireClient(player, "Para renacer te faltan " .. Economy.format(missing) .. " monedas", "bad")
	else
		Remotes.RebirthOffer:FireClient(player, true)
	end
end

local ACTIONS = {
	Red = Coins.buyNet,
	Hueco = Coins.buySlot,
	Velocidad = function(player)
		Upgrades.buy(player, "Speed")
	end,
	Robo = function(player)
		Upgrades.buy(player, "Steal")
	end,
	Cerrojo = Bases.lock,
	Renacer = offerRebirth,
}

local function plateUnder(player)
	local base = Bases.of(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not base or not root or not Data.get(player) then
		return nil
	end
	local half = Config.Map.PlateSize / 2
	for kind, plate in base.plates do
		local offset = root.Position - plate.Position
		if math.abs(offset.X) <= half and math.abs(offset.Z) <= half and offset.Y < 6 then
			return kind
		end
	end
	return nil
end

function Plates.isOn(player, kind)
	return standing[player] == kind
end

function Plates.step()
	for _, player in Players:GetPlayers() do
		local kind = plateUnder(player)
		local before = standing[player]
		if kind ~= before then
			standing[player] = kind
			if before == "Renacer" then
				Remotes.RebirthOffer:FireClient(player, false)
			end
			if kind and not Carry.isCarrying(player) then
				ACTIONS[kind](player)
			end
		end
	end
end

function Plates.forget(player)
	standing[player] = nil
end

return Plates
