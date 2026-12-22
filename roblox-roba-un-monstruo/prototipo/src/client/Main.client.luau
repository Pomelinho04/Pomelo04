-- Interfaz, controles y efectos. Aquí no se decide nada del juego.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Economy = require(ReplicatedStorage.Shared:WaitForChild("Economy"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer

local GREEN = Color3.fromRGB(70, 200, 90)
local RED = Color3.fromRGB(230, 60, 50)
local DARK = Color3.fromRGB(30, 30, 40)
local WHITE = Color3.new(1, 1, 1)

---------------------------------------------------------------- Interfaz

local gui = Instance.new("ScreenGui")
gui.Name = "Prototipo"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function make(className, properties, parent)
	local object = Instance.new(className)
	for key, value in properties do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function round(parent, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local message = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 12),
	Size = UDim2.new(0.8, 0, 0, 34),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextScaled = true,
	TextStrokeTransparency = 0.3,
	TextColor3 = WHITE,
	Text = "",
}, gui)

local furyFrame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 56),
	Size = UDim2.new(0.5, 0, 0, 26),
	BackgroundColor3 = DARK,
	Visible = false,
}, gui)
round(furyFrame, 8)
local furyFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = GREEN }, furyFrame)
round(furyFill, 8)
local furyText = make("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextScaled = true,
	TextColor3 = WHITE,
	TextStrokeTransparency = 0.4,
	Text = "Furia",
}, furyFrame)

local arrow = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.35),
	Size = UDim2.fromOffset(150, 150),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	TextColor3 = Color3.fromRGB(255, 225, 60),
	TextStrokeTransparency = 0,
	Text = "",
	Visible = false,
}, gui)

local buttons = {}
for _, side in { -1, 1 } do
	local button = make("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, side * 90, 0.62, 0),
		Size = UDim2.fromOffset(130, 90),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.2,
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		TextColor3 = WHITE,
		Text = if side == -1 then "⬅ Q" else "E ➡",
		Visible = false,
	}, gui)
	round(button, 16)
	buttons[side] = button
end

local coinsText = make("TextLabel", {
	Position = UDim2.new(0, 12, 0.2, 0),
	Size = UDim2.fromOffset(190, 32),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = Color3.fromRGB(255, 225, 60),
	TextStrokeTransparency = 0,
	Text = "",
}, gui)

local function menuButton(order)
	local button = make("TextButton", {
		Position = UDim2.new(0, 12, 0.2, 36 + (order - 1) * 42),
		Size = UDim2.fromOffset(150, 38),
		BackgroundColor3 = DARK,
		Font = Enum.Font.GothamBold,
		TextScaled = true,
		TextColor3 = WHITE,
		Text = "",
		Visible = false,
	}, gui)
	round(button, 10)
	return button
end
local netButton = menuButton(1)
local slotButton = menuButton(2)
local rebirthButton = menuButton(3)

local lockButton = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0.2, 36),
	Size = UDim2.fromOffset(130, 52),
	BackgroundColor3 = DARK,
	Font = Enum.Font.GothamBold,
	TextScaled = true,
	TextColor3 = WHITE,
	Text = "",
	Visible = false,
}, gui)
round(lockButton, 12)

local shieldText = make("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0.2, 94),
	Size = UDim2.fromOffset(130, 40),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextScaled = true,
	TextColor3 = WHITE,
	TextStrokeTransparency = 0.2,
	Text = "",
}, gui)

-- Renacer borra mucho: siempre pide confirmación.
local confirm = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(340, 190),
	BackgroundColor3 = DARK,
	ZIndex = 5,
	Visible = false,
}, gui)
round(confirm, 14)
local confirmText = make("TextLabel", {
	Position = UDim2.fromOffset(16, 12),
	Size = UDim2.new(1, -32, 0, 112),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextScaled = true,
	TextColor3 = WHITE,
	ZIndex = 6,
	Text = "",
}, confirm)
local function confirmButton(text, color, x)
	local button = make("TextButton", {
		Position = UDim2.new(x, 8, 1, -56),
		Size = UDim2.new(0.5, -16, 0, 46),
		BackgroundColor3 = color,
		Font = Enum.Font.GothamBold,
		TextScaled = true,
		TextColor3 = WHITE,
		ZIndex = 6,
		Text = text,
	}, confirm)
	round(button, 10)
	return button
