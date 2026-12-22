-- Ventana del índice: los monstruos que has tenido (normales, dorados y arcoíris) y las auras.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Auras = require(Shared:WaitForChild("Auras"))
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Prizes = require(Shared:WaitForChild("Prizes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local IndexMenu = {}
local ORDER = Config.SpeciesOrder

function IndexMenu.start(gui)
	local panel, toggle = Ui.window(gui, "📖 Índice")
	local tabs = Ui.make("Frame", { Position = UDim2.fromOffset(136, 10), Size = UDim2.new(1, -192, 0, 32), BackgroundTransparency = 1, ZIndex = 4 }, panel)
	local pages = {}
	local shown = 1
	local refresh

	-- `kind` es "Monster" o "Aura". `prize` es el premio de la página, si lo hay.
	local function page(title, kind, variant, prize, tip)
		local number = #pages + 1
		local tab = Ui.button({ Position = UDim2.fromScale((number - 1) / 4, 0), Size = UDim2.new(0.25, -5, 1, 0), ZIndex = 5 }, 10, 14, tabs)
		tab.Activated:Connect(function()
			shown = number
			refresh()
		end)
		local line = Ui.text({ Position = UDim2.fromOffset(16, 50), Size = UDim2.new(1, -32, 0, 18), Text = tip, TextColor3 = Ui.MUTED, ZIndex = 5 }, 14, panel)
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
		for i, id in if kind == "Aura" then Auras.Order else ORDER do
			local entry, color, name, about, hint
			if kind == "Aura" then
				local item = Auras.Items[id]
				entry, color, name, about, hint = id, Color3.fromHex(item.Color), item.Name, "✔ La tienes", item.Source
			else
				local rarity = Config.Species[id].Rarity
				local info = Config.Rarities[rarity]
				entry = Economy.entry(Config, id, variant, 0)
				color = Color3.fromHex(if variant ~= "" then Config.Variants[variant].Color else info.Color)
				name, hint = Config.Species[id].Name, info.Label
				about = "+" .. Economy.format(Economy.monsterIncome(Config, rarity, variant, 0)) .. "/s"
			end
			local card = Ui.frame({ LayoutOrder = i, ZIndex = 4 }, 10, grid)
			cards[i] = {
				entry = entry, color = color, title = name, about = about, hint = hint,
				edge = Ui.stroke(card, color, 2),
				picture = Ui.picture({ Position = UDim2.fromOffset(6, 3), Size = UDim2.new(1, -12, 0, 84), ZIndex = 5 }, card),
				name = Ui.text({ Position = UDim2.fromOffset(4, 88), Size = UDim2.new(1, -8, 0, 17), ZIndex = 5 }, 13, card),
				note = Ui.text({ Position = UDim2.fromOffset(4, 106), Size = UDim2.new(1, -8, 0, 15), ZIndex = 5 }, 12, card),
			}
		end
		if prize then
			line.TextColor3 = Ui.itemColor(if prize.Bat then "Bat" else "Aura", prize.Bat or prize.Aura)
		end
		pages[number] = { title = title, kind = kind, tab = tab, grid = grid, line = line, cards = cards, prize = prize }
	end
	page("Normales", "Monster", "", Prizes.Index.Normal, "")
	page("✨ Dorados", "Monster", "Golden", Prizes.Index.Golden, "")
	page("🌈 Arcoíris", "Monster", "Rainbow", nil, "Sale 1 de cada 30.000. Todos reciben el aviso, pero nadie sabe dónde está")
	page("🔥 Auras", "Aura", "", nil, "Debajo de cada una pone cómo conseguirla. Se eligen en Skins")

	refresh = function()
		local lists = {
			Monster = string.split(player:GetAttribute("Index") or "", ","),
			Aura = string.split(player:GetAttribute("Auras") or "", ","),
		}
		for number, page in pages do
			local have = 0
			for _, card in page.cards do
				local owned = table.find(lists[page.kind], card.entry) ~= nil
				have += if owned then 1 else 0
				card.picture.set(page.kind, card.entry, owned)
				card.edge.Color = if owned then card.color else Ui.SOFT
				card.name.Text = if owned or page.kind == "Aura" then card.title else "???"
				card.name.TextColor3 = if owned then card.color else Ui.MUTED
				card.note.Text = if owned then card.about else card.hint
				card.note.TextColor3 = if owned then Ui.GREEN else Ui.MUTED
			end
			local on = number == shown
			page.tab.Text = page.title .. " " .. have .. "/" .. #page.cards
			page.tab.BackgroundColor3 = if on then Ui.PURPLE else Ui.SOFT
			page.grid.Visible, page.line.Visible = on, on
			local prize = page.prize
			if prize then
				local name = Ui.item(if prize.Bat then "Bat" else "Aura", prize.Bat or prize.Aura).Name
				page.line.Text = if have >= prize.Need
					then "✔ Premio conseguido: " .. name
					else "🎁 Consigue " .. (if prize.Need == #page.cards then "todos" else prize.Need .. " distintos") .. " y te llevas: " .. name
			end
		end
	end
	for _, name in { "Index", "Auras" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
	return toggle
end

return IndexMenu
