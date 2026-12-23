-- Tarjeta de monedas y botones de la izquierda.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Auras = require(Shared:WaitForChild("Auras"))
local Bats = require(Shared:WaitForChild("Bats"))
local Climate = require(Shared:WaitForChild("Climate"))
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Prizes = require(Shared:WaitForChild("Prizes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local Hud = {}
local refresh = nil
local shownCoins = 0
local coinsText = nil
local eventText, eventEdge, bossText, bossEdge = nil, nil, nil, nil

local function count(list)
	return if list and list ~= "" then #string.split(list, ",") else 0
end

function Hud.start(gui, open)
	local left = Enum.TextXAlignment.Left
	-- Todo va en una columna, para encogerla entera en el móvil
	local column = Ui.make("Frame", { AnchorPoint = Vector2.new(0, 0.12), Position = UDim2.fromScale(0, 0.16), Size = UDim2.fromOffset(236, 294), BackgroundTransparency = 1 }, gui)
	Ui.shrink(column, 0.7)
	-- Cuánto falta para el siguiente evento y para el siguiente jefe
	local function timer(x)
		local frame = Ui.frame({ Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(102, 28), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.12 }, 9, column)
		return Ui.text({ Position = UDim2.fromOffset(5, 4), Size = UDim2.new(1, -10, 1, -8) }, 14, frame), Ui.stroke(frame, Ui.SOFT, 2)
	end
	eventText, eventEdge = timer(12)
	bossText, bossEdge = timer(122)
	local card = Ui.frame({ Position = UDim2.fromOffset(12, 34), Size = UDim2.fromOffset(212, 96), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.12 }, 14, column)
	Ui.stroke(card, Ui.GOLD, 2)
	-- Moneda dibujada
	local coin = Ui.frame({ Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Ui.GOLD }, 20, card)
	local inner = Ui.frame({ Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.fromRGB(240, 165, 30) }, 15, coin)
	Ui.text({ Size = UDim2.fromScale(1, 1), Text = "$", TextColor3 = Color3.fromRGB(255, 240, 170) }, 24, inner)
	coinsText = Ui.text({ Position = UDim2.fromOffset(58, 6), Size = UDim2.new(1, -66, 0, 28), TextXAlignment = left, Font = Enum.Font.GothamBlack, Text = "0" }, 28, card)
	local income = Ui.text({ Position = UDim2.fromOffset(58, 34), Size = UDim2.new(1, -66, 0, 17), TextXAlignment = left, TextColor3 = Color3.fromRGB(120, 230, 140) }, 15, card)
	local goal = Ui.text({ Position = UDim2.fromOffset(12, 57), Size = UDim2.new(1, -24, 0, 15), TextXAlignment = left, TextColor3 = Ui.MUTED }, 13, card)
	local setGoal = Ui.bar({ Position = UDim2.fromOffset(12, 77), Size = UDim2.new(1, -24, 0, 9) }, Ui.GOLD, card)

	local function tile(x, y, icon, name, color, action)
		local button = Ui.button({ Position = UDim2.fromOffset(x, y + 34), Size = UDim2.fromOffset(102, 52), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.12 }, 12, 18, column)
		Ui.stroke(button, color, 2)
		Ui.text({ Position = UDim2.fromOffset(6, 9), Size = UDim2.fromOffset(32, 34), Text = icon }, 28, button)
		Ui.text({ Position = UDim2.fromOffset(40, 7), Size = UDim2.new(1, -44, 0, 20), TextXAlignment = left, Text = name }, 15, button)
		button.Activated:Connect(action)
		return Ui.text({ Position = UDim2.fromOffset(40, 27), Size = UDim2.new(1, -44, 0, 16), TextXAlignment = left, TextColor3 = Ui.MUTED }, 13, button)
	end
	local collection = tile(12, 104, "🏏", "Skins", Color3.fromRGB(92, 200, 255), open.Skins)
	local pass = tile(122, 104, "🎟️", "Pase", Ui.PURPLE, open.Pass)
	tile(12, 164, "🛒", "Tienda", Ui.GREEN, open.Shop).Text = "Robux"
	local index = tile(122, 164, "📖", "Índice", Color3.fromRGB(255, 140, 80), open.Index)

	-- Ancho y más bajo, para no tapar la zona del pulgar en el móvil
	local upgrade = Ui.button({ Position = UDim2.fromOffset(12, 258), Size = UDim2.fromOffset(212, 36), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.12, Text = "⬆️ Mejorar monstruos" }, 12, 16, column)
	Ui.stroke(upgrade, Color3.fromRGB(120, 230, 140), 2)
	upgrade.Activated:Connect(open.Boost)

	refresh = function()
		local coins = player:GetAttribute("Coins")
		if coins == nil then
			return -- todavía cargando la partida
		end
		local rebirths = player:GetAttribute("Rebirths") or 0
		local friends = player:GetAttribute("Friends") or 0
		income.Text = "+" .. Economy.format(player:GetAttribute("Income") or 0) .. "/s"
			.. (if rebirths > 0 then " · " .. Economy.times(Config.Rebirth, rebirths) else "")
			.. (if friends > 0 then " · 👥+" .. math.round((Economy.friendBonus(Config.Friends, friends) - 1) * 100) .. "%" else "")
		local nextNet = Config.Nets[(player:GetAttribute("Net") or 1) + 1]
		local cost = if nextNet then nextNet.Cost else Economy.rebirthCost(Config.Rebirth, rebirths)
		goal.Text = (if nextNet then "Red " .. nextNet.Zone else "Renacer")
			.. (if coins >= cost then ": ¡ya puedes!" else ": " .. Economy.format(coins) .. " / " .. Economy.format(cost))
		setGoal(coins / cost)
		collection.Text = count(player:GetAttribute("Bats")) + count(player:GetAttribute("Auras")) .. " / " .. #Bats.Order + #Auras.Order
		-- Los arcoíris no cuentan para el total: tener uno ya es un milagro.
		local _, rainbows = string.gsub(player:GetAttribute("Index") or "", "%^", "")
		index.Text = count(player:GetAttribute("Index")) - rainbows .. " / " .. #Config.SpeciesOrder * 2
		pass.Text = "Nivel " .. (Prizes.level(player:GetAttribute("PassXp") or 0, Config.Pass.XpStep))
	end
	for _, name in { "Coins", "Income", "Net", "Rebirths", "Bats", "Auras", "Index", "PassXp", "Friends" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
end

local function stepEvent()
	local now = workspace:GetServerTimeNow()
	local info = Climate.Kinds[workspace:GetAttribute("Weather") or ""]
	local startAt = workspace:GetAttribute(if info then "WeatherStart" else "WeatherNext")
	if not eventText or not startAt then
		return
	end
	local function clock(at)
		local left = math.max(math.ceil(at - now), 0)
		return string.format("%d:%02d", left // 60, left % 60)
	end
	-- El nombre del evento ya sale en el cartel de arriba.
	local active = info and now >= startAt
	local text = (if info then info.Icon .. " " else "⏳ Evento ") .. clock(if active then workspace:GetAttribute("WeatherEnd") else startAt)
	if eventText.Text ~= text then
		eventText.Text = text
		eventEdge.Color = if info then Color3.fromHex(info.Color) else Ui.SOFT
	end
	local boss = workspace:FindFirstChild("Jefe")
	text = if boss then "👹 ¡AHORA!" else "👹 Jefe " .. clock(workspace:GetAttribute("BossNext") or now)
	if bossText.Text ~= text then
		bossText.Text = text
		bossEdge.Color = if boss then Color3.fromRGB(192, 44, 255) else Ui.SOFT
	end
end

-- El número sube o baja contando, en vez de saltar.
function Hud.step(dt)
	stepEvent()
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
