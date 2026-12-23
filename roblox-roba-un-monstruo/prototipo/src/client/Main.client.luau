-- Interfaz, controles y efectos. Aquí no se decide nada del juego.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Economy = require(ReplicatedStorage.Shared:WaitForChild("Economy"))
local Fury = require(ReplicatedStorage.Shared:WaitForChild("Fury"))
local Prizes = require(ReplicatedStorage.Shared:WaitForChild("Prizes"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Hands = require(script.Parent:WaitForChild("Hands"))
local Guide = require(script.Parent:WaitForChild("Guide"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local BoostMenu = require(script.Parent:WaitForChild("BoostMenu"))
local BossBar = require(script.Parent:WaitForChild("BossBar"))
local IndexMenu = require(script.Parent:WaitForChild("IndexMenu"))
local Clouds = require(script.Parent:WaitForChild("Clouds"))
local Looks = require(script.Parent:WaitForChild("Looks"))
local Music = require(script.Parent:WaitForChild("Music"))
local Night = require(script.Parent:WaitForChild("Night"))
local PassMenu = require(script.Parent:WaitForChild("PassMenu"))
local PvpButton = require(script.Parent:WaitForChild("PvpButton"))
local Ranking = require(script.Parent:WaitForChild("Ranking"))
local ShopMenu = require(script.Parent:WaitForChild("ShopMenu"))
local Skins = require(script.Parent:WaitForChild("Skins"))
local Sprint = require(script.Parent:WaitForChild("Sprint"))
local Swing = require(script.Parent:WaitForChild("Swing"))
local Weather = require(script.Parent:WaitForChild("Weather"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local make, round = Ui.make, Ui.round
local player = Players.LocalPlayer

local GREEN = Color3.fromRGB(70, 200, 90)
local RED = Color3.fromRGB(230, 60, 50)
local DARK = Color3.fromRGB(30, 30, 40)
local WHITE = Color3.new(1, 1, 1)

---------------------------------------------------------------- Interfaz

local gui = Instance.new("ScreenGui")
gui.Name = "Juego"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local message = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 12),
	Size = UDim2.new(1, -476, 0, 34), -- deja sitio a la columna de la izquierda
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	TextStrokeTransparency = 0.3,
	TextColor3 = WHITE,
	Text = "",
}, gui)

local furyFrame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 56),
	Size = UDim2.new(0.4, 0, 0, 26),
	BackgroundColor3 = DARK,
	Visible = false,
}, gui)
round(furyFrame, 8)
local furyFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = GREEN }, furyFrame)
round(furyFill, 8)
local furyText = make("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	TextColor3 = WHITE,
	TextStrokeTransparency = 0.4,
	Text = "Furia",
}, furyFrame)

-- Letra que hay que pulsar para calmar al monstruo. En móvil se toca.
local calm = make("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(116, 116),
	BackgroundColor3 = WHITE,
	AutoButtonColor = false,
	Font = Enum.Font.GothamBlack,
	TextSize = 74,
	TextColor3 = DARK,
	Text = "",
	Visible = false,
}, gui)
round(calm, 22)
Ui.stroke(calm, Ui.GOLD, 6)
local calmTime = Ui.bar({ Position = UDim2.new(0, 0, 1, 14), Size = UDim2.new(1, 0, 0, 12) }, Ui.GOLD, calm)

local shieldText = make("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0.2, 0),
	Size = UDim2.fromOffset(130, 40),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	TextColor3 = WHITE,
	TextStrokeTransparency = 0.2,
	Text = "",
}, gui)

-- Renacer borra mucho: siempre pide confirmación.
local confirm = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(350, 214),
	BackgroundColor3 = DARK,
	ZIndex = 5,
	Visible = false,
}, gui)
round(confirm, 14)
local confirmText = make("TextLabel", {
	Position = UDim2.fromOffset(16, 12),
	Size = UDim2.new(1, -32, 0, 136),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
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
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		TextColor3 = WHITE,
		ZIndex = 6,
		Text = text,
	}, confirm)
	round(button, 10)
	make("UITextSizeConstraint", { MaxTextSize = 20 }, button)
	return button
end
local confirmNo = confirmButton("Ahora no", RED, 0)
local confirmYes = confirmButton("¡Renacer!", GREEN, 0.5)

local noSave = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -6),
	Size = UDim2.new(0.6, 0, 0, 18),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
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

---------------------------------------------------------------- Furia: letras

local carried: BasePart? = nil
local current: { id: number, key: number, start: number }? = nil

local function clearPrompt()
	current = nil
	calm.Visible = false
end

local function answer(key)
	local prompt = current
	if carried and prompt then -- una letra equivocada cuenta como fallo
		Remotes.FuryAnswer:FireServer(prompt.id, key)
		clearPrompt()
	end
end

-- InputBegan responde al tocar, sin esperar a soltar.
calm.InputBegan:Connect(function(input)
	if current and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
		answer(current.key)
	end
end)

