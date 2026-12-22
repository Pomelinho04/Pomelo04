-- Ventana del índice: los monstruos que has tenido, en dos pestañas: normales y dorados.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Prizes = require(Shared:WaitForChild("Prizes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local IndexMenu = {}
local ORDER = Config.SpeciesOrder
local GOLD = Color3.fromHex(Config.Golden.Color)

function IndexMenu.start(gui)
	local panel, toggle = Ui.window(gui, "📖 Índice")
	local pages = {} -- [dorado] = { tab, grid, reward, cards }
	local shown = false
	local refresh

	for column, golden in { false, true } do
		local prize = if golden then Prizes.Index.Golden else Prizes.Index.Normal
		local kind = if prize.Bat then "Bat" else "Aura"
		local id = prize.Bat or prize.Aura
		local tab = Ui.button({ Position = UDim2.fromOffset(150 + (column - 1) * 172, 12), Size = UDim2.fromOffset(164, 32), ZIndex = 5 }, 10, 15, panel)
		tab.Activated:Connect(function()
			shown = golden
			refresh()
		end)
		local reward = Ui.text({ Position = UDim2.fromOffset(16, 50), Size = UDim2.new(1, -32, 0, 18), TextColor3 = Ui.itemColor(kind, id), ZIndex = 5 }, 14, panel)
		local grid = Ui.make("ScrollingFrame", {
			Position = UDim2.fromOffset(12, 72),
			Size = UDim2.new(1, -24, 1, -82),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 6,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 4,
		}, panel)
		Ui.make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, grid)
		Ui.make("UIGridLayout", { CellSize = UDim2.fromOffset(116, 126), CellPadding = UDim2.fromOffset(7, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local cards = {}
		for i, species in ORDER do
			local info = Config.Rarities[Config.Species[species].Rarity]
			local color = if golden then GOLD else Color3.fromHex(info.Color)
			local card = Ui.frame({ LayoutOrder = i, ZIndex = 4 }, 10, grid)
			cards[species] = {
				info = info,
				color = color,
				edge = Ui.stroke(card, color, 2),
				picture = Ui.picture({ Position = UDim2.fromOffset(6, 3), Size = UDim2.new(1, -12, 0, 84), ZIndex = 5 }, card),
				name = Ui.text({ Position = UDim2.fromOffset(4, 88), Size = UDim2.new(1, -8, 0, 17), ZIndex = 5 }, 13, card),
				note = Ui.text({ Position = UDim2.fromOffset(4, 106), Size = UDim2.new(1, -8, 0, 15), ZIndex = 5 }, 12, card),
			}
		end
		pages[golden] = { tab = tab, grid = grid, reward = reward, cards = cards, need = prize.Need, prize = Ui.item(kind, id).Name }
	end

	refresh = function()
		local list = string.split(player:GetAttribute("Index") or "", ",")
		for golden, page in pages do
			local have = 0
			for species, card in page.cards do
				local entry = Economy.entry(species, golden)
				local owned = table.find(list, entry) ~= nil
				have += if owned then 1 else 0
				card.picture.set("Monster", entry, owned)
				card.edge.Color = if owned then card.color else Ui.SOFT
				card.name.Text = if owned then Config.Species[species].Name else "???"
				card.name.TextColor3 = if owned then card.color else Ui.MUTED
				card.note.Text = if owned
					then "+" .. Economy.format(Economy.monsterIncome(Config, Config.Species[species].Rarity, golden)) .. "/s"
					else card.info.Label
				card.note.TextColor3 = if owned then Ui.GREEN else Ui.MUTED
			end
			local on = golden == shown
			page.tab.Text = (if golden then "✨ Dorados  " else "Normales  ") .. have .. " / " .. #ORDER
			page.tab.BackgroundColor3 = if on then Ui.PURPLE else Ui.SOFT
			page.grid.Visible, page.reward.Visible = on, on
			page.reward.Text = if have >= page.need
				then "✔ Premio conseguido: " .. page.prize
				else "🎁 Consigue " .. (if page.need == #ORDER then "todos" else page.need .. " distintos") .. " y te llevas: " .. page.prize
		end
	end
	player:GetAttributeChangedSignal("Index"):Connect(refresh)
	refresh()
	return toggle
end

return IndexMenu
