-- Menú de bates y apertura de cajas. Solo muestra: el servidor decide qué tienes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bats = require(Shared:WaitForChild("Bats"))
local Economy = require(Shared:WaitForChild("Economy"))
local Shapes = require(Shared:WaitForChild("Shapes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local make, round = Ui.make, Ui.round
local player = Players.LocalPlayer

local Skins = {}
local DARK, PANEL = Color3.fromRGB(30, 30, 40), Color3.fromRGB(44, 45, 60)
local WHITE, GREEN = Color3.new(1, 1, 1), Color3.fromRGB(70, 200, 90)

local function text(properties, parent)
	local base = { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = WHITE, Text = "" }
	for key, value in properties do
		base[key] = value
	end
	return make("TextLabel", base, parent)
end

local function viewport(properties, parent)
	local view = make("ViewportFrame", properties, parent)
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(170, 170, 180)
	view.LightColor = WHITE
	local camera = make("Camera", { FieldOfView = 40, CFrame = CFrame.new(0, 0, 7.4) }, view)
	view.CurrentCamera = camera
	return view
end

local function showBat(view, id)
	local old = view:FindFirstChild("Bate")
	if old then
		old:Destroy()
	end
	local model = make("Model", { Name = "Bate" }, nil)
	for _, piece in Bats.Items[id].Pieces do
		local part = Shapes.make(piece)
		part.CFrame = CFrame.new(0, -0.1, 0) * CFrame.Angles(0, 0, math.rad(-32)) * Shapes.offset(piece)
		part.Parent = model
	end
	model.Parent = view
end

local function rarityOf(id)
	return Bats.Rarities[Bats.Items[id].Rarity]
end

function Skins.start(gui)
	---------------------------------------------------------------- Menú
	local open = make("TextButton", {
		Position = UDim2.new(0, 12, 0.2, 44),
		Size = UDim2.fromOffset(120, 42),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.15,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = WHITE,
		Text = "🏏 Bates",
	}, gui)
	round(open, 10)

	local panel = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.9, 0, 0.8, 0),
		BackgroundColor3 = DARK,
		ZIndex = 3,
		Visible = false,
	}, gui)
	round(panel, 14)
	make("UISizeConstraint", { MaxSize = Vector2.new(620, 460) }, panel)
	local title = text({ Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -80, 0, 28), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, panel)
	local close = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 8),
		Size = UDim2.fromOffset(44, 34),
		BackgroundColor3 = Color3.fromRGB(230, 60, 50),
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextColor3 = WHITE,
		Text = "X",
		ZIndex = 4,
	}, panel)
	round(close, 8)
	local list = make("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 50),
		Size = UDim2.new(1, -24, 1, -62),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
	}, panel)
	make("UIGridLayout", {
		CellSize = UDim2.fromOffset(132, 160),
		CellPadding = UDim2.fromOffset(10, 10),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)

	local cards = {}
	for order, id in Bats.Order do
		local rarity = rarityOf(id)
		local card = make("TextButton", { LayoutOrder = order, BackgroundColor3 = PANEL, AutoButtonColor = true, Text = "", ZIndex = 5 }, list)
		round(card, 10)
		local border = make("UIStroke", { Color = Color3.fromHex(rarity.Color), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
		local view = viewport({ Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 96), ZIndex = 6 }, card)
		showBat(view, id)
		local name = text({ Position = UDim2.fromOffset(6, 100), Size = UDim2.new(1, -12, 0, 20), ZIndex = 6 }, card)
		text({ Position = UDim2.fromOffset(6, 120), Size = UDim2.new(1, -12, 0, 15), TextColor3 = Color3.fromHex(rarity.Color), Text = rarity.Label, ZIndex = 6 }, card)
		local state = text({ Position = UDim2.fromOffset(6, 137), Size = UDim2.new(1, -12, 0, 17), ZIndex = 6 }, card)
		cards[id] = { view = view, name = name, state = state, border = border }
		card.Activated:Connect(function()
			Remotes.EquipBat:FireServer(id)
		end)
	end

	local function refresh()
		local owned = string.split(player:GetAttribute("Bats") or Bats.Default, ",")
		local equipped = player:GetAttribute("Bat") or Bats.Default
		title.Text = "Tus bates: " .. #owned .. " de " .. #Bats.Order
		for id, card in cards do
			local mine = table.find(owned, id) ~= nil
			card.view.ImageColor3 = if mine then WHITE else Color3.new(0, 0, 0) -- silueta
			card.name.Text = if mine then Bats.Items[id].Name else "???"
			card.state.Text = if id == equipped then "✔ En la mano" elseif mine then "Usar" else "🔒 En las cajas"
			card.state.TextColor3 = if id == equipped then GREEN else WHITE
			card.border.Thickness = if id == equipped then 5 else 2
		end
	end
	player:GetAttributeChangedSignal("Bats"):Connect(refresh)
	player:GetAttributeChangedSignal("Bat"):Connect(refresh)
	refresh()

	local function toggle()
		panel.Visible = not panel.Visible
	end
	open.Activated:Connect(toggle)
	close.Activated:Connect(toggle)
	UserInputService.InputBegan:Connect(function(input, used)
		if not used and input.KeyCode == Enum.KeyCode.B then
			toggle()
		end
	end)

	---------------------------------------------------------------- Abrir una caja
	local prize = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromOffset(300, 330),
		BackgroundColor3 = DARK,
		ZIndex = 7,
		Visible = false,
	}, gui)
	round(prize, 16)
	local prizeBorder = make("UIStroke", { Thickness = 4 }, prize)
	local prizeView = viewport({ Position = UDim2.fromOffset(20, 14), Size = UDim2.new(1, -40, 0, 170), ZIndex = 8 }, prize)
	local prizeName = text({ Position = UDim2.fromOffset(14, 188), Size = UDim2.new(1, -28, 0, 30), ZIndex = 8 }, prize)
	local prizeInfo = text({ Position = UDim2.fromOffset(14, 220), Size = UDim2.new(1, -28, 0, 36), ZIndex = 8 }, prize)
	local function prizeButton(label, color, x)
		local button = make("TextButton", {
			Position = UDim2.new(x, 10, 1, -60),
			Size = UDim2.new(0.5, -20, 0, 46),
			BackgroundColor3 = color,
			Font = Enum.Font.GothamBold,
			TextSize = 18,
			TextColor3 = WHITE,
			Text = label,
			ZIndex = 8,
		}, prize)
		round(button, 10)
		return button
	end
	local later = prizeButton("Cerrar", Color3.fromRGB(90, 92, 110), 0)
	local use = prizeButton("Usar", GREEN, 0.5)

	local spin, won = 0, nil
	local function draw(id)
		local rarity = rarityOf(id)
		showBat(prizeView, id)
		prizeName.Text = Bats.Items[id].Name
		prizeName.TextColor3 = Color3.fromHex(rarity.Color)
		prizeBorder.Color = Color3.fromHex(rarity.Color)
	end
	Remotes.CrateResult.OnClientEvent:Connect(function(index, id, refund)
		spin += 1
		local mine = spin
		won = nil
		panel.Visible = false
		later.Visible, use.Visible = false, false
		prizeInfo.Text = Bats.Crates[index].Name
		prize.Visible = true
		-- Pasa bates cada vez más despacio hasta parar en el tuyo.
		for i = 1, 14 do
			draw(Bats.roll(Bats.Crates[index], math.random() * 0.999, math.random() * 0.999))
			task.wait(0.05 + i * i * 0.0011)
			if spin ~= mine then
				return -- se ha abierto otra caja
			end
		end
		draw(id)
		won = id
		prizeInfo.Text = rarityOf(id).Label
			.. (if refund > 0 then "\nRepetido: +" .. Economy.format(refund) .. " monedas" else "\n¡Nuevo!")
		later.Visible, use.Visible = true, true
	end)
	later.Activated:Connect(function()
		prize.Visible = false
	end)
	use.Activated:Connect(function()
		if won then
			Remotes.EquipBat:FireServer(won)
		end
		prize.Visible = false
	end)
end

return Skins