-- En mando, la cruceta: izquierda Q, derecha E, abajo Z.
local PAD = { "DPadLeft", "DPadRight", "DPadDown" }
UserInputService.InputBegan:Connect(function(input)
	if UserInputService:GetFocusedTextBox() then
		return
	end
	for key, letter in Fury.KEYS do
		if input.KeyCode == Enum.KeyCode[letter] or input.KeyCode == Enum.KeyCode[PAD[key]] then
			answer(key)
		end
	end
end)

Remotes.FuryPrompt.OnClientEvent:Connect(function(id, key)
	current = { id = id, key = key, start = os.clock() }
	calm.Text = Fury.KEYS[key]
	-- Sale cerca del centro, cada vez en un sitio
	calm.Position = UDim2.fromScale(0.5 + (math.random() - 0.5) * 0.2, 0.42 + (math.random() - 0.5) * 0.12)
	calmTime(1)
	calm.Visible = true
	task.delay(Config.Fury.PromptWindow, function()
		if current and current.id == id then
			clearPrompt()
		end
	end)
end)

Remotes.FuryResult.OnClientEvent:Connect(function(result)
	if result == "ok" then
		show("¡Bien! Se calma", GREEN)
	else
		show("¡Fallo! Se enfada más", RED)
	end
end)

Remotes.CarryChanged.OnClientEvent:Connect(function(part)
	carried = part
	clearPrompt()
	furyFrame.Visible = part ~= nil
	-- Cargando no se usan los botones del mundo.
	ProximityPromptService.Enabled = part == nil
	if part then
		show("¡Llévalo a tu base! Pulsa la letra que salga para calmarlo", WHITE)
	end
end)

Remotes.Notice.OnClientEvent:Connect(function(text, kind)
	show(text, if kind == "good" then GREEN else RED)
end)

-- `stun`: segundos tumbado en el suelo.
local stunToken = 0
Remotes.Knock.OnClientEvent:Connect(function(velocity, stun)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		root.AssemblyLinearVelocity += velocity
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		if stun and humanoid then
			stunToken += 1
			local token = stunToken
			humanoid.PlatformStand = true
			root.CFrame *= CFrame.Angles(math.rad(80), 0, 0) -- cae de espaldas
			task.delay(stun, function()
				if token == stunToken then -- si le han vuelto a dar, sigue en el suelo
					humanoid.PlatformStand = false
					humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end)
		end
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

local bars = {} -- [Part] = { frame, fill, glow }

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
	prompt.Enabled = home
	local revenge = part:GetAttribute("RevengeFor") == player.UserId
	local rarity, variant, level = part:GetAttribute("Rarity"), part:GetAttribute("Variant"), part:GetAttribute("Level")
	-- Lo que cuesta capturarlo. Con tu base vacía, los comunes son gratis (igual que en el servidor).
	local price = Economy.captureCost(Config, rarity, variant)
	local priceText = "💰 " .. Economy.format(price)
	if rarity == Config.RarityOrder[1] and variant == "" and not player:GetAttribute("HasMonsters") then
		priceText = "¡Gratis!"
	end
	if bars[part] then
		bars[part].glow.Enabled = revenge
		bars[part].info.Text = Config.Rarities[rarity].Label
			.. " · +" .. Economy.format(Economy.monsterIncome(Config, rarity, variant, level)) .. "/s"
			.. (if level > 0 then " (×" .. Economy.boost(Config, level) .. ")" else "")
			.. (if owner == 0 then " · " .. priceText else "")
	end
	if owner == player.UserId then
		prompt.ActionText = "Vender por " .. Economy.format(
			math.floor(
				Economy.monsterIncome(Config, part:GetAttribute("Rarity"), part:GetAttribute("Variant"), part:GetAttribute("Level"))
					* Config.SellSeconds
					* Economy.multiplier(Config.Rebirth, player:GetAttribute("Rebirths") or 0)
			)
		)
		prompt.HoldDuration = Config.HoldWild
	elseif owner == 0 then
		local zone = part:GetAttribute("Zone") or 1
		prompt.ActionText = if zone > myNet() then "🔒 Necesitas la red " .. zone else "Capturar · " .. priceText
		prompt.HoldDuration = Config.HoldWild
	else
		if revenge then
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
	if bars[part] or part.Parent == nil then
		return
	end
	local info, variant = Config.Rarities[part:GetAttribute("Rarity")], part:GetAttribute("Variant")
	local special = Config.Variants[variant]
	local billboard = make("BillboardGui", {
		Size = UDim2.fromOffset(200, 58),
		StudsOffset = Vector3.new(0, 3.4, 0),
		MaxDistance = 120,
	}, part)
	make("TextLabel", {
		Size = UDim2.fromScale(1, 0.4),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		TextColor3 = Color3.fromHex(if special then special.Color else info.Color),
		TextStrokeTransparency = 0,
		Text = (if special then special.Icon .. " " else "") .. Economy.monsterName(Config, part:GetAttribute("Species"), variant),
	}, billboard)
	local infoText = make("TextLabel", {
		Position = UDim2.fromScale(0, 0.4),
		Size = UDim2.fromScale(1, 0.32),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextScaled = true,
		TextColor3 = WHITE,
		TextStrokeTransparency = 0.2,
		Text = "",
	}, billboard)
	local frame = make("Frame", {
		Position = UDim2.fromScale(0, 0.76),
		Size = UDim2.fromScale(1, 0.24),
		BackgroundColor3 = DARK,
		Visible = false,
	}, billboard)
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, frame)
	local model = Looks.add(part)
	-- Lo que te acaban de robar se ve a través de las paredes.
	local glow = make("Highlight", {
		FillColor = Color3.fromRGB(255, 120, 30),
		FillTransparency = 0.4,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		Enabled = false,
	}, model)
	bars[part] = { frame = frame, fill = fill, glow = glow, info = infoText }

	for _, name in { "State", "OwnerId", "Zone", "RevengeFor", "Level" } do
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

