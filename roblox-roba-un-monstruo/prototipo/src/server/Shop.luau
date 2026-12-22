-- Tienda con Robux: bolsas de monedas (productos) e ingresos dobles (pase de juego).
-- Con monedas se abren cajas al azar: donde Roblox restringe los premios al azar de pago, no se venden.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Pass = require(script.Parent.Pass)
local Remotes = ReplicatedStorage.Remotes

local Shop = {}
local MAX_RECEIPTS = 100

local function allowed(player)
	for attempt = 1, 3 do
		local ok, policy = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(player)
		end)
		if ok then
			return not policy.ArePaidRandomItemsRestricted
		end
		task.wait(attempt * 3)
	end
	return RunService:IsStudio() -- ante la duda, no se vende
end

local function addCoins(player, pack)
	Coins.add(player, pack.Coins)
	Remotes.Notice:FireClient(player, "🛒 ¡Gracias! +" .. Economy.format(pack.Coins) .. " monedas", "good")
end

-- Puede tardar.
function Shop.setup(player)
	local ok = allowed(player)
	if player.Parent then
		player:SetAttribute("CoinShop", ok)
	end
	local id = Config.Shop.Double.GamePassId
	if id ~= 0 and Pass.owns(player, id) and player.Parent then
		player:SetAttribute("DoubleCoins", true)
	end
end

-- `what`: número de bolsa o "Double".
function Shop.buy(player, what)
	if not Data.get(player) then
		return
	elseif player:GetAttribute("CoinShop") ~= true then
		Remotes.Notice:FireClient(player, "La tienda de monedas no está disponible para tu cuenta", "bad")
		return
	end
	local double = what == "Double"
	local pack = if type(what) == "number" then Config.Shop.Packs[what] else nil
	if not double and not pack or double and player:GetAttribute("DoubleCoins") then
		return
	end
	local id = if double then Config.Shop.Double.GamePassId else pack.ProductId
	if id ~= 0 then
		if double then
			MarketplaceService:PromptGamePassPurchase(player, id)
		else
			MarketplaceService:PromptProductPurchase(player, id)
		end
	elseif not RunService:IsStudio() then
		Remotes.Notice:FireClient(player, "Aún no está a la venta", "bad")
	elseif double then
		player:SetAttribute("DoubleCoins", true)
		Remotes.Notice:FireClient(player, "Prueba en Studio: ingresos ×2 gratis", "good")
	else
		addCoins(player, pack)
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
	if purchased and id ~= 0 and id == Config.Shop.Double.GamePassId then
		player:SetAttribute("DoubleCoins", true)
		Remotes.Notice:FireClient(player, "🛒 ¡Gracias! Ingresos ×2 para siempre", "good")
	end
end)

-- Roblox repite el aviso hasta que se confirma. Solo se confirma con la partida ya guardada,
-- y el número de compra evita dar las monedas dos veces.
MarketplaceService.ProcessReceipt = function(receipt)
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local data = player and Data.get(player)
	if not data then
		return later
	end
	if not table.find(data.Receipts, receipt.PurchaseId) then
		local pack = nil
		for _, option in Config.Shop.Packs do
			if option.ProductId ~= 0 and option.ProductId == receipt.ProductId then
				pack = option
			end
		end
		if not pack then
			warn("[Tienda] Producto desconocido: " .. tostring(receipt.ProductId))
			return later
		end
		table.insert(data.Receipts, receipt.PurchaseId)
		if #data.Receipts > MAX_RECEIPTS then
			table.remove(data.Receipts, 1)
		end
		addCoins(player, pack)
	end
	return if Data.saveNow(player) then Enum.ProductPurchaseDecision.PurchaseGranted else later
end

return Shop