end
local confirmNo = confirmButton("Ahora no", RED, 0)
local confirmYes = confirmButton("¡Renacer!", GREEN, 0.5)

local noSave = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -6),
	Size = UDim2.new(0.6, 0, 0, 18),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextScaled = true,
	TextColor3 = WHITE,
	TextStrokeTransparency = 0.4,
	Text = "⚠ Prueba sin guardado: publica el juego y activa el acceso a la API en Studio",
	Visible = false,
}, gui)

local messageToken = 0
local function show(text, color)
	messageToken += 1
	local token = messageToken
	message.Text = text
	message.TextColor3 = color
	task.delay(3, function()
		if token == messageToken then
			message.Text = ""
		end
	end)
end

---------------------------------------------------------------- Furia: tirones

local carried: BasePart? = nil
local current: { id: number, side: number }? = nil

local function clearPrompt()
	current = nil
	arrow.Visible = false
	for _, button in buttons do
		button.BackgroundColor3 = DARK
	end
end

local function answer(side)
	local prompt = current
	if carried and prompt then
		Remotes.FuryAnswer:FireServer(prompt.id, side)
		clearPrompt()
	end
end

for side, button in buttons do
	-- InputBegan responde al tocar, sin esperar a soltar.
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			answer(side)
		end
	end)
end

UserInputService.InputBegan:Connect(function(input)
	if UserInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonL1 then
		answer(-1)
	elseif input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR1 then
		answer(1)
	end
end)

Remotes.FuryPrompt.OnClientEvent:Connect(function(id, side)
	current = { id = id, side = side }
	arrow.Text = if side == -1 then "⬅" else "➡"
	arrow.Visible = true
	buttons[side].BackgroundColor3 = Color3.fromRGB(220, 170, 30)
	task.delay(Config.Fury.PromptWindow, function()
		if current and current.id == id then
			clearPrompt()
		end
	end)
end)

Remotes.FuryResult.OnClientEvent:Connect(function(result)
	if result == "ok" then
		show("¡Bien! Se calma", GREEN)
	elseif result == "hit" then
		show("¡Te han golpeado!", RED)
	else
		show("¡Fallo! Se enfada más", RED)
	end
end)

Remotes.CarryChanged.OnClientEvent:Connect(function(part)
	carried = part
	clearPrompt()
	furyFrame.Visible = part ~= nil
	for _, button in buttons do
		button.Visible = part ~= nil
	end
	-- E también activa los botones del mundo: se apagan mientras cargas.
	ProximityPromptService.Enabled = part == nil
	if part then
		show("¡Llévalo a tu base! Pulsa hacia la flecha", WHITE)
	end
end)

Remotes.Notice.OnClientEvent:Connect(function(text, kind)
	show(text, if kind == "good" then GREEN else RED)
end)

Remotes.Knock.OnClientEvent:Connect(function(velocity)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		root.AssemblyLinearVelocity += velocity
	end
end)

---------------------------------------------------------------- Alarma: línea roja hasta el ladrón

local alarmObjects = {}
local function clearAlarm()
	for _, object in alarmObjects do
		object:Destroy()
	end
	table.clear(alarmObjects)
end

