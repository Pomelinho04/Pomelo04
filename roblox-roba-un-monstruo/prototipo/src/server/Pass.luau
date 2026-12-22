-- Pase de batalla: experiencia, niveles y lado premium (un pase de juego de Roblox).
-- Los premios se entregan solos al subir de nivel. Al comprar el premium llegan los ya alcanzados.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Prizes = require(ReplicatedStorage.Shared.Prizes)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Rewards = require(script.Parent.Rewards)
local Remotes = ReplicatedStorage.Remotes

local Pass = {}

local function deliver(player)
	local data = Data.get(player)
	if not data then
		return
	end
	local level = Prizes.level(data.PassXp, Config.Pass.XpStep)
	while data.PassFree < level do
		data.PassFree += 1
		Rewards.grant(player, Prizes.Pass[data.PassFree].Free, "Pase, nivel " .. data.PassFree)
	end
	if player:GetAttribute("PassOwned") then
		while data.PassPaid < level do
			data.PassPaid += 1
			Rewards.grant(player, Prizes.Pass[data.PassPaid].Paid, "Pase premium, nivel " .. data.PassPaid)
		end
	end
	Coins.publish(player)
end

local function unlock(player)
	player:SetAttribute("PassOwned", true)
	deliver(player)
end

function Pass.addXp(player, amount)
	local data = Data.get(player)
	if data then
		data.PassXp += amount
		deliver(player)
	end
end

-- Al entregar un monstruo en la base.
function Pass.onDelivered(player, rarity, fromPlayer)
	local xp = Config.Pass.Xp
	local tier = table.find(Config.RarityOrder, rarity) or 1
	Pass.addXp(player, xp.Capture + (tier - 1) * xp.PerRarity + (if fromPlayer then xp.Steal else 0))
end

-- Pregunta a Roblox si el jugador tiene un pase de juego. Puede tardar.
function Pass.owns(player, id)
	for attempt = 1, 4 do
		local ok, owned = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, id)
		end)
		if ok then
			return owned
		end
		task.wait(attempt * 5)
	end
	return false
end

function Pass.setup(player)
	deliver(player)
	local id = Config.Pass.GamePassId
	if id ~= 0 and Pass.owns(player, id) and player.Parent then
		unlock(player)
	end
end

function Pass.buy(player)
	if not Data.get(player) or player:GetAttribute("PassOwned") then
		return
	end
	if Config.Pass.GamePassId ~= 0 then
		MarketplaceService:PromptGamePassPurchase(player, Config.Pass.GamePassId)
	elseif RunService:IsStudio() then
		Remotes.Notice:FireClient(player, "Prueba en Studio: premium activado gratis", "good")
		unlock(player)
	else
		Remotes.Notice:FireClient(player, "El pase premium aún no está a la venta", "bad")
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
	if purchased and id == Config.Pass.GamePassId and id ~= 0 then
		unlock(player)
	end
end)

return Pass
