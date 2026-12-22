-- Ventana del índice: los monstruos que has tenido, normales y dorados.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Prizes = require(Shared:WaitForChild("Prizes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local IndexMenu = {}
local ORDER = Config.RarityOrder
local GOLD = Color3.fromHex(Config.Golden.Color)

function IndexMenu.start(gui)
	local panel, toggle = Ui.window(gui, "📖 Índice")
	local cards, rows = {}, {}
	for r, golden in { false, true } do
		local top = if golden then 0.5 else 0
		local area = Ui.frame({ Position = UDim2.new(0, 12, top, if golden then 26 else 48), Size = UDim2.new(1, -24, 0.5, -34), BackgroundTransparency = 1, ZIndex = 4 }, nil, panel)
		-- Cabecera de la fila: progreso y premio
		local prize = if golden then Prizes.Index.Golden else Prizes.Index.Normal
		local kind = if prize.Bat then "Bat" else "Aura"
		local id = prize.Bat or prize.Aura
		local title = Ui.text({ Position = UDim2.fromOffset(4, 0), Size = UDim2.new(0.4, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = if golden then GOLD else Ui.WHITE, ZIndex = 5 }, 15, area)
		local reward = Ui.text({ Position = UDim2.new(0.4, 0, 0, 0), Size = UDim2.new(0.6, -4, 0, 18), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Ui.itemColor(kind, id), ZIndex = 5 }, 14, area)
		rows[r] = { title = title, reward = reward, golden = golden, prize = Ui.item(kind, id).Name }
		for i, rarity in ORDER do
			local color = if golden then GOLD else Color3.fromHex(Config.Rarities[rarity].Color)
			local card = Ui.frame({ Position = UDim2.new((i - 1) / #ORDER, 3, 0, 22), Size = UDim2.new(1 / #ORDER, -6, 1, -26), ZIndex = 4 }, 10, area)
			local edge = Ui.stroke(card, color, 2)
			local picture = Ui.picture({ Position = UDim2.fromScale(0.03, 0.02), Size = UDim2.fromScale(0.94, 0.6), ZIndex = 5 }, card)
			local name = Ui.text({ Position = UDim2.fromScale(0.04, 0.62), Size = UDim2.fromScale(0.92, 0.17), ZIndex = 5 }, 13, card)
			local note = Ui.text({ Position = UDim2.fromScale(0.04, 0.8), Size = UDim2.fromScale(0.92, 0.15), ZIndex = 5 }, 12, card)
			table.insert(cards, { row = r, rarity = rarity, golden = golden, color = color, card = card, edge = edge, picture = picture, name = name, note = note })
		end
	end

	local function refresh()
		local list = string.split(player:GetAttribute("Index") or "", ",")
		local have = { 0, 0 }
		for _, item in cards do
			local entry = Economy.entry(item.rarity, item.golden)
			local owned = table.find(list, entry) ~= nil
			have[item.row] += if owned then 1 else 0
			item.picture.set("Monster", entry, owned)
			item.edge.Color = if owned then item.color else Ui.SOFT
			item.name.Text = if owned then Config.Rarities[item.rarity].Monster else "???"
			item.name.TextColor3 = if owned then item.color else Ui.MUTED
			item.note.Text = if owned
				then "+" .. Economy.format(Economy.monsterIncome(Config, item.rarity, item.golden)) .. "/s"
				else Config.Rarities[item.rarity].Label
			item.note.TextColor3 = if owned then Ui.GREEN else Ui.MUTED
		end
		for r, row in rows do
			row.title.Text = (if row.golden then "✨ Dorados  " else "Normales  ") .. have[r] .. " / " .. #ORDER
			row.reward.Text = (if have[r] == #ORDER then "✔ " else "🎁 Completa la fila: ") .. row.prize
		end
	end
	player:GetAttributeChangedSignal("Index"):Connect(refresh)
	refresh()
	return toggle
end

return IndexMenu