Remotes.Alarm.OnClientEvent:Connect(function(thief)
	clearAlarm()
	if not thief then
		return
	end
	show("🚨 ¡" .. thief.DisplayName .. " te está robando!", RED)
	local mine = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local theirs = thief.Character and thief.Character:FindFirstChild("HumanoidRootPart")
	if mine and theirs then
		local a = make("Attachment", {}, mine)
		local b = make("Attachment", {}, theirs)
		local beam = make("Beam", {
			Attachment0 = a,
			Attachment1 = b,
			Width0 = 0.6,
			Width1 = 0.6,
			FaceCamera = true,
			LightInfluence = 0,
			Color = ColorSequence.new(RED),
			Transparency = NumberSequence.new(0.2),
		}, mine)
		local glow = make("Highlight", { FillColor = RED, FillTransparency = 0.5 }, thief.Character)
		alarmObjects = { a, b, beam, glow }
	end
end)

---------------------------------------------------------------- Monstruos: texto, botón y aspecto

local bars = {} -- [Part] = { frame, fill, star, glow }

local function myNet()
	return player:GetAttribute("Net") or 1
end

-- Motivo por el que está protegida la base de un jugador, o "".
local function shieldOf(ownerId)
	for _, floor in CollectionService:GetTagged("Base") do
		if floor:GetAttribute("OwnerId") == ownerId then
			return floor:GetAttribute("Shield") or ""
		end
	end
	return ""
end

local function refresh(part)
	local prompt = part:FindFirstChild("Accion")
	if not prompt then
		return
	end
	local owner = part:GetAttribute("OwnerId")
	local home = part:GetAttribute("State") == "Home"
	local favorite = part:GetAttribute("Favorite") == true
	prompt.Enabled = home
	local star = part:FindFirstChild("Favorito")
	if star then
		star.Enabled = home and owner == player.UserId
		star.ActionText = if favorite then "Quitar estrella" else "⭐ Favorito"
	end
	local revenge = part:GetAttribute("RevengeFor") == player.UserId
	if bars[part] then
		bars[part].star.Visible = favorite
		bars[part].glow.Enabled = revenge
	end
	if owner == player.UserId then
		prompt.ActionText = "Vender por " .. Economy.format(
			math.floor(
				Config.Rarities[part:GetAttribute("Rarity")].Income
					* Config.SellSeconds
					* Economy.multiplier(Config.Rebirth, player:GetAttribute("Rebirths") or 0)
			)
		)
		prompt.HoldDuration = Config.HoldWild
	elseif owner == 0 then
		local zone = part:GetAttribute("Zone") or 1
		prompt.ActionText = if zone > myNet() then "🔒 Necesitas la red " .. zone else "Capturar"
		prompt.HoldDuration = Config.HoldWild
	else
		if favorite then
			prompt.ActionText = "⭐ Protegido"
		elseif revenge then
			prompt.ActionText = "🔥 Recuperar"
		elseif shieldOf(owner) ~= "" then
			prompt.ActionText = "🛡 " .. shieldOf(owner)
		elseif owner ~= -1 and shieldOf(player.UserId) ~= "" then
			prompt.ActionText = "Robar (pierdes tu 🛡)"
		else
			prompt.ActionText = "Robar"
		end
		prompt.HoldDuration = Config.HoldSteal
	end
end

local function addMonster(part)
	if bars[part] then
		return
	end
	part:WaitForChild("Accion")
	part:WaitForChild("Favorito")
	if bars[part] or part.Parent == nil then
		return
	end
	local info = Config.Rarities[part:GetAttribute("Rarity")]
	local billboard = make("BillboardGui", {
		Size = UDim2.fromOffset(210, 46),
		StudsOffset = Vector3.new(0, 3.2, 0),
		MaxDistance = 120,
	}, part)
	make("TextLabel", {
		Size = UDim2.fromScale(1, 0.6),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextScaled = true,
		TextColor3 = Color3.fromHex(info.Color),
		TextStrokeTransparency = 0,
		Text = info.Monster .. " · " .. info.Label .. " · +" .. Economy.format(info.Income) .. "/s",
	}, billboard)
	local frame = make("Frame", {
		Position = UDim2.fromScale(0, 0.68),
		Size = UDim2.fromScale(1, 0.32),
		BackgroundColor3 = DARK,
		Visible = false,
	}, billboard)
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, frame)
	local star = make("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
		TextScaled = true,
		Text = "⭐",
		Visible = false,
	}, billboard)
	-- Lo que te acaban de robar se ve a través de las paredes.
	local glow = make("Highlight", {
		FillColor = Color3.fromRGB(255, 120, 30),
		FillTransparency = 0.4,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		Enabled = false,
	}, part)
	bars[part] = { frame = frame, fill = fill, star = star, glow = glow }

	for _, name in { "State", "OwnerId", "Favorite", "Zone", "RevengeFor" } do
		part:GetAttributeChangedSignal(name):Connect(function()
			refresh(part)
		end)
	end
	refresh(part)
