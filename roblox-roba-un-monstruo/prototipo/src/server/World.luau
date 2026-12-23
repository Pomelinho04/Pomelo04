-- Construye el mapa con piezas simples.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bats = require(ReplicatedStorage.Shared.Bats)
local Config = require(ReplicatedStorage.Shared.Config)
local MapArt = require(ReplicatedStorage.Shared.MapArt)
local Economy = require(ReplicatedStorage.Shared.Economy)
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
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui
	local edge = Instance.new("UIStroke")
	edge.Thickness = 2.5
	edge.Color = Color3.fromRGB(20, 20, 30)
	edge.Parent = label
	return label
end

function World.build()
	local map = Instance.new("Folder")
	map.Name = "Mapa"
	map.Parent = workspace

	local grass = part("Suelo", Vector3.new(1100, 4, 1100), Vector3.new(0, -2, 0), Color3.fromRGB(95, 160, 85), map)
	grass.Material = Enum.Material.Grass

	local scenery = Instance.new("Model")
	scenery.Name = "Paisaje"
	local hills = Instance.new("Folder") -- aparte: el cliente mira su altura
	hills.Name = "Colinas"
	for _, piece in MapArt.build(Config.Map.Bases, Config.Map.Zones, Config.Map.Radius) do
		local object = Shapes.make(piece)
		object.CFrame = Shapes.offset(piece)
		object.Parent = if piece.tag == "Colina" then hills else scenery
	end
	hills.Parent = map
	scenery.Parent = map

	-- Límite invisible en círculo, justo antes de las montañas
	for i = 1, 40 do
		local a, b = (i - 1) / 40 * math.pi * 2, i / 40 * math.pi * 2
		local from = Vector3.new(math.cos(a), 0, math.sin(a)) * Config.Map.Radius
		local to = Vector3.new(math.cos(b), 0, math.sin(b)) * Config.Map.Radius
		local wall = part("Limite", Vector3.new(2, 80, (to - from).Magnitude + 2), (from + to) * 0.5, Color3.new(1, 1, 1), map)
		wall.CFrame = CFrame.new((from + to) * 0.5 + Vector3.new(0, 40, 0))
			* CFrame.Angles(0, math.atan2(to.X - from.X, to.Z - from.Z), 0)
		wall.Transparency = 1
	end

	local layout = { bases = {}, spots = {}, crates = {} }
	local half = Config.Map.BaseHalfSize

	for index, place in Config.Map.Bases do
		local x, z = place[1], place[2]
		local origin = CFrame.new(x, 0, z)
		local color = Color3.fromHex(Config.Map.BaseColors[index])
		local floor = part("Base" .. index, Vector3.new(half * 2, 0.4, half * 2), Vector3.new(x, 0.2, z), color, map)
		floor.Transparency = 1 -- encima va el decorado
		CollectionService:AddTag(floor, "Base")
		local decor = Instance.new("Model")
		decor.Name = "Decorado" .. index
		for _, piece in PropArt.base(Config.Map.BaseColors[index], half) do
			local object = Shapes.make(piece)
			object.CFrame = origin * Shapes.offset(piece)
			object.Parent = decor
		end
		decor.Parent = map
		local label = sign(floor)

		local spawnPad = Instance.new("SpawnLocation")
		spawnPad.Name = "Aparicion" .. index
		spawnPad.Size = Vector3.new(6, 0.4, 6)
		spawnPad.Position = Vector3.new(x, 0.3, z + half + 5.5)
		spawnPad.Anchored = true
		spawnPad.Neutral = true
		spawnPad.Duration = 0
		spawnPad.Transparency = 1
		spawnPad.Parent = map

		local walls = {}
		-- El cliente los muestra y los hace sólidos mientras el cerrojo está echado.
		for _, side in { { 0, half, half * 2, 1 }, { 0, -half, half * 2, 1 }, { half, 0, 1, half * 2 }, { -half, 0, 1, half * 2 } } do
			local wall = part("Muro", Vector3.new(side[3], 14, side[4]), Vector3.new(x + side[1], 7, z + side[2]), color, floor)
			wall.Transparency = 1
			wall.CanCollide = false
			wall.CanQuery = false
			wall.Material = Enum.Material.Neon
			table.insert(walls, wall)
		end

		-- Placas que se pisan. El texto lo pone el cliente del dueño.
		local plates = {}
		for i, info in Config.Map.Plates do
			local size = Config.Map.PlateSize
			local position = Vector3.new(x - 11.2 + (i - 1) * 5.6, 0.6, z + half - 4)
			local plate = part("Placa", Vector3.new(size, 0.36, size), position, Color3.fromHex(info[2]), floor)
			plate:SetAttribute("Kind", info[1])
			local text = sign(plate)
			text.Parent.Size = UDim2.fromScale(4.7, 2.6)
			text.Parent.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
			text.Parent.AlwaysOnTop = false
			text.Parent.MaxDistance = 70
			plates[info[1]] = plate
		end

		-- Los huecos de los pisos existen desde el principio, pero fuera del mapa hasta comprarlos.
		local slots, pads, extras = {}, {}, {}
		for number, info in PropArt.slots(half) do
			local piece = { k = "cyl", s = { 4.8, 0.5, 4.8 }, p = { info.x, info.y + 0.25, info.z }, c = "#FFFFFF", solid = true }
			local pad = Shapes.make(piece)
			pad.Name = "Hueco"
			pad.CFrame = origin * Shapes.offset(piece)
			table.insert(pads, pad)
			table.insert(slots, Vector3.new(x + info.x, info.y + 0.5 + Config.Map.MonsterSize / 2, z + info.z))
			if info.tile then
				local tile = Shapes.make(info.tile)
				tile.Name = "Piso"
				tile.CFrame = origin * Shapes.offset(info.tile)
				extras[number] = { pad, tile }
			else
				pad.Parent = map
			end
		end
		local ramps = {}
		for floorNumber, pieces in PropArt.ramps(Config.Map.BaseColors[index], half) do
			local ramp = Instance.new("Model")
			ramp.Name = "Rampa" .. floorNumber
			for _, piece in pieces do
				local object = Shapes.make(piece)
				object.CFrame = origin * Shapes.offset(piece)
				object.Parent = ramp
			end
			ramps[floorNumber] = ramp
		end

		-- Clasificaciones, una a cada lado de la entrada y giradas hacia donde se aparece. No chocan.
		for side, kind in { [-1] = "Rebirths", [1] = "Played" } do
			local center = Vector3.new(x + side * (half + 8), 10.5, z + half + 1)
			local face = CFrame.lookAt(center, Vector3.new(x, center.Y, z + half + 16))
			for _, info in { { "Marco", 13.6, 12.8, 0.6, 0, 0.35, color }, { "Poste", 0.8, 5, 0.8, -8, 0.4, color } } do
				local frame = part(info[1], Vector3.new(info[2], info[3], info[4]), center, info[7], decor)
				frame.CFrame = face * CFrame.new(0, info[5], info[6])
				frame.CanCollide = false
			end
			local board = part("Clasificacion", Vector3.new(12.8, 12, 0.6), center, Color3.fromRGB(28, 30, 44), decor)
			board.CFrame = face
			board.CanCollide = false
			board:SetAttribute("Kind", kind)
			CollectionService:AddTag(board, "Ranking")
		end

		for number, crate in Bats.Crates do
			local spot = origin * CFrame.new((number - 2) * 7, 0, half + 15)
			local model = Instance.new("Model")
			model.Name = crate.Name
			for _, piece in PropArt.crate(crate.Color, crate.Trim) do
				local object = Shapes.make(piece)
				object.CFrame = spot * Shapes.offset(piece)
				object.Parent = model
			end
			local anchor = part("Caja", Vector3.new(1, 1, 1), spot.Position + Vector3.new(0, 2, 0), color, model)
			anchor.Transparency = 1
			anchor.CanCollide = false
			local text = sign(anchor)
			text.Text = crate.Name .. "\n💰 " .. Economy.format(crate.Cost) .. "\n" .. Bats.odds(crate)
			text.Parent.Size = UDim2.fromScale(6.8, 4)
			text.Parent.StudsOffsetWorldSpace = Vector3.new(0, 3.9, 0)
			text.Parent.AlwaysOnTop = false
			text.Parent.MaxDistance = 60
			local prompt = Instance.new("ProximityPrompt")
			prompt.ObjectText = crate.Name
			prompt.ActionText = "Abrir por " .. Economy.format(crate.Cost)
			prompt.HoldDuration = 0.5
			prompt.MaxActivationDistance = 8
			prompt.RequiresLineOfSight = false
			prompt.Parent = anchor
			model.Parent = map
			table.insert(layout.crates, { prompt = prompt, index = number })
		end

		table.insert(layout.bases, {
			index = index,
			center = Vector3.new(x, 0, z),
			label = label,
			floor = floor,
			pads = pads,
			extras = extras,
			ramps = ramps,
			walls = walls,
			folder = map,
			plates = plates,
			lockedUntil = 0,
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
			label.TextColor3 = Color3.fromHex(net.Text)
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
