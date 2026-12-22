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
local Hands = require(script.Parent:WaitForChild("Hands"))
local Looks = require(script.Parent:WaitForChild("Looks"))
local Skins = require(script.Parent:WaitForChild("Skins"))
local Sprint = require(script.Parent:WaitForChild("Sprint"))
local Swing = require(script.Parent:WaitForChild("Swing"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local make, round = Ui.make, Ui.round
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

local shieldText = make("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0.2, 0),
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
		prompt.HoldDuration = Config.HoldSteal - (player:GetAttribute("Steal") or 0) * Config.Upgrades.Steal.Step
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
	local model = Looks.add(part)
	-- Lo que te acaban de robar se ve a través de las paredes.
	local glow = make("Highlight", {
		FillColor = Color3.fromRGB(255, 120, 30),
		FillTransparency = 0.4,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		Enabled = false,
	}, model)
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
	Looks.remove(part)
end)
for _, part in CollectionService:GetTagged("Monstruo") do
	addMonster(part)
end

---------------------------------------------------------------- Monedas y redes

local function refreshMoney()
	local coins = player:GetAttribute("Coins")
	if coins == nil then
		return -- todavía cargando la partida
	end
	coinsText.Text = "💰 " .. Economy.format(coins) .. "  +" .. Economy.format(player:GetAttribute("Income") or 0) .. "/s"
	noSave.Visible = player:GetAttribute("NoSave") == true
end

for _, name in { "Coins", "Income", "NoSave" } do
	player:GetAttributeChangedSignal(name):Connect(refreshMoney)
end
for _, name in { "Net", "Rebirths", "Steal" } do
	player:GetAttributeChangedSignal(name):Connect(function()
		refreshMoney()
		for part in bars do
			refresh(part)
		end
	end)
end
refreshMoney()

-- El servidor avisa al pisar la placa de renacer y al salir de ella.
Remotes.RebirthOffer.OnClientEvent:Connect(function(open)
	if open then
		local rebirths = player:GetAttribute("Rebirths") or 0
		confirmText.Text = "Ingresos ×"
			.. Economy.multiplier(Config.Rebirth, rebirths + 1)
			.. " para siempre.\nPierdes monedas, red"
			.. (if (player:GetAttribute("Slots") or 0) > Config.GroundSlots then "" else ", huecos comprados")
			.. " y todos los monstruos sin ⭐. Conservas bates y mejoras."
	end
	confirm.Visible = open
end)
confirmNo.Activated:Connect(function()
	confirm.Visible = false
end)
confirmYes.Activated:Connect(function()
	confirm.Visible = false
	Remotes.Rebirth:FireServer()
end)

---------------------------------------------------------------- Placas y cerrojo

local PLATE_COLORS = {}
for _, info in Config.Map.Plates do
	PLATE_COLORS[info[1]] = info[2]
end
local UPGRADE_PLATES = { Velocidad = { "Speed", "👟 Velocidad " }, Robo = { "Steal", "🖐 Robar rápido " } }

-- Devuelve el texto de la placa y si se puede usar ahora.
local function plateInfo(kind, now, lockedUntil)
	local coins = player:GetAttribute("Coins") or 0
	if kind == "Red" then
		local nextNet = Config.Nets[myNet() + 1]
		if not nextNet then
			return "Red máxima", false
		end
		return "Red: " .. nextNet.Zone .. "\n💰 " .. Economy.format(nextNet.Cost), coins >= nextNet.Cost
	elseif kind == "Hueco" then
		local slots = player:GetAttribute("Slots") or Config.StartSlots
		local cost = Config.SlotCosts[slots - Config.StartSlots + 1]
		if not cost then
			return "Huecos al máximo", false
		end
		return (if slots >= Config.GroundSlots then "Piso: hueco " else "Hueco ") .. slots + 1 .. "\n💰 " .. Economy.format(cost), coins >= cost
	elseif UPGRADE_PLATES[kind] then
		local name, label = UPGRADE_PLATES[kind][1], UPGRADE_PLATES[kind][2]
		local rule, level = Config.Upgrades[name], player:GetAttribute(name) or 0
		if level >= rule.Max then
			return label .. "\nal máximo", false
		end
		local cost = Economy.upgradeCost(rule, level)
		return label .. level + 1 .. "\n💰 " .. Economy.format(cost), coins >= cost
	elseif kind == "Renacer" then
		local cost = Economy.rebirthCost(Config.Rebirth, player:GetAttribute("Rebirths") or 0)
		return "Renacer\n💰 " .. Economy.format(cost), coins >= cost
	end
	local readyAt = if lockedUntil > 0 then lockedUntil + Config.Lock.Cooldown else 0
	if now < lockedUntil then
		return "🔒 Cerrada\n" .. math.ceil(lockedUntil - now) .. " s", true
	elseif now < readyAt then
		return "Recargando\n" .. math.ceil(readyAt - now) .. " s", false
	end
	return "🔓 Cerrar\nbase", true
end

local function refreshPlate(plate, mine, now, lockedUntil)
	local label = plate:FindFirstChildWhichIsA("TextLabel", true)
	if not label then
		return
	end
	local text, ready = "", false
	if mine and player:GetAttribute("Coins") ~= nil then
		text, ready = plateInfo(plate:GetAttribute("Kind"), now, lockedUntil)
	end
	label.Text = text
	-- Apagada si aún no puedes usarla
	local color = Color3.fromHex(PLATE_COLORS[plate:GetAttribute("Kind")])
	plate.Color = if ready then color else color:Lerp(Color3.fromRGB(190, 194, 202), 0.7)
	plate.Material = if ready then Enum.Material.Neon else Enum.Material.SmoothPlastic
end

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

		if mine and locked then
			shieldText.Text = "🔒 Base cerrada\n" .. math.ceil(lockedUntil - now) .. " s"
		end
		for _, plate in floor:GetChildren() do
			if plate.Name == "Placa" then
				refreshPlate(plate, mine, now, lockedUntil)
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

---------------------------------------------------------------- Efectos por fotograma

local shaking = false
Swing.start()
Sprint.start(gui)
Skins.start(gui)
Remotes.BatHit.OnClientEvent:Connect(Swing.hit)
RunService.PreSimulation:Connect(Hands.step)
RunService.RenderStepped:Connect(function(dt)
	refreshBases()
	Looks.step(os.clock(), dt)
	Swing.step()
	Sprint.step(carried ~= nil, dt)
	local rageAt, max = Config.Fury.RageAt, Config.Fury.Max
	for part, bar in bars do
		local fury = part:GetAttribute("Fury") or 0
		local color = GREEN:Lerp(RED, fury / max)
		bar.frame.Visible = part:GetAttribute("State") == "Carried"
		bar.fill.Size = UDim2.fromScale(fury / max, 1)
		bar.fill.BackgroundColor3 = color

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
