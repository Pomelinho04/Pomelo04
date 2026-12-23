-- Piezas comunes de la interfaz.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Auras = require(Shared:WaitForChild("Auras"))
local Bats = require(Shared:WaitForChild("Bats"))
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local MonsterArt = require(Shared:WaitForChild("MonsterArt"))
local Shapes = require(Shared:WaitForChild("Shapes"))

local Ui = {}
Ui.DARK = Color3.fromRGB(24, 25, 38)
Ui.PANEL = Color3.fromRGB(42, 44, 64)
Ui.SOFT = Color3.fromRGB(62, 65, 92)
Ui.MUTED = Color3.fromRGB(176, 180, 205)
Ui.WHITE = Color3.new(1, 1, 1)
Ui.GOLD = Color3.fromRGB(255, 205, 60)
Ui.GREEN = Color3.fromRGB(70, 200, 90)
Ui.RED = Color3.fromRGB(230, 60, 50)
Ui.PURPLE = Color3.fromRGB(150, 95, 240)

function Ui.make(className, properties, parent)
	local object = Instance.new(className)
	for key, value in properties do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local make = Ui.make

function Ui.round(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

function Ui.stroke(parent, color, thickness)
	return make("UIStroke", { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

local function with(base, properties)
	for key, value in properties do
		base[key] = value
	end
	return base
end

function Ui.frame(properties, radius, parent)
	local frame = make("Frame", with({ BackgroundColor3 = Ui.PANEL, BorderSizePixel = 0 }, properties), parent)
	if radius then
		Ui.round(frame, radius)
	end
	return frame
end

-- Texto que se ajusta a su caja, sin pasar de `max`.
function Ui.text(properties, max, parent)
	local label = make("TextLabel", with({
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		TextColor3 = Ui.WHITE,
		Text = "",
	}, properties), parent)
	make("UITextSizeConstraint", { MaxTextSize = max }, label)
	return label
end

function Ui.button(properties, radius, max, parent)
	local button = make("TextButton", with({
		BackgroundColor3 = Ui.SOFT,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		TextColor3 = Ui.WHITE,
		Text = "",
	}, properties), parent)
	Ui.round(button, radius)
	make("UITextSizeConstraint", { MaxTextSize = max }, button)
	return button
end

-- Un artículo con Robux solo se puede comprar si tiene número. En Studio se prueba gratis.
function Ui.forSale(id)
	return id ~= 0 or RunService:IsStudio()
end

function Ui.bar(properties, color, parent)
	local back = Ui.frame(with({ BackgroundColor3 = Ui.SOFT }, properties), 6, parent)
	local fill = Ui.frame({ BackgroundColor3 = color, Size = UDim2.fromScale(0, 1), ZIndex = back.ZIndex }, 6, back)
	return function(part)
		fill.Size = UDim2.fromScale(math.clamp(part, 0, 1), 1)
	end, back
end

-- En pantallas bajas (móviles), encoge `object` a `small`. Se ajusta solo si cambia el tamaño.
local PHONE_HEIGHT = 500
function Ui.shrink(object, small)
	local camera = workspace.CurrentCamera
	local scale = make("UIScale", {}, object)
	local function fit()
		scale.Scale = if camera.ViewportSize.Y < PHONE_HEIGHT then small else 1
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
end

-- Ventana grande con título y botón de cerrar. Solo hay una abierta a la vez.
local windows = {}
function Ui.window(gui, title)
	local panel = Ui.frame({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.94, 0.9),
		BackgroundColor3 = Ui.DARK,
		Active = true, -- los toques no pasan al juego
		ZIndex = 3,
		Visible = false,
	}, 16, gui)
	make("UISizeConstraint", { MaxSize = Vector2.new(780, 480) }, panel)
	Ui.shrink(panel, 0.88)
	Ui.stroke(panel, Ui.SOFT, 3)
	Ui.text({ Position = UDim2.fromOffset(18, 9), Size = UDim2.new(0.4, 0, 0, 30), TextXAlignment = Enum.TextXAlignment.Left, Text = title, ZIndex = 4 }, 24, panel)
	local close = Ui.button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(40, 32), BackgroundColor3 = Ui.RED, Text = "X", ZIndex = 4 }, 9, 18, panel)
	table.insert(windows, panel)
	local function toggle()
		local show = not panel.Visible
		Ui.closeAll()
		panel.Visible = show
	end
	close.Activated:Connect(toggle)
	return panel, toggle
end

function Ui.closeAll()
	for _, panel in windows do
		panel.Visible = false
	end
end

function Ui.item(kind, id)
	return if kind == "Bat" then Bats.Items[id] else Auras.Items[id]
end

function Ui.itemColor(kind, id)
	return Color3.fromHex(if kind == "Bat" then Bats.Rarities[Bats.Items[id].Rarity].Color else Auras.Items[id].Color)
end

-- Dibujo de un bate o un monstruo (en 3D), o de un aura. Con `owned` a false, solo la silueta.
function Ui.picture(properties, parent)
	local z = properties.ZIndex
	local holder = make("Frame", with({ BackgroundTransparency = 1 }, properties), parent)
	local view = make("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(175, 175, 185),
		LightColor = Ui.WHITE,
		ZIndex = z,
	}, holder)
	local camera = make("Camera", { FieldOfView = 40, CFrame = CFrame.new(0, 0, 7.8) }, view)
	view.CurrentCamera = camera

	local glow = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), BorderSizePixel = 0, ZIndex = z, Visible = false }, holder)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, glow)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, glow)
	local gradient = make("UIGradient", { Rotation = 60 }, glow)
	local icon = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.6), BackgroundTransparency = 1, TextScaled = true, Font = Enum.Font.GothamBlack, ZIndex = z, Text = "" }, glow)

	local picture = { holder = holder, shown = nil }
	function picture.set(kind, id, owned)
		view.Visible = kind ~= "Aura"
		glow.Visible = kind == "Aura"
		if kind == "Aura" then
			local item = Auras.Items[id]
			gradient.Color = if owned
				then ColorSequence.new(Color3.fromHex(item.Color), Color3.fromHex(item.Color2))
				else ColorSequence.new(Color3.fromRGB(20, 20, 30), Color3.fromRGB(60, 62, 80))
			icon.Text = item.Icon
			icon.TextTransparency = if owned then 0 else 0.6
			return
		end
		view.ImageColor3 = if owned then Ui.WHITE else Color3.new(0, 0, 0)
		if picture.shown ~= id then
			picture.shown = id
			local old = view:FindFirstChild("Bate")
			if old then
				old:Destroy()
			end
			local model = make("Model", { Name = "Bate" }, nil)
			local pieces, variant, pose = nil, "", CFrame.new(0, -0.15, 0) * CFrame.Angles(0, 0, math.rad(-32))
			if kind == "Monster" then
				local species
				species, variant = Economy.parse(Config, id)
				pieces = MonsterArt[Config.Species[species].Name]
				pose = CFrame.new(0, -0.2, 1.6) * CFrame.Angles(math.rad(10), math.pi - 0.45, 0)
			else
				pieces = Bats.Items[id].Pieces
			end
			for _, piece in pieces do
				if piece.tag == "brow" then
					continue -- solo se ven con la Furia
				end
				local part = Shapes.make(piece)
				Shapes.dress(part, piece, variant)
				part.CFrame = pose * Shapes.offset(piece)
				part.Parent = model
			end
			model.Parent = view
		end
	end
	function picture.turn(angle)
		camera.CFrame = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, 7.8)
	end
	return picture
end

return Ui
