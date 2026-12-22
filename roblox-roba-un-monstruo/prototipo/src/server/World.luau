-- Construye el mapa del prototipo con piezas simples.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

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

function World.build()
	local map = Instance.new("Folder")
	map.Name = "Mapa"
	map.Parent = workspace

	part("Suelo", Vector3.new(400, 4, 400), Vector3.new(0, -2, 0), Color3.fromRGB(95, 160, 85), map)
	part("Bosque", Vector3.new(150, 0.2, 40), Vector3.new(0, 0.1, Config.Map.WildZ), Color3.fromRGB(50, 105, 55), map)

	local layout = { bases = {}, spots = {} }
	local half = Config.Map.BaseHalfSize

	for index, x in Config.Map.BaseX do
		local color = Color3.fromHex(Config.Map.BaseColors[index])
		local floor = part("Base" .. index, Vector3.new(half * 2, 0.4, half * 2), Vector3.new(x, 0.2, 0), color, map)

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

		local spawnPad = Instance.new("SpawnLocation")
		spawnPad.Name = "Aparicion" .. index
		spawnPad.Size = Vector3.new(6, 0.4, 6)
		spawnPad.Position = Vector3.new(x, 0.5, 10)
		spawnPad.Anchored = true
		spawnPad.Neutral = true
		spawnPad.Duration = 0
		spawnPad.Color = color
		spawnPad.Parent = map

		local slots = {}
		for row = 0, 1 do
			for column = -1, 1 do
				local slot = Vector3.new(x + column * 9, 0.5, -10 + row * 10)
				part("Hueco", Vector3.new(5, 0.2, 5), slot, Color3.fromRGB(235, 235, 235), map)
				table.insert(slots, slot + Vector3.new(0, Config.Map.MonsterSize / 2 + 0.1, 0))
			end
		end

		table.insert(layout.bases, {
			index = index,
			center = Vector3.new(x, 0, 0),
			label = label,
			spawnPad = spawnPad,
			slots = slots,
			monsters = {},
			owner = nil,
		})
	end

	local count = #Config.RarityOrder
	for i, rarity in Config.RarityOrder do
		local x = (i - (count + 1) / 2) * Config.Map.WildSpacing
		local ground = Vector3.new(x, 0.3, Config.Map.WildZ)
		part("Nido", Vector3.new(6, 0.2, 6), ground, Color3.fromRGB(90, 70, 50), map)
		table.insert(layout.spots, {
			rarity = rarity,
			position = ground + Vector3.new(0, Config.Map.MonsterSize / 2 + 0.1, 0),
		})
	end

	return layout
end

return World