end

CollectionService:GetInstanceAddedSignal("Monstruo"):Connect(addMonster)
CollectionService:GetInstanceRemovedSignal("Monstruo"):Connect(function(part)
	bars[part] = nil
end)
for _, part in CollectionService:GetTagged("Monstruo") do
	addMonster(part)
end

---------------------------------------------------------------- Monedas y redes

local function setOffer(button, text, cost, coins)
	button.Visible = true
	button.Text = if cost then text .. "\n💰 " .. Economy.format(cost) else text
	button.BackgroundColor3 = if cost and coins >= cost then GREEN else DARK
end

local function rebirthCost()
	return Economy.rebirthCost(Config.Rebirth, player:GetAttribute("Rebirths") or 0)
end

local function refreshMoney()
	local coins = player:GetAttribute("Coins")
	if coins == nil then
		return -- todavía cargando la partida
	end
	coinsText.Text = "💰 " .. Economy.format(coins) .. "  +" .. Economy.format(player:GetAttribute("Income") or 0) .. "/s"
	noSave.Visible = player:GetAttribute("NoSave") == true

	local net = myNet() + 1
	local nextNet = Config.Nets[net]
	setOffer(
		netButton,
		if nextNet then "Red " .. net .. " (" .. nextNet.Zone .. ")" else "Red máxima",
		nextNet and nextNet.Cost,
		coins
	)
	local slots = player:GetAttribute("Slots") or Config.StartSlots
	local slotCost = Config.SlotCosts[slots - Config.StartSlots + 1]
	setOffer(slotButton, if slotCost then "Hueco " .. slots + 1 else "Huecos al máximo", slotCost, coins)
	setOffer(rebirthButton, "Renacer", rebirthCost(), coins)
end

for _, name in { "Coins", "Income", "NoSave", "Slots" } do
	player:GetAttributeChangedSignal(name):Connect(refreshMoney)
end
for _, name in { "Net", "Rebirths" } do
	player:GetAttributeChangedSignal(name):Connect(function()
		refreshMoney()
		for part in bars do
			refresh(part)
		end
	end)
end
refreshMoney()

netButton.Activated:Connect(function()
	Remotes.BuyNet:FireServer()
end)
slotButton.Activated:Connect(function()
	Remotes.BuySlot:FireServer()
end)
rebirthButton.Activated:Connect(function()
	if (player:GetAttribute("Coins") or 0) < rebirthCost() then
		show("Te faltan monedas para renacer", RED)
		return
	end
	local rebirths = player:GetAttribute("Rebirths") or 0
	confirmText.Text = "Ingresos ×"
		.. Economy.multiplier(Config.Rebirth, rebirths + 1)
		.. " para siempre.\nPierdes monedas, red, huecos comprados y todos los monstruos sin ⭐."
	confirm.Visible = true
end)
confirmNo.Activated:Connect(function()
	confirm.Visible = false
end)
confirmYes.Activated:Connect(function()
	confirm.Visible = false
	Remotes.Rebirth:FireServer()
end)

---------------------------------------------------------------- Cerrojo

local lastShields = ""

