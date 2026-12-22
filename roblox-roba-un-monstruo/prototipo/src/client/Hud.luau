-- Tarjeta de monedas y botones de la izquierda.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Auras = require(Shared:WaitForChild("Auras"))
local Bats = require(Shared:WaitForChild("Bats"))
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Prizes = require(Shared:WaitForChild("Prizes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local Hud = {}
local refresh = nil
local shownCoins = 0
local coinsText = nil

local function count(list)
	return if list and list ~= "" then #string.split(list, ",") else 0
end

function Hud.start(gui, onCollection, onPass)
	local left = Enum.TextXAlignment.Left
	local card = Ui.frame({ Position = UDim2.new(0, 12, 0.16, 0), Size = UDim2.fromOffset(212, 96), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.12 }, 14, gui)
	Ui.stroke(card, Ui.GOLD, 2)
	-- Moneda dibujada
	local coin = Ui.frame({ Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Ui.GOLD }, 20, card)
	local inner = Ui.frame({ Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.fromRGB(240, 165, 30) }, 15, coin)
	Ui.text({ Size = UDim2.fromScale(1, 1), Text = "$", TextColor3 = Color3.fromRGB(255, 240, 170) }, 24, inner)
	coinsText = Ui.text({ Position = UDim2.fromOffset(58, 6), Size = UDim2.new(1, -66, 0, 28), TextXAlignment = left, Font = Enum.Font.GothamBlack, Text = "0" }, 28, card)
	local income = Ui.text({ Position = UDim2.fromOffset(58, 34), Size = UDim2.new(1, -66, 0, 17), TextXAlignment = left, TextColor3 = Color3.fromRGB(120, 230, 140) }, 15, card)
	local goal = Ui.text({ Position = UDim2.fromOffset(12, 57), Size = UDim2.new(1, -24, 0, 15), TextXAlignment = left, TextColor3 = Ui.MUTED }, 13, card)
	local setGoal = Ui.bar({ Position = UDim2.fromOffset(12, 77), Size = UDim2.new(1, -24, 0, 9) }, Ui.GOLD, card)

	local function tile(x, icon, name, color, action)
		local button = Ui.button({ Position = UDim2.new(0, x, 0.16, 104), Size = UDim2.fromOffset(102, 52), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.12 }, 12, 18, gui)
		Ui.stroke(button, color, 2)
		Ui.text({ Position = UDim2.fromOffset(6, 9), Size = UDim2.fromOffset(32, 34), Text = icon }, 28, button)
		Ui.text({ Position = UDim2.fromOffset(40, 7), Size = UDim2.new(1, -44, 0, 20), TextXAlignment = left, Text = name }, 15, button)
		button.Activated:Connect(action)
		return Ui.text({ Position = UDim2.fromOffset(40, 27), Size = UDim2.new(1, -44, 0, 16), TextXAlignment = left, TextColor3 = Ui.MUTED }, 13, button)
	end
	local collection = tile(12, "🏏", "Skins", Color3.fromRGB(92, 200, 255), onCollection)
	local pass = tile(122, "🎟️", "Pase", Ui.PURPLE, onPass)

	refresh = function()
		local coins = player:GetAttribute("Coins")
		if coins == nil then
			return -- todavía cargando la partida
		end
		local rebirths = player:GetAttribute("Rebirths") or 0
		income.Text = "+" .. Economy.format(player:GetAttribute("Income") or 0) .. "/s"
			.. (if rebirths > 0 then "  ·  " .. Economy.times(Config.Rebirth, rebirths) else "")
		local nextNet = Config.Nets[(player:GetAttribute("Net") or 1) + 1]
		local cost = if nextNet then nextNet.Cost else Economy.rebirthCost(Config.Rebirth, rebirths)
		goal.Text = (if nextNet then "Red " .. nextNet.Zone else "Renacer")
			.. (if coins >= cost then ": ¡ya puedes!" else ": " .. Economy.format(coins) .. " / " .. Economy.format(cost))
		setGoal(coins / cost)
		collection.Text = count(player:GetAttribute("Bats")) + count(player:GetAttribute("Auras")) .. " / " .. #Bats.Order + #Auras.Order
		pass.Text = "Nivel " .. (Prizes.level(player:GetAttribute("PassXp") or 0, Config.Pass.XpStep))
	end
	for _, name in { "Coins", "Income", "Net", "Rebirths", "Bats", "Auras", "PassXp" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
end

-- El número sube o baja contando, en vez de saltar.
function Hud.step(dt)
	local coins = player:GetAttribute("Coins")
	if coins and coinsText and coins ~= shownCoins then
		shownCoins += (coins - shownCoins) * math.min(dt * 10, 1)
		if math.abs(coins - shownCoins) < 1 then
			shownCoins = coins
		end
		coinsText.Text = Economy.format(shownCoins)
	end
end

return Hud
