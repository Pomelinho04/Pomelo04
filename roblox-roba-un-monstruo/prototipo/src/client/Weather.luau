-- Dibuja los eventos climáticos: cielo, lluvia, rayos, meteoritos y huracán. El daño lo decide el servidor.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Climate = require(Shared:WaitForChild("Climate"))
local Config = require(Shared:WaitForChild("Config"))
local MapArt = require(Shared:WaitForChild("MapArt"))
local Night = require(script.Parent:WaitForChild("Night"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer

local Weather = { dark = 0 } -- dark: cuánto se ha oscurecido el cielo, de 0 a 1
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
	Sounds.at("Explosion", position)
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
	Sounds.at("Thunder", position)
	Lighting.ExposureCompensation = 1.2
	TweenService:Create(Lighting, TweenInfo.new(0.35), { ExposureCompensation = 0 }):Play()
end

-- Altura del suelo contando las montañas del mapa.
local function groundAt(x, z)
	local hills = workspace:FindFirstChild("Mapa") and workspace.Mapa:FindFirstChild("Colinas")
	if not hills then
		return 0
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { hills }
	local hit = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -60, 0), params)
	return if hit then hit.Position.Y else 0
end

-- Cráter más cercano a un punto.
local CONES = MapArt.cones(Config.Map.Zones)
local CRATER = MapArt.Crater + 1
local function nearestCrater(position)
	local best, bestDistance = nil, math.huge
	for _, cone in CONES do
		local crater = Vector3.new(cone[1], CRATER, cone[2])
		local distance = (crater - position).Magnitude
		if distance < bestDistance then
			best, bestDistance = crater, distance
		end
	end
	return best
end

Remotes.Strike.OnClientEvent:Connect(function(kind, position, at)
	local rule = Climate.Strikes[kind]
	-- El círculo se pone a la altura del punto más alto que cubre, para que no lo tape una ladera.
	local top = groundAt(position.X, position.Z)
	for i = 1, 8 do
		local angle = i / 8 * math.pi * 2
		top = math.max(top, groundAt(position.X + math.cos(angle) * rule.Radius, position.Z + math.sin(angle) * rule.Radius))
	end
	position = Vector3.new(position.X, top, position.Z)
	local color = Color3.fromHex(rule.Color or Climate.Kinds[kind].Color)
	-- Círculo de aviso: el borde marca la zona mortal y el centro se llena hasta el impacto.
	local ring = part(Enum.PartType.Cylinder, Vector3.new(0.12, rule.Radius * 2, rule.Radius * 2), color, Enum.Material.Neon, 0.65)
	ring.CFrame = CFrame.new(position + Vector3.new(0, 0.5, 0)) * FLAT
	local fill = part(Enum.PartType.Cylinder, Vector3.new(0.14, 1, 1), Color3.fromRGB(255, 40, 30), Enum.Material.Neon, 0.35)
	fill.CFrame = CFrame.new(position + Vector3.new(0, 0.55, 0)) * FLAT
	local rock, from = nil, nil -- `from`: de dónde sale
	if kind == "Meteoritos" then
		rock = part(Enum.PartType.Ball, Vector3.new(7, 7, 7), Color3.fromRGB(70, 48, 42), Enum.Material.Slate, 0)
		from = position + Vector3.new(60, 170, 40)
		Ui.make("Fire", { Size = 18, Heat = 0, Color = color }, rock)
		Ui.make("PointLight", { Range = 30, Color = color }, rock)
		Sounds.attach("Fall", rock)
	elseif kind == "Volcan" then
		rock = part(Enum.PartType.Ball, Vector3.new(7, 7, 7), Color3.fromRGB(255, 106, 19), Enum.Material.Neon, 0)
		from = nearestCrater(position)
		Sounds.at("Launch", from)
		Ui.make("Fire", { Size = 18, Heat = 0, Color = color }, rock)
	end
	if rock then
		rock.Position = from
	end
	table.insert(falling, { kind = kind, rule = rule, position = position, at = at, ring = ring, fill = fill, rock = rock, from = from })
end)

-- Charco de lava: quema hasta que se apaga.
local pools = {}
local function addPool(position, rule, at)
	local lava = part(Enum.PartType.Cylinder, Vector3.new(0.5, rule.Radius * 2, rule.Radius * 2), Color3.fromRGB(255, 90, 16), Enum.Material.Neon, 0)
	lava.CFrame = CFrame.new(position + Vector3.new(0, 0.35, 0)) * FLAT
	local core = part(Enum.PartType.Cylinder, Vector3.new(0.54, rule.Radius, rule.Radius), Color3.fromRGB(255, 200, 70), Enum.Material.Neon, 0)
	core.CFrame = CFrame.new(position + Vector3.new(0.8, 0.36, 0.5)) * FLAT
	table.insert(pools, { parts = { lava, core }, untilAt = at + rule.Linger })
end

local function stepPools(now)
	for i = #pools, 1, -1 do
		local pool = pools[i]
		local left = pool.untilAt - now
		for _, object in pool.parts do
			if left <= 0 then
				object:Destroy()
			else
				object.Transparency = 1 - math.clamp(left / 0.6, 0, 1) -- se borra justo al dejar de quemar
			end
		end
		if left <= 0 then
			table.remove(pools, i)
		end
	end
end

