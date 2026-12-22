-- Construye el mapa del prototipo con piezas simples.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local MapArt = require(ReplicatedStorage.Shared.MapArt)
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

	local grass = part("Suelo", Vector3.new(560, 4, 800), Vector3.new(0, -2, -10), Color3.fromRGB(95, 160, 85), map)
	grass.Material = Enum.Material.Grass

	local scenery = Instance.new("Model")
	scenery.Name = "Paisaje"
	for _, piece in MapArt.build(Config.Map.BaseX, Config.Map.Zones) do
		local object = Shapes.make(piece)
		object.CFrame = Shapes.offset(piece)
		object.Parent = scenery
	end
	scenery.Parent = map

	-- Límite invisible con forma de óvalo, justo antes de las montañas
	for i = 1, 32 do
		local a, b = (i - 1) / 32 * math.pi * 2, i / 32 * math.pi * 2
		local from = Vector3.new(math.cos(a) * 225, 0, math.sin(a) * 345 - 10)
		local to = Vector3.new(math.cos(b) * 225, 0, math.sin(b) * 345 - 10)
		local wall = part("Limite", Vector3.new(2, 80, (to - from).Magnitude + 2), (from + to) * 0.5, Color3.new(1, 1, 1), map)
		wall.CFrame = CFrame.new((from + to) * 0.5 + Vector3.new(0, 40, 0))
			* CFrame.Angles(0, math.atan2(to.X - from.X, to.Z - from.Z), 0)
		wall.Transparency = 1
	end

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
		spawnPad.Position = Vector3.new(x, 0.3, half + 5.5)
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

		-- Placas que se pisan. El texto lo pone el cliente del dueño.
		local plates = {}
		for i, info in { { "Red", "#4FA8FF" }, { "Hueco", "#5BD66B" }, { "Cerrojo", "#FFB52E" }, { "Renacer", "#C77DFF" } } do
			local size = Config.Map.PlateSize
			local position = Vector3.new(x - 11.25 + (i - 1) * 7.5, 0.6, half - 4)
			local plate = part("Placa", Vector3.new(size, 0.36, size), position, Color3.fromHex(info[2]), floor)
			plate:SetAttribute("Kind", info[1])
			local text = sign(plate)
			text.Parent.Size = UDim2.fromScale(6, 2.6)
			text.Parent.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
			text.Parent.AlwaysOnTop = false
			text.Parent.MaxDistance = 70
			plates[info[1]] = plate
		end

		local slots, pads = {}, {}
		for row = 0, 2 do
			for column = 0, 3 do
				local slot = Vector3.new(x - 10.5 + column * 7, 0.8, -11 + row * 6.4)
				local pad = Shapes.make({ k = "cyl", s = { 4.8, 0.5, 4.8 }, p = { slot.X, 0.65, slot.Z }, c = "#EBEBEB", solid = true })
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
			plates = plates,
			lockedUntil = 0,
			favoriteReadyAt = 0,
			spawnPad = spawnPad,
			slots = slots,
			monsters = {},
			owner = nil,
		})
	end

	for zone, net in Config.Nets do
		for _, center in Config.Map.Zones[zone].Centers do
			local post = part("Zona" .. zone, Vector3.new(1, 1, 1), Vector3.new(center[1], 2, center[2]), Color3.fromHex(net.Color), map)
			post.Transparency = 1
			post.CanCollide = false
			local label = sign(post)
			label.Text = net.Zone .. " · Red " .. zone
			label.Parent.StudsOffsetWorldSpace = Vector3.new(0, 20, 0)
		end
	end
	for _, nest in MapArt.nests(Config.Map.Zones) do
		local piece = { k = "cyl", s = { 6, 0.3, 6 }, p = { nest.x, 0.25, nest.z }, c = "#8A6A48", m = "Ground", solid = true }
		local bed = Shapes.make(piece)
		bed.Name = "Nido"
		bed.CFrame = Shapes.offset(piece)
		bed.Parent = map
		table.insert(layout.spots, {
			zone = nest.zone,
			position = Vector3.new(nest.x, 0.4 + Config.Map.MonsterSize / 2, nest.z),
		})
	end

	return layout
end

return World
