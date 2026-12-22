-- Dibuja los eventos climáticos: cielo, lluvia, rayos, meteoritos y huracán. El daño lo decide el servidor.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Climate = require(Shared:WaitForChild("Climate"))
local Config = require(Shared:WaitForChild("Config"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer

local Weather = {}
local banner, bannerText, bannerTip = nil, nil, nil
local folder = Instance.new("Folder")
folder.Name = "Clima"
folder.Parent = workspace

local function part(shape, size, color, material, transparency)
	local object = Instance.new("Part")
	object.Shape = shape
	object.Size = size
	object.Color = color
	object.Material = material
	object.Transparency = transparency
	object.Anchored = true
	object.CanCollide, object.CanTouch, object.CanQuery = false, false, false
	object.CastShadow = false
	object.Parent = folder
	return object
end

local FLAT = CFrame.Angles(0, 0, math.rad(90)) -- los cilindros de Roblox están tumbados

-- Explosión solo visual: ni empuja ni rompe nada.
function Weather.boom(position, radius)
	local explosion = Instance.new("Explosion")
	explosion.BlastPressure = 0
	explosion.DestroyJointRadiusPercent = 0
	explosion.ExplosionType = Enum.ExplosionType.NoCraters
	explosion.BlastRadius = radius
	explosion.Position = position
	explosion.Parent = workspace
	local flash = part(Enum.PartType.Ball, Vector3.new(2, 2, 2), Color3.fromRGB(255, 170, 50), Enum.Material.Neon, 0.2)
	flash.Position = position
	TweenService:Create(flash, TweenInfo.new(0.45), { Size = Vector3.one * radius * 2, Transparency = 1 }):Play()
	Debris:AddItem(flash, 0.6)
end

---------------------------------------------------------------- Rayos y meteoritos

local falling = {}

local function lightning(position)
	local from = position + Vector3.new(math.random(-20, 20), 130, math.random(-20, 20))
	for i = 1, 8 do
		local to = from:Lerp(position, 1 / (9 - i))
		if i < 8 then
			to += Vector3.new(math.random(-7, 7), 0, math.random(-7, 7))
		end
		local bolt = part(Enum.PartType.Block, Vector3.new(0.9, 0.9, (to - from).Magnitude), Color3.fromRGB(255, 250, 200), Enum.Material.Neon, 0)
		bolt.CFrame = CFrame.lookAt((from + to) * 0.5, to)
		Debris:AddItem(bolt, 0.22)
		from = to
	end
	Lighting.ExposureCompensation = 1.2
	TweenService:Create(Lighting, TweenInfo.new(0.35), { ExposureCompensation = 0 }):Play()
end

-- Altura del suelo contando las colinas, que son puntas de esferas enterradas.
local function groundAt(x, z)
	local height = 0
	for _, hill in CollectionService:GetTagged("Colina") do
		local dx, dz, radius = x - hill.Position.X, z - hill.Position.Z, hill.Size.X / 2
		local inside = radius * radius - dx * dx - dz * dz
		if inside > 0 then
			height = math.max(height, hill.Position.Y + math.sqrt(inside))
		end
	end
	return height
end

Remotes.Strike.OnClientEvent:Connect(function(kind, position, at)
	local rule = Climate.Strikes[kind]
	-- El círculo se pone a la altura del punto más alto que cubre, para que no lo tape una colina.
	local top = groundAt(position.X, position.Z)
	for i = 1, 8 do
		local angle = i / 8 * math.pi * 2
		top = math.max(top, groundAt(position.X + math.cos(angle) * rule.Radius, position.Z + math.sin(angle) * rule.Radius))
	end
	position = Vector3.new(position.X, top, position.Z)
	local color = Color3.fromHex(Climate.Kinds[kind].Color)
	-- Círculo de aviso: el borde marca la zona mortal y el centro se llena hasta el impacto.
	local ring = part(Enum.PartType.Cylinder, Vector3.new(0.12, rule.Radius * 2, rule.Radius * 2), color, Enum.Material.Neon, 0.65)
	ring.CFrame = CFrame.new(position + Vector3.new(0, 0.5, 0)) * FLAT
	local fill = part(Enum.PartType.Cylinder, Vector3.new(0.14, 1, 1), Color3.fromRGB(255, 40, 30), Enum.Material.Neon, 0.35)
	fill.CFrame = CFrame.new(position + Vector3.new(0, 0.55, 0)) * FLAT
	local rock = nil
	if kind == "Meteoritos" then
		rock = part(Enum.PartType.Ball, Vector3.new(7, 7, 7), Color3.fromRGB(70, 48, 42), Enum.Material.Slate, 0)
		rock.Position = position + Vector3.new(60, 170, 40)
		Ui.make("Fire", { Size = 18, Heat = 0, Color = color }, rock)
		Ui.make("PointLight", { Range = 30, Color = color }, rock)
	end
	table.insert(falling, { kind = kind, rule = rule, position = position, at = at, ring = ring, fill = fill, rock = rock })
end)

local function stepStrikes(now)
	for i = #falling, 1, -1 do
		local strike = falling[i]
		local left = strike.at - now
		local done = math.clamp(1 - left / strike.rule.Warn, 0, 1)
		local width = math.max(strike.rule.Radius * 2 * done, 0.5)
		strike.fill.Size = Vector3.new(0.14, width, width)
		if strike.rock then
			strike.rock.Position = strike.position + Vector3.new(60, 170, 40) * (1 - done)
		end
		if left <= 0 then
			table.remove(falling, i)
			for _, object in { strike.ring, strike.fill, strike.rock } do
				object:Destroy()
			end
			if strike.kind == "Tormenta" then
				lightning(strike.position)
			else
				Weather.boom(strike.position + Vector3.new(0, 2, 0), strike.rule.Radius)
			end
		end
	end
end

---------------------------------------------------------------- Lluvia: hilos que caen alrededor de la cámara

local DROPS, AREA, TALL = 140, 70, 60
local drops = {}

-- `strength` de 0 a 1: cuántas gotas caen.
local function stepRain(strength, now)
	if strength <= 0 then
		for _, drop in drops do
			drop.part:Destroy()
		end
		table.clear(drops)
		return
	end
	if #drops == 0 then
		for i = 1, DROPS do
			drops[i] = {
				part = part(Enum.PartType.Block, Vector3.new(0.07, 3.2, 0.07), Color3.fromRGB(190, 220, 255), Enum.Material.SmoothPlastic, 0.45),
				x = math.random() * AREA,
				z = math.random() * AREA,
				y = math.random() * TALL,
			}
		end
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local parts, frames = table.create(DROPS), table.create(DROPS)
	for i, drop in drops do
		-- Cada gota tiene su sitio fijo en el mundo, repetido cada AREA studs.
		local x = eye.X + (drop.x - eye.X) % AREA - AREA / 2
		local z = eye.Z + (drop.z - eye.Z) % AREA - AREA / 2
		local y = eye.Y - TALL / 2 + (drop.y - now * 95) % TALL
		if i > strength * DROPS then
			y += 5000 -- todavía no toca
		end
		parts[i], frames[i] = drop.part, CFrame.new(x, y, z)
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

---------------------------------------------------------------- Huracán

local RINGS, DUST = 16, 36
local funnel, center = nil, nil

-- El tamaño y el tirón crecen con `strength`.
local function stepTornado(source, strength, now, dt)
	if not source then
		if funnel then
			for _, object in funnel do
				object:Destroy()
			end
			funnel, center = nil, nil
		end
		return
	end
	if not funnel then
		funnel, center = {}, source.Position
		for i = 1, RINGS do
			local shade = 120 + i * 6
			local width = 7 + (i / RINGS) ^ 1.6 * 48
			funnel[i] = part(Enum.PartType.Cylinder, Vector3.new(4.6, width, width), Color3.fromRGB(shade, shade + 4, shade + 14), Enum.Material.SmoothPlastic, 0.5)
		end
		for i = 1, DUST do
			local size = 0.8 + (i % 4) * 0.6
			local color = if i % 3 == 0 then Color3.fromRGB(94, 160, 80) else Color3.fromRGB(120, 95, 70)
			funnel[RINGS + i] = part(Enum.PartType.Block, Vector3.new(size, size, size), color, Enum.Material.SmoothPlastic, 0)
		end
	end
	center = center:Lerp(source.Position, math.min(dt * 8, 1))
	local grow = 0.15 + 0.85 * strength
	local parts, frames = {}, {}
	for i, object in funnel do
		if i <= RINGS then
			-- El embudo se retuerce más cuanto más alto
			local sway = i / RINGS * 6
			local offset = Vector3.new(math.sin(now * 2.2 + i * 0.45) * sway, i * 4.2 - 2, math.cos(now * 1.9 + i * 0.45) * sway)
			frames[i] = CFrame.new(center + offset * grow) * FLAT
			local width = (7 + (i / RINGS) ^ 1.6 * 48) * grow
			object.Size = Vector3.new(4.6 * grow, width, width)
			object.Transparency = 1 - 0.5 * math.min(strength * 2, 1)
		else
			local n = i - RINGS
			local height = (n * 7.3 + now * 9) % 62
			local reach = 6 + (height / 62) ^ 1.4 * 26
			local angle = now * 4.5 + n * 2.4
			frames[i] = CFrame.new(center + Vector3.new(math.cos(angle) * reach, height, math.sin(angle) * reach) * grow) * CFrame.Angles(angle, n, 0)
		end
		parts[i] = object
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	-- Arrastra a tu personaje, más cuanto más cerca. De cerca, solo se escapa corriendo.
	local rule = Climate.Tornado
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and humanoid and humanoid.Health > 0 then
		local position = root.Position
		local way = Vector3.new(center.X - position.X, 0, center.Z - position.Z)
		if way.Magnitude < rule.Pull and way.Magnitude > 1 and not Climate.isSafe(position.X, position.Z, Config.Map.Bases, Config.Map.BaseHalfSize, 0) then
			root.CFrame += way.Unit * rule.PullSpeed * strength * (1 - way.Magnitude / rule.Pull) * dt
		end
	end
end

---------------------------------------------------------------- Cielo y cartel

local sky = nil
local shownSky = 0

-- `level` de 0 (despejado) a 1 (todo el evento).
local function setSky(kind, level)
	if not sky then
		sky = { Brightness = Lighting.Brightness, OutdoorAmbient = Lighting.OutdoorAmbient, FogColor = Lighting.FogColor, FogEnd = Lighting.FogEnd }
	end
	if level == shownSky then
		return
	end
	shownSky = level
	local info = Climate.Kinds[kind]
	if level <= 0 or not info then
		for key, value in sky do
			Lighting[key] = value
		end
		return
	end
	local dark = info.Dark * level
	local tint = if kind == "Meteoritos" then Color3.fromRGB(150, 80, 60) else Color3.fromRGB(105, 118, 140)
	Lighting.Brightness = sky.Brightness * (1 - dark * 0.6)
	Lighting.OutdoorAmbient = sky.OutdoorAmbient:Lerp(tint, dark * 0.7)
	Lighting.FogColor = tint
	-- La niebla se acerca desde muy lejos: cada mitad del camino se nota igual.
	Lighting.FogEnd = 30000 * ((900 - info.Dark * 400) / 30000) ^ level
end

function Weather.start(gui)
	banner = Ui.frame({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 88),
		Size = UDim2.fromOffset(300, 46),
		BackgroundColor3 = Ui.DARK,
		BackgroundTransparency = 0.15,
		Visible = false,
	}, 12, gui)
	Ui.stroke(banner, Ui.WHITE, 2)
	bannerText = Ui.text({ Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 22) }, 18, banner)
	bannerTip = Ui.text({ Position = UDim2.fromOffset(8, 26), Size = UDim2.new(1, -16, 0, 15), TextColor3 = Ui.MUTED }, 12, banner)
	Remotes.Boom.OnClientEvent:Connect(Weather.boom)