---------------------------------------------------------------- Partida y renacer

local function refreshSave()
	noSave.Visible = player:GetAttribute("NoSave") == true
end
player:GetAttributeChangedSignal("NoSave"):Connect(refreshSave)
refreshSave()
for _, name in { "Net", "Rebirths", "HasMonsters" } do
	player:GetAttributeChangedSignal(name):Connect(function()
		for part in bars do
			refresh(part)
		end
	end)
end

-- El servidor avisa al pisar la placa de renacer y al salir de ella.
Remotes.RebirthOffer.OnClientEvent:Connect(function(open)
	if open then
		local rebirths = player:GetAttribute("Rebirths") or 0
		local prize = Prizes.Rebirth[rebirths + 1]
		local gift = if prize then Ui.item(if prize.Bat then "Bat" else "Aura", prize.Bat or prize.Aura).Name else "Caja legendaria gratis"
		confirmText.Text = "🎁 " .. gift .. "\nIngresos "
			.. Economy.times(Config.Rebirth, rebirths + 1)
			.. " para siempre.\nPierdes TODO: monstruos, monedas, red, huecos, pisos y mejoras.\nConservas el pase, el índice, los bates y las auras."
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
	elseif kind == "Velocidad" then
		local rule, level = Config.Upgrades.Speed, player:GetAttribute("Speed") or 0
		local speed = Config.WalkSpeed + level * rule.Step
		if level >= rule.Max then
			return "👟 Velocidad " .. speed .. "\n(máximo)", false
		end
		local cost = Economy.upgradeCost(rule, level)
		return "👟 Velocidad\n" .. speed .. " → " .. speed + rule.Step .. "\n💰 " .. Economy.format(cost), coins >= cost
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
	if mine and plate:GetAttribute("Kind") == "Red" then
		local nextNet = Config.Nets[myNet() + 1]
		label.TextColor3 = if nextNet then Color3.fromHex(nextNet.Text) else WHITE
	end
	-- Apagada si aún no puedes usarla
	local color = Color3.fromHex(PLATE_COLORS[plate:GetAttribute("Kind")])
	plate.Color = if ready then color else color:Lerp(Color3.fromRGB(190, 194, 202), 0.7)
	plate.Material = if ready then Enum.Material.Neon else Enum.Material.SmoothPlastic
end

local lastShields = ""

local function refreshBases()
	local shields = ""
	local now = workspace:GetServerTimeNow()
	for _, floor in CollectionService:GetTagged("Base") do
		local lockedUntil = floor:GetAttribute("LockedUntil") or 0
		local locked = now < lockedUntil
		local mine = floor:GetAttribute("OwnerId") == player.UserId

		-- Los muros solo frenan a los demás. Quien se queda dentro muere (lo decide el servidor).
		for _, wall in floor:GetChildren() do
			if wall.Name == "Muro" then
				wall.Transparency = if locked then 0.6 else 1
				wall.CanCollide = locked and not mine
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
Weather.start(gui)
Clouds.start()
BossBar.start(gui)
Guide.start(gui)
local pvpButton = PvpButton.start(gui)
Music.start(pvpButton)
Night.start(pvpButton)
Ranking.start()
Sprint.start(gui)
Hud.start(gui, {
	Skins = Skins.start(gui),
	Pass = PassMenu.start(gui),
	Shop = ShopMenu.start(gui),
	Index = IndexMenu.start(gui),
	Boost = BoostMenu.start(gui),
})
Remotes.BatHit.OnClientEvent:Connect(Swing.hit)
RunService.PreSimulation:Connect(Hands.step)
RunService.RenderStepped:Connect(function(dt)
	refreshBases()
	Looks.step(os.clock(), dt)
	Swing.step()
	Night.step()
	Weather.step(dt)
	Clouds.step(workspace:GetServerTimeNow(), math.max(Weather.dark, Night.dark * 0.6))
	PvpButton.step()
	BossBar.step()
	Music.step(dt)
	Guide.step(carried ~= nil)
	Hud.step(dt)
	if current then
		calmTime(1 - (os.clock() - current.start) / Config.Fury.PromptWindow)
	end
	Skins.step(os.clock())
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
