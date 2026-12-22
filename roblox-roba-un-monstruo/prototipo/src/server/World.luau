-- Construye el mapa del prototipo con piezas simples.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PropArt = require(ReplicatedStorage.Shared.PropArt)
local Shapes = require(ReplicatedStorage.Shared.Shapes)

local World = {}

local function part(name, size, position, color, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Color = color
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function sign(floor)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Cartel"
	gui.Size = UDim2.fromOffset(240, 50)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 16, 0)
	gui.AlwaysOnTop = true
	gui.Parent = floor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = gui
	return label
end

function World.build()
	local map = Instance.new("Folder")
	map.Name = "Mapa"
	map.Parent = workspace

	local grass = part("Suelo", Vector3.new(400, 4, 540), Vector3.new(0, -2, -130), Color3.fromRGB(95, 160, 85), map)
	grass.Material = Enum.Material.Grass

	local layout = { bases = {}, spots = {} }
	local half = Config.Map.BaseHalfSize

	for index, x in Config.Map.BaseX do
		local color = Color3.fromHex(Config.Map.BaseColors[index])
		local floor = part("Base" .. index, Vector3.new(half * 2, 0.4, half * 2), Vector3.new(x, 0.2, 0), color, map)

		floor.Transparency = 1 -- encima van los tablones del decorado
		CollectionService:AddTag(floor, "Base")
		local decor = Instance.new("Model")
		decor.Name = "Decorado" .. index
		for _, piece in PropArt.base(Config.Map.BaseColors[index], half) do
			local object = Shapes.make(piece)
			object.CFrame = CFrame.new(x, 0, 0) * Shapes.offset(piece)
			object.Parent = decor
		end
		decor.Parent = map
		local label = sign(floor)

		local spawnPad = Instance.new("SpawnLocation")
		spawnPad.Name = "Aparicion" .. index
		spawnPad.Size = Vector3.new(6, 0.4, 6)
		spawnPad.Position = Vector3.new(x, 0.5, 10)
		spawnPad.Anchored = true
		spawnPad.Neutral = true
		spawnPad.Duration = 0
		spawnPad.Transparency = 1
		spawnPad.Parent = map

		-- El cliente los muestra y los hace sólidos mientras el cerrojo está echado.
		for _, side in { { 0, half, half * 2, 1 }, { 0, -half, half * 2, 1 }, { half, 0, 1, half * 2 }, { -half, 0, 1, half * 2 } } do
			local wall = part("Muro", Vector3.new(side[3], 14, side[4]), Vector3.new(x + side[1], 7, side[2]), color, floor)
			wall.Transparency = 1
			wall.CanCollide = false
			wall.CanQuery = false
			wall.Material = Enum.Material.Neon
		end

		local slots, pads = {}, {}
		for row = 0, 2 do
			for column = 0, 3 do
				local slot = Vector3.new(x - 10.5 + column * 7, 0.8, -11 + row * 7)
				local pad = Shapes.make({ k = "cyl", s = { 5, 0.5, 5 }, p = { slot.X, 0.65, slot.Z }, c = "#EBEBEB", m = "Marble", solid = true })
				pad.Name = "Hueco"
				pad.CFrame = Shapes.offset({ k = "cyl", p = { slot.X, 0.65, slot.Z } })
				pad.Parent = map
				table.insert(pads, pad)
				table.insert(slots, slot + Vector3.new(0, Config.Map.MonsterSize / 2 + 0.1, 0))
			end
		end

		table.insert(layout.bases, {
			index = index,
			center = Vector3.new(x, 0, 0),
			label = label,
			floor = floor,
			pads = pads,
			lockedUntil = 0,
			favoriteReadyAt = 0,
			spawnPad = spawnPad,
			slots = slots,
			monsters = {},
			owner = nil,
		})
	end

	local count = Config.Map.NestsPerZone
	for zone, net in Config.Nets do
		local z = Config.Map.ZoneZ[zone]
		local floor = part("Zona" .. zone, Vector3.new(130, 0.2, 40), Vector3.new(0, 0.1, z), Color3.fromHex(net.Color), map)
		sign(floor).Text = net.Zone .. " · Red " .. zone
		for i = 1, count do
			local ground = Vector3.new((i - (count + 1) / 2) * Config.Map.NestSpacing, 0.3, z)
			part("Nido", Vector3.new(6, 0.2, 6), ground, Color3.fromRGB(90, 70, 50), map)
			table.insert(layout.spots, {
				zone = zone,
				position = ground + Vector3.new(0, Config.Map.MonsterSize / 2 + 0.1, 0),
			})
		end
	end

	return layout
end

return World