local function refreshBases()
	local shields = ""
	local now = workspace:GetServerTimeNow()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for _, floor in CollectionService:GetTagged("Base") do
		local lockedUntil = floor:GetAttribute("LockedUntil") or 0
		local locked = now < lockedUntil
		local mine = floor:GetAttribute("OwnerId") == player.UserId

		-- Los muros solo frenan a los demás. A quien ya está dentro le dejan salir.
		local inside = false
		if root then
			local offset = root.Position - floor.Position
			local reach = Config.Map.BaseHalfSize + 2
			inside = math.abs(offset.X) < reach and math.abs(offset.Z) < reach
		end
		for _, wall in floor:GetChildren() do
			if wall.Name == "Muro" then
				wall.Transparency = if locked then 0.6 else 1
				wall.CanCollide = locked and not mine and not inside
			end
		end

		local shield = floor:GetAttribute("Shield") or ""
		shields ..= tostring(floor:GetAttribute("OwnerId")) .. shield .. ";"
		if mine then
			local left = math.max((floor:GetAttribute("ShieldUntil") or 0) - now, 0)
			shieldText.Text = if shield == ""
				then ""
				elseif left > 0 then string.format("🛡 %s\n%d:%02d", shield, left // 60, left % 60)
				else "🛡 Ya te han robado bastante"
		end

		if mine and player:GetAttribute("Coins") ~= nil then
			lockButton.Visible = true
			local readyAt = if lockedUntil > 0 then lockedUntil + Config.Lock.Cooldown else 0
			if locked then
				lockButton.Text = "🔒 Cerrada\n" .. math.ceil(lockedUntil - now) .. " s"
				lockButton.BackgroundColor3 = Color3.fromRGB(220, 170, 30)
			elseif now < readyAt then
				lockButton.Text = "Recargando\n" .. math.ceil(readyAt - now) .. " s"
				lockButton.BackgroundColor3 = DARK
			else
				lockButton.Text = "🔓 Cerrar base"
				lockButton.BackgroundColor3 = GREEN
			end
		end
	end
	if shields ~= lastShields then
		lastShields = shields
		for part in bars do
			refresh(part)
		end
	end
end

lockButton.Activated:Connect(function()
	Remotes.LockBase:FireServer()
end)

---------------------------------------------------------------- Efectos por fotograma

local shaking = false
RunService.RenderStepped:Connect(function()
	refreshBases()
	local rageAt, max = Config.Fury.RageAt, Config.Fury.Max
	for part, bar in bars do
		local fury = part:GetAttribute("Fury") or 0
		local color = GREEN:Lerp(RED, fury / max)
		bar.frame.Visible = part:GetAttribute("State") == "Carried"
		bar.fill.Size = UDim2.fromScale(fury / max, 1)
		bar.fill.BackgroundColor3 = color

		-- A partir de RageAt se hincha y se pone rojo.
		local rage = math.clamp((fury - rageAt) / (max - rageAt), 0, 1)
		local size = Config.Map.MonsterSize * (1 + 0.4 * rage)
		part.Size = Vector3.new(size, size, size)
		part.Color = Color3.fromHex(Config.Rarities[part:GetAttribute("Rarity")].Color):Lerp(RED, rage)

		if part == carried then
			furyFill.Size = UDim2.fromScale(fury / max, 1)
			furyFill.BackgroundColor3 = color
			furyText.Text = (if fury >= rageAt then "💢 ¡FURIA! " else "Furia ") .. math.floor(fury)
		end
	end

	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local fury = carried and carried:GetAttribute("Fury") or 0
		if fury >= rageAt then
			local power = 0.1 + 0.3 * (fury - rageAt) / (max - rageAt)
			humanoid.CameraOffset = Vector3.new((math.random() - 0.5) * power, (math.random() - 0.5) * power, 0)
			shaking = true
		elseif shaking then
			humanoid.CameraOffset = Vector3.zero
			shaking = false
		end
	end
end)
