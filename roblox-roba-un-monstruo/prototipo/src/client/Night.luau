-- Hora del día, luna roja y su cartel. Weather mezcla `Night.base` con la luz de los eventos.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Climate = require(Shared:WaitForChild("Climate"))
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Shapes = require(Shared:WaitForChild("Shapes"))
local Ui = require(script.Parent:WaitForChild("Ui"))

-- dark: de 0 (día) a 1 (noche cerrada). version: cambia cuando cambia `base`.
local Night = { dark = 0, version = 0, base = {} }

local EVERY = 0.2 -- segundos entre cambios de luz: moverla en cada fotograma rehace todas las sombras
local FAR = 600 -- distancia de la luna roja a la cámara
-- Bola y cráteres: { x, y, z, tamaño, color }, con la z hacia la cámara
local MOON = { { 0, 0, 0, 90, "#FF3B2E" }, { -16, 14, 32, 26, "#D9261C" }, { 18, -4, 33, 20, "#D9261C" }, { -6, -20, 34, 16, "#D9261C" }, { 10, 22, 32, 13, "#D9261C" } }

local day = nil -- luz de mediodía, la que trae el lugar
local sky = nil
local moon = nil
local pill, pillText = nil, nil
local lastAt = 0

-- `beside`: botón debajo del que sale el cartel.
function Night.start(beside)
	day = {
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		FogColor = Lighting.FogColor,
		FogEnd = Lighting.FogEnd,
	}
	sky = Lighting:FindFirstChildOfClass("Sky") or Ui.make("Sky", {}, Lighting)
	pill = Ui.frame({ Position = UDim2.new(0, 0, 1, 8), Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(110, 16, 22), BackgroundTransparency = 0.1, Visible = false }, 10, beside)
	Ui.stroke(pill, Color3.fromRGB(255, 80, 66), 2)
	pillText = Ui.text({ Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 1, -8) }, 15, pill)
end

local function light(hour, red)
	local dark = Climate.darkness(hour)
	Night.dark = dark
	Lighting.ClockTime = hour
	local night = if red then Color3.fromRGB(150, 74, 84) else Color3.fromRGB(84, 96, 140)
	Lighting.Ambient = day.Ambient:Lerp(night, dark * 0.75)
	Night.base = {
		Brightness = day.Brightness * (1 - dark * 0.45),
		OutdoorAmbient = day.OutdoorAmbient:Lerp(night, dark * 0.8),
		FogColor = day.FogColor,
		FogEnd = day.FogEnd,
	}
	Night.version += 1
	sky.MoonAngularSize = if red then 0 else 11
end

local function drawMoon(red, progress)
	if not red then
		if moon then
			for _, part in moon do
				part:Destroy()
			end
			moon = nil
		end
		return
	end
	if not moon then
		moon = {}
		for i, info in MOON do
			moon[i] = Shapes.make({ k = "ball", s = { info[4], info[4], info[4] }, p = { 0, 0, 0 }, c = info[5], m = "Neon", shadow = false })
			moon[i].Name = "LunaRoja"
			moon[i].Parent = workspace
		end
	end
	-- Sale por detrás de las montañas, sube y se vuelve a poner.
	local up = math.rad(8 + 26 * math.sin(math.clamp(progress, 0, 1) * math.pi))
	local eye = workspace.CurrentCamera.CFrame.Position
	local center = CFrame.lookAt(eye + Vector3.new(math.cos(up) * 0.35, math.sin(up), -math.cos(up) * 0.94).Unit * FAR, eye)
	for i, info in MOON do
		moon[i].CFrame = center * CFrame.new(info[1], info[2], -info[3])
	end
end

function Night.step()
	local startAt = workspace:GetAttribute("DayStart")
	if not startAt then
		return
	end
	local rule = Config.Day
	local now = workspace:GetServerTimeNow()
	local elapsed = (now - startAt) % (rule.Day + rule.Night)
	local red = workspace:GetAttribute("RedMoon") == true and elapsed >= rule.Day
	if math.abs(now - lastAt) >= EVERY then
		lastAt = now
		light(Climate.hour(elapsed, rule.Day, rule.Night), red)
	end
	drawMoon(red, (elapsed - rule.Day) / rule.Night)
	pill.Visible = red
	if red then
		local left = math.ceil(rule.Day + rule.Night - elapsed)
		pillText.Text = "🔴 " .. Economy.factor(rule.RedBonus) .. " monedas · " .. string.format("%d:%02d", left // 60, left % 60)
	end
end

return Night