end

function Weather.step(dt)
	local kind = workspace:GetAttribute("Weather") or ""
	local now = workspace:GetServerTimeNow()
	local info = Climate.Kinds[kind]
	local active = info ~= nil and now >= (workspace:GetAttribute("WeatherStart") or 0)
	local strength = 0
	if info then
		local startAt, endAt = workspace:GetAttribute("WeatherStart"), workspace:GetAttribute("WeatherEnd")
		local fade = Config.Weather.Fade
		strength = Climate.strength(now, startAt, endAt, fade)
		-- El cielo empieza a oscurecerse ya en el aviso.
		local warning = Config.Weather.Warning
		local dusk = (now - startAt + warning) / (warning + fade)
		setSky(kind, math.clamp(math.min(dusk, (endAt - now) / fade), 0, 1))
	elseif shownSky > 0 then
		setSky(kind, 0)
	end
	banner.Visible = info ~= nil
	if info then
		local target = workspace:GetAttribute(if active then "WeatherEnd" else "WeatherStart")
		local left = math.max(math.ceil(target - now), 0)
		bannerText.Text = info.Icon .. " " .. info.Label .. (if active then ": " else " en ") .. left .. " s"
		bannerText.TextColor3 = Color3.fromHex(info.Color)
		bannerTip.Text = info.Tip
	end
	stepRain(if kind == "Lluvia" or kind == "Tormenta" or kind == "Huracan" then strength else 0, now)
	stepStrikes(now)
	stepTornado(workspace:FindFirstChild("Huracan"), strength, now, dt)
end

return Weather
