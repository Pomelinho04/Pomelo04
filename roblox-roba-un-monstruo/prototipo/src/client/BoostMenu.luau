-- Ventana para mejorar los monstruos de tu base: ×2, ×5, ×10 y ×30.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer

local BoostMenu = {}

function BoostMenu.start(gui)
	local window, toggle = Ui.window(gui, "⬆️ Mejorar")
	local panel = window :: Frame
	Ui.text({ Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 18), Text = "La mejora va con el monstruo: si te lo roban, se la llevan. Al renacer se pierde.", TextColor3 = Ui.MUTED, ZIndex = 5 }, 13, panel)
	local empty = Ui.text({ Position = UDim2.new(0, 30, 0.4, 0), Size = UDim2.new(1, -60, 0, 44), Text = "Aún no tienes monstruos. ¡Captura uno!", TextColor3 = Ui.MUTED, ZIndex = 5, Visible = false }, 20, panel)
	local grid = Ui.make("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 70),
		Size = UDim2.new(1, -24, 1, -80),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
	}, panel)
	Ui.make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, grid)
	Ui.make("UIGridLayout", { CellSize = UDim2.fromOffset(176, 172), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)

	local cards = {} -- [hueco]
	local function newCard(slot)
		local frame = Ui.frame({ LayoutOrder = slot, ZIndex = 4 }, 10, grid)
		local card = {
			frame = frame,
			entry = "",
			edge = Ui.stroke(frame, Ui.SOFT, 2),
			picture = Ui.picture({ Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 76), ZIndex = 5 }, frame),
			level = Ui.text({ Position = UDim2.new(1, -56, 0, 6), Size = UDim2.fromOffset(48, 24), TextColor3 = Ui.GOLD, ZIndex = 6 }, 22, frame),
			name = Ui.text({ Position = UDim2.fromOffset(6, 82), Size = UDim2.new(1, -12, 0, 18), ZIndex = 5 }, 14, frame),
			income = Ui.text({ Position = UDim2.fromOffset(6, 101), Size = UDim2.new(1, -12, 0, 17), TextColor3 = Color3.fromRGB(120, 230, 140), ZIndex = 5 }, 14, frame),
			button = Ui.button({ Position = UDim2.new(0, 8, 1, -46), Size = UDim2.new(1, -16, 0, 38), ZIndex = 5 }, 9, 16, frame),
		}
		card.button.Activated:Connect(function()
			Remotes.BoostMonster:FireServer(slot, card.entry)
		end)
		cards[slot] = card
		return card
	end

	local function refresh()
		if not panel.Visible then
			return
		end
		local coins = player:GetAttribute("Coins") or 0
		local seen = {}
		for _, part in CollectionService:GetTagged("Monstruo") do
			if part:GetAttribute("OwnerId") ~= player.UserId then
				continue
			end
			local slot, level = part:GetAttribute("Slot"), part:GetAttribute("Level")
			local species, rarity, variant = part:GetAttribute("Species"), part:GetAttribute("Rarity"), part:GetAttribute("Variant")
			local card = cards[slot] or newCard(slot)
			seen[slot] = true
			card.frame.Visible = true
			card.entry = Economy.entry(Config, species, variant, level)
			local color = Color3.fromHex(if variant ~= "" then Config.Variants[variant].Color else Config.Rarities[rarity].Color)
			card.edge.Color, card.name.TextColor3 = color, color
			card.name.Text = Economy.monsterName(Config, species, variant)
			card.picture.set("Monster", Economy.entry(Config, species, variant, 0), true)
			card.level.Text = "×" .. Economy.boost(Config, level)

			local income = Economy.monsterIncome(Config, rarity, variant, level)
			local cost = Economy.boostCost(Config, rarity, variant, level)
			if part:GetAttribute("State") ~= "Home" then
				card.income.Text = "¡Te lo están robando!"
				card.button.Text, card.button.BackgroundColor3 = "🔥", Ui.RED
			elseif cost then
				card.income.Text = "+" .. Economy.format(income) .. " → +" .. Economy.format(Economy.monsterIncome(Config, rarity, variant, level + 1)) .. "/s"
				card.button.Text = "×" .. Economy.boost(Config, level + 1) .. "  ·  💰 " .. Economy.format(cost)
				card.button.BackgroundColor3 = if coins >= cost then Ui.GREEN else Ui.SOFT
			else
				card.income.Text = "+" .. Economy.format(income) .. "/s"
				card.button.Text, card.button.BackgroundColor3 = "✔ Al máximo", Ui.SOFT
			end
		end
		for slot, card in cards do
			if not seen[slot] then
				card.frame.Visible = false
			end
		end
		empty.Visible = next(seen) == nil
	end
	-- Las monedas cambian cada segundo: con eso basta para que esté al día.
	for _, name in { "Coins", "HasMonsters" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	panel:GetPropertyChangedSignal("Visible"):Connect(refresh)
	return toggle
end

return BoostMenu
