-- Colección de bates y auras, y ventana de premios. Solo muestra: el servidor decide qué tienes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Auras = require(Shared:WaitForChild("Auras"))
local Bats = require(Shared:WaitForChild("Bats"))
local Economy = require(Shared:WaitForChild("Economy"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local make = Ui.make
local player = Players.LocalPlayer

local Skins = {}
local LISTS = { Bat = Bats.Order, Aura = Auras.Order }
local spinning = {} -- dibujos que giran

local function owns(kind, id)
	local list = player:GetAttribute(if kind == "Bat" then "Bats" else "Auras") or ""
	return table.find(string.split(list, ","), id) ~= nil
end

local function equipped(kind)
	return player:GetAttribute(kind) or (if kind == "Bat" then Bats.Default else "")
end

local function equip(kind, id)
	(if kind == "Bat" then Remotes.EquipBat else Remotes.EquipAura):FireServer(id)
end

local function label(kind, id)
	return if kind == "Bat" then Bats.Rarities[Bats.Items[id].Rarity].Label else "Aura"
end

-- Qué efectos tiene, en palabras.
local function effects(kind, id)
	if kind == "Aura" then
		return "Te rodea siempre, también al correr."
	end
	local rarity = Bats.Rarities[Bats.Items[id].Rarity]
	local list = { "Estela" }
	if rarity.Particles > 0 then
		table.insert(list, "chispas")
	end
	if rarity.Light > 0 then
		table.insert(list, "luz")
	end
	if rarity.Wave > 0 then
		table.insert(list, "onda al golpear")
	end
	return table.concat(list, " · ")
end

local function startCollection(gui)
	local panel, toggle = Ui.window(gui, "Colección")
	local tab = "Bat"
	local selected = { Bat = Bats.Default, Aura = Auras.Order[1] }

	local tabs = {}
	for i, info in { { "Bat", "🏏 Bates" }, { "Aura", "✨ Auras" } } do
		tabs[info[1]] = Ui.button({ Position = UDim2.new(1, -302 + (i - 1) * 122, 0, 8), Size = UDim2.fromOffset(114, 32), Text = info[2], ZIndex = 4 }, 9, 16, panel)
	end

	-- Izquierda: el elegido, en grande
	local left = Ui.frame({ Position = UDim2.fromOffset(12, 50), Size = UDim2.new(0.36, -12, 1, -62), ZIndex = 4 }, 12, panel)
	local border = Ui.stroke(left, Ui.WHITE, 3)
	local big = Ui.picture({ Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 1, -154), ZIndex = 5 }, left)
	table.insert(spinning, big)
	local name = Ui.text({ Position = UDim2.new(0, 10, 1, -146), Size = UDim2.new(1, -20, 0, 26), ZIndex = 5 }, 20, left)
	local rarity = Ui.text({ Position = UDim2.new(0, 10, 1, -120), Size = UDim2.new(1, -20, 0, 18), ZIndex = 5 }, 15, left)
	local detail = Ui.text({ Position = UDim2.new(0, 10, 1, -100), Size = UDim2.new(1, -20, 0, 34), TextColor3 = Ui.MUTED, ZIndex = 5 }, 13, left)
	local use = Ui.button({ Position = UDim2.new(0, 10, 1, -56), Size = UDim2.new(1, -20, 0, 46), ZIndex = 5 }, 10, 18, left)

	-- Derecha: todos
	local progress = Ui.text({ Position = UDim2.new(0.36, 12, 0, 50), Size = UDim2.new(0.3, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Ui.MUTED, ZIndex = 4 }, 14, panel)
	local setProgress = Ui.bar({ Position = UDim2.new(0.66, 12, 0, 54), Size = UDim2.new(0.34, -26, 0, 10), ZIndex = 4 }, Ui.GREEN, panel)
	local grids, cards = {}, { Bat = {}, Aura = {} }
	local refresh
	for kind, order in LISTS do
		local grid = make("ScrollingFrame", {
			Position = UDim2.new(0.36, 8, 0, 76),
			Size = UDim2.new(0.64, -18, 1, -88),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 6,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 4,
		}, panel)
		make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, grid)
		make("UIGridLayout", { CellSize = UDim2.fromOffset(108, 122), CellPadding = UDim2.fromOffset(7, 9), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		grids[kind] = grid
		for position, id in order do
			local color = Ui.itemColor(kind, id)
			local card = make("TextButton", { BackgroundColor3 = Ui.PANEL, Text = "", ZIndex = 5 }, grid)
			Ui.round(card, 10)
			local edge = Ui.stroke(card, color, 2)
			local picture = Ui.picture({ Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 76), ZIndex = 6 }, card)
			Ui.text({ Position = UDim2.fromOffset(5, 82), Size = UDim2.new(1, -10, 0, 18), Text = Ui.item(kind, id).Name, ZIndex = 6 }, 13, card)
			local note = Ui.text({ Position = UDim2.fromOffset(5, 101), Size = UDim2.new(1, -10, 0, 15), ZIndex = 6 }, 12, card)
			cards[kind][id] = { card = card, picture = picture, note = note, edge = edge, order = position, color = color }
			card.Activated:Connect(function()
				selected[kind] = id
				refresh()
			end)
		end
	end

	refresh = function()
		for kind, button in tabs do
			button.BackgroundColor3 = if kind == tab then Ui.PURPLE else Ui.SOFT
			grids[kind].Visible = kind == tab
		end
		local mine, wearing = 0, equipped(tab)
		for id, card in cards[tab] do
			local owned = owns(tab, id)
			mine += if owned then 1 else 0
			card.picture.set(tab, id, owned)
			card.card.LayoutOrder = card.order + (if owned then 0 else 1000) -- primero los tuyos
			card.note.Text = if id == wearing then "✔ Puesto" elseif owned then label(tab, id) else "🔒 " .. Ui.item(tab, id).Source
			card.note.TextColor3 = if id == wearing then Ui.GREEN elseif owned then card.color else Ui.MUTED
			card.edge.Thickness = if id == selected[tab] then 4 else 2
			card.edge.Color = if id == selected[tab] then Ui.WHITE elseif owned then card.color else Ui.SOFT
		end
		local total = #LISTS[tab]
		progress.Text = "Tienes " .. mine .. " de " .. total
		setProgress(mine / total)

		local id = selected[tab]
		local owned, item = owns(tab, id), Ui.item(tab, id)
		big.set(tab, id, owned)
		border.Color = Ui.itemColor(tab, id)
		name.Text = item.Name
		rarity.Text = label(tab, id)
		rarity.TextColor3 = Ui.itemColor(tab, id)
		detail.Text = effects(tab, id) .. "\n" .. (if owned then "Conseguido" else "Se consigue en: " .. item.Source)
		if not owned then
			use.Text, use.BackgroundColor3 = "🔒 Bloqueado", Ui.SOFT
		elseif id == wearing then
			use.Text = if tab == "Aura" then "Quitar" else "✔ Puesto"
			use.BackgroundColor3 = Ui.SOFT
		else
			use.Text, use.BackgroundColor3 = "Usar", Ui.GREEN
		end
	end
	for kind, button in tabs do
		button.Activated:Connect(function()
			tab = kind
			refresh()
		end)
	end
	use.Activated:Connect(function()
		local id = selected[tab]
		if not owns(tab, id) then
			return
		elseif id ~= equipped(tab) then
			equip(tab, id)
		elseif tab == "Aura" then
			equip("Aura", "")
		end
	end)
	for _, attribute in { "Bats", "Bat", "Auras", "Aura" } do
		player:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
	refresh()

	UserInputService.InputBegan:Connect(function(input, used)
		if not used and input.KeyCode == Enum.KeyCode.B then
			toggle()
		end
	end)
	return toggle
end

---------------------------------------------------------------- Premios: cajas, renacer y pase

local function startPrizes(gui)
	local prize = Ui.frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(300, 306), BackgroundColor3 = Ui.DARK, Active = true, ZIndex = 7, Visible = false }, 16, gui)
	local border = Ui.stroke(prize, Ui.WHITE, 4)
	local top = Ui.text({ Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 22), TextColor3 = Ui.MUTED, ZIndex = 8 }, 16, prize)
	local picture = Ui.picture({ Position = UDim2.fromOffset(20, 36), Size = UDim2.new(1, -40, 0, 142), ZIndex = 8 }, prize)
	table.insert(spinning, picture)
	local name = Ui.text({ Position = UDim2.fromOffset(14, 180), Size = UDim2.new(1, -28, 0, 28), ZIndex = 8 }, 22, prize)
	local info = Ui.text({ Position = UDim2.fromOffset(14, 209), Size = UDim2.new(1, -28, 0, 32), ZIndex = 8 }, 14, prize)
	local later = Ui.button({ Position = UDim2.new(0, 12, 1, -56), Size = UDim2.new(0.5, -18, 0, 44), Text = "Cerrar", ZIndex = 8 }, 10, 18, prize)
	local use = Ui.button({ Position = UDim2.new(0.5, 6, 1, -56), Size = UDim2.new(0.5, -18, 0, 44), BackgroundColor3 = Ui.GREEN, Text = "Usar", ZIndex = 8 }, 10, 18, prize)

	local queue, current = {}, nil
	local function draw(kind, id)
		picture.set(kind, id, true)
		name.Text = Ui.item(kind, id).Name
		name.TextColor3 = Ui.itemColor(kind, id)
		border.Color = Ui.itemColor(kind, id)
	end
	local function nextPrize()
		current = table.remove(queue, 1)
		prize.Visible = current ~= nil
		if not current then
			return
		end
		Ui.closeAll()
		local entry = current
		later.Visible, use.Visible = false, false
		top.Text, info.Text = entry.title, ""
		if entry.crate then
			-- Pasa bates cada vez más despacio hasta parar en el tuyo.
			for i = 1, 14 do
				draw("Bat", Bats.roll(entry.crate, math.random() * 0.999, math.random() * 0.999))
				task.wait(0.05 + i * i * 0.0011)
			end
		end
		draw(entry.kind, entry.id)
		info.Text = label(entry.kind, entry.id) .. "\n" .. entry.info
		later.Visible, use.Visible = true, true
	end
	local function push(entry)
		table.insert(queue, entry)
		if not current then
			nextPrize()
		end
	end
	Remotes.CrateResult.OnClientEvent:Connect(function(index, id, refund)
		local crate = Bats.Crates[index]
		local text = if refund == nil then "¡Nuevo!"
			elseif refund > 0 then "Repetido: +" .. Economy.format(refund) .. " monedas"
			else "Repetido"
		push({ crate = crate, title = crate.Name, kind = "Bat", id = id, info = text })
	end)
	Remotes.Reward.OnClientEvent:Connect(function(kind, id, reason)
		push({ title = "🎁 " .. reason, kind = kind, id = id, info = effects(kind, id) })
	end)
	later.Activated:Connect(nextPrize)
	use.Activated:Connect(function()
		if current then
			equip(current.kind, current.id)
		end
		nextPrize()
	end)
end

-- Devuelve la función que abre y cierra la colección.
function Skins.start(gui)
	startPrizes(gui)
	return startCollection(gui)
end

function Skins.step(now)
	for _, picture in spinning do
		picture.turn(math.sin(now * 0.9) * 0.9)
	end
end

return Skins