local function stepStrikes(now)
	for i = #falling, 1, -1 do
		local strike = falling[i]
		local left = strike.at - now
		local done = math.clamp(1 - left / strike.rule.Warn, 0, 1)
		local width = math.max(strike.rule.Radius * 2 * done, 0.5)
		strike.fill.Size = Vector3.new(0.14, width, width)
		if strike.rock then
			-- El meteorito cae recto; la lava sube y baja en arco.
			-- Cuanto más lejos cae, más alto pasa.
			local arc = if strike.kind == "Volcan" then math.sin(done * math.pi) * (45 + (strike.position - strike.from).Magnitude * 0.25) else 0
			strike.rock.Position = strike.from:Lerp(strike.position, done) + Vector3.new(0, arc, 0)
		end
		if left <= 0 then
			table.remove(falling, i)
			for _, object in { strike.ring, strike.fill, strike.rock } do
				object:Destroy()
			end
			if strike.kind == "Tormenta" or strike.kind == "Huracan" then
				lightning(strike.position)
			else
				Weather.boom(strike.position + Vector3.new(0, 2, 0), strike.rule.Radius)
			end
			if strike.rule.Linger > 0 then
				addPool(strike.position, strike.rule, strike.at)
			end
		end
	end
end

---------------------------------------------------------------- Volcán: fuente de lava y humo en cada cráter

local LUMPS, PUFFS = 16, 7
local eruption = nil

local function stepVolcano(strength, now)
	if strength <= 0 then
		if eruption then
			for _, object in eruption do
				object:Destroy()
			end
			eruption = nil
		end
		return
	end
	if not eruption then
		eruption = {}
		for _ = 1, #CONES do
			for i = 1, LUMPS do
				local color = if i % 3 == 0 then Color3.fromRGB(255, 192, 67) else Color3.fromRGB(255, 106, 19)
				table.insert(eruption, part(Enum.PartType.Block, Vector3.new(2.6, 2.6, 2.6), color, Enum.Material.Neon, 0))
			end
			for _ = 1, PUFFS do
				table.insert(eruption, part(Enum.PartType.Ball, Vector3.new(8, 8, 8), Color3.fromRGB(62, 54, 56), Enum.Material.SmoothPlastic, 0.4))
			end
		end
	end
	local parts, frames = {}, {}
	local n = 0
	for _, cone in CONES do
		local crater = Vector3.new(cone[1], CRATER, cone[2])
		for i = 1, LUMPS do
			n += 1
			local phase = (now / 1.9 + i * 0.37) % 1
			local angle, reach = i * 2.4, (8 + i % 4 * 6) * phase * strength
			local height = (4 * phase * (1 - phase) * (26 + i % 5 * 8) - 14 * phase * phase) * strength
			parts[n] = eruption[n]
			frames[n] = CFrame.new(crater + Vector3.new(math.cos(angle) * reach, height, math.sin(angle) * reach)) * CFrame.Angles(now * 5 + i, i, 0)
		end
		for i = 1, PUFFS do
			n += 1
			local phase = (now / 7 + i / PUFFS) % 1
			local width = (9 + phase * 26) * (0.4 + 0.6 * strength)
			eruption[n].Size = Vector3.new(width, width, width)
			eruption[n].Transparency = 1 - (1 - phase) * 0.7 * strength
			parts[n] = eruption[n]
			frames[n] = CFrame.new(crater + Vector3.new(math.sin(i * 1.9) * 6 + phase * 22, 8 + phase * 85, math.cos(i * 1.9) * 6))
		end
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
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

local shownSky = -1
local shownNight = -1
local warned = nil -- evento del que ya ha sonado el aviso

-- `level` de 0 (despejado) a 1 (todo el evento).
local function setSky(kind, level)
	if level == shownSky and Night.version == shownNight then
		return
	end
	shownNight = Night.version
	local sky = Night.base
	local info = Climate.Kinds[kind]
	shownSky = level
	Weather.dark = if info then info.Dark * level else 0
	if level <= 0 or not info then
		for key, value in sky do
			Lighting[key] = value
		end
		return
	end
	local dark = info.Dark * level
	local tint = if kind == "Meteoritos" or kind == "Volcan" then Color3.fromRGB(150, 80, 60) else Color3.fromRGB(105, 118, 140)
	tint = tint:Lerp(Color3.fromRGB(16, 18, 34), Night.dark * 0.7)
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
	Ui.shrink(banner, 0.8)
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
	else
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
	-- Sonido de fondo de cada evento; el huracán suena más cuanto más cerca está.
	local wind = 0
	local tornado = workspace:FindFirstChild("Huracan")
	if tornado then
		local gap = (workspace.CurrentCamera.CFrame.Position - tornado.Position).Magnitude
		wind = strength * (0.35 + 0.65 * math.clamp(1 - gap / 250, 0, 1))
	end
	Sounds.loop("Rain", if kind == "Lluvia" then strength elseif kind == "Tormenta" then strength * 0.8 elseif kind == "Huracan" then strength * 0.4 else 0)
	Sounds.loop("Wind", wind)
	Sounds.loop("Rumble", if kind == "Volcan" then strength elseif kind == "Meteoritos" then strength * 0.5 else 0)
	if info and not active and warned ~= workspace:GetAttribute("WeatherStart") then
		warned = workspace:GetAttribute("WeatherStart")
		Sounds.play("Warning")
	end
	stepStrikes(now)
	stepPools(now)
	stepVolcano(if kind == "Volcan" then strength else 0, now)
	stepTornado(workspace:FindFirstChild("Huracan"), strength, now, dt)
end

return Weather
