-- Ventana de la tienda con Robux. El servidor comprueba y entrega; aquí solo se pide.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer

local ShopMenu = {}

function ShopMenu.start(gui)
	local panel, toggle = Ui.window(gui, "🛒 Tienda")
	local function card(position, size, color)
		local frame = Ui.frame({ Position = position, Size = size, ZIndex = 4 }, 12, panel)
		Ui.stroke(frame, color, 2)
		return frame
	end
	local function price(properties, robux, parent, id, action)
		local button = Ui.button(properties, 10, 17, parent)
		button.BackgroundColor3 = Ui.GREEN
		button.Text = robux .. " Robux"
		if Ui.forSale(id) then
			button.Activated:Connect(action)
		else
			button.Text = "Próximamente"
			button.BackgroundColor3 = Ui.SOFT
		end
		return button
	end
	-- El precio que cobra Roblox manda sobre el de Config.
	local function realPrice(button, id, kind)
		if id ~= 0 then
			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfoAsync(id, kind)
				end)
				if ok and info.PriceInRobux then
					button.Text = info.PriceInRobux .. " Robux"
				end
			end)
		end
	end

	local coinCards = {}
	for i, pack in Config.Shop.Packs do
		local third = 1 / #Config.Shop.Packs
		local frame = card(UDim2.new((i - 1) * third, 12, 0, 50), UDim2.new(third, -18, 0.55, -40), Ui.GOLD)
		Ui.text({ Position = UDim2.fromScale(0.05, 0.03), Size = UDim2.fromScale(0.9, 0.38), Text = pack.Icon, ZIndex = 5 }, 72, frame)
		Ui.text({ Position = UDim2.fromScale(0.05, 0.42), Size = UDim2.fromScale(0.9, 0.18), Text = "+" .. Economy.format(pack.Coins), TextColor3 = Ui.GOLD, ZIndex = 5 }, 28, frame)
		Ui.text({ Position = UDim2.fromScale(0.05, 0.6), Size = UDim2.fromScale(0.9, 0.11), Text = pack.Name .. " de monedas", TextColor3 = Ui.MUTED, ZIndex = 5 }, 13, frame)
		local button = price({ Position = UDim2.new(0, 10, 0.75, 0), Size = UDim2.new(1, -20, 0.21, 0), ZIndex = 5 }, pack.Price, frame, pack.ProductId, function()
			Remotes.BuyShop:FireServer(i)
		end)
		realPrice(button, pack.ProductId, Enum.InfoType.Product)
		table.insert(coinCards, frame)
	end

	local function wide(x, icon, title, text, color, robux, id, action)
		local frame = card(UDim2.new(x, 12, 0.55, 20), UDim2.new(0.5, -18, 0.45, -32), color)
		Ui.text({ Position = UDim2.fromScale(0.02, 0.08), Size = UDim2.fromScale(0.24, 0.5), Text = icon, ZIndex = 5 }, 54, frame)
		Ui.text({ Position = UDim2.fromScale(0.27, 0.08), Size = UDim2.fromScale(0.7, 0.24), Text = title, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, 20, frame)
		Ui.text({ Position = UDim2.fromScale(0.27, 0.33), Size = UDim2.fromScale(0.7, 0.27), Text = text, TextColor3 = Ui.MUTED, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, 13, frame)
		return frame, price({ Position = UDim2.new(0, 10, 0.68, 0), Size = UDim2.new(1, -20, 0.26, 0), ZIndex = 5 }, robux, frame, id, action)
	end
	local doubleCard, double = wide(0, "⚡", "Ingresos ×2", "Tus monstruos dan el doble. Para siempre, también al renacer.", Color3.fromRGB(92, 200, 255), Config.Shop.Double.Price, Config.Shop.Double.GamePassId, function()
		Remotes.BuyShop:FireServer("Double")
	end)
	realPrice(double, Config.Shop.Double.GamePassId, Enum.InfoType.GamePass)
	table.insert(coinCards, doubleCard)
	local _, premium = wide(0.5, "👑", "Pase premium", "4 bates y 4 auras, según subes de nivel en el pase.", Ui.GOLD, Config.Pass.Price, Config.Pass.GamePassId, function()
		Remotes.BuyPass:FireServer()
	end)
	realPrice(premium, Config.Pass.GamePassId, Enum.InfoType.GamePass)

	local closed = Ui.text({ Position = UDim2.new(0, 30, 0, 90), Size = UDim2.new(1, -60, 0, 50), Text = "Las monedas no están a la venta para tu cuenta o región", TextColor3 = Ui.MUTED, ZIndex = 5, Visible = false }, 18, panel)
	local function owned(button, name)
		if player:GetAttribute(name) == true then
			button.Text = "✔ Ya lo tienes"
			button.BackgroundColor3 = Ui.SOFT
		end
	end
	local function refresh()
		local open = player:GetAttribute("CoinShop") == true
		for _, frame in coinCards do
			frame.Visible = open
		end
		closed.Visible = not open
		owned(double, "DoubleCoins")
		owned(premium, "PassOwned")
	end
	for _, name in { "CoinShop", "DoubleCoins", "PassOwned" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
	return toggle
end

return ShopMenu
