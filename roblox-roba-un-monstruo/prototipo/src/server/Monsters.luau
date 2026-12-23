-- Crea monstruos y los mueve. Cada monstruo es una tabla única con un solo hogar:
--   base + slot  -> guardado en una base
--   spot         -> salvaje
-- state: "Home" (en su sitio), "Carried" (lo llevan), "Fleeing" (vuelve corriendo)
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Remotes = ReplicatedStorage.Remotes

local Monsters = {}
Monsters.onTriggered = nil -- lo asigna Main: function(player, monster)

local folder = Instance.new("Folder")
folder.Name = "Monstruos"
folder.Parent = workspace

local nextId = 0
local random = Random.new()

function Monsters.setState(monster, state)
	monster.state = state
	monster.part:SetAttribute("State", state)
end

-- `variant` y `level` se pueden dejar vacíos: normal y sin mejorar.
function Monsters.create(species, position, variant, level)
	nextId += 1
	variant, level = variant or "", level or 0
	local rarity = Config.Species[species].Rarity
	local info = Config.Rarities[rarity]
	local name = Economy.monsterName(Config, species, variant)
	local size = Config.Map.MonsterSize

	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.new(size, size, size)
	part.Position = position
	part.Color = Color3.fromHex(info.Color)
	part.Transparency = 1 -- el aspecto lo dibuja cada cliente (Looks)
	part.CastShadow = false
	part.Anchored = true
	part.CanCollide = false
	part.Massless = true
	part:SetAttribute("Species", species)
	part:SetAttribute("Rarity", rarity)
	part:SetAttribute("Variant", variant)
	part:SetAttribute("Level", level)
	part:SetAttribute("Fury", 0)
	part:SetAttribute("OwnerId", 0) -- 0 = salvaje, -1 = base de práctica
	part:SetAttribute("CarrierId", 0)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Accion"
	prompt.ObjectText = name
	prompt.ActionText = "Capturar"
	prompt.HoldDuration = 0.2 -- el tiempo de verdad lo pone cada cliente según sus mejoras
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Parent = part

	local monster = {
		id = nextId,
		species = species,
		rarity = rarity,
		variant = variant,
		level = level,
		part = part,
		home = position,
		base = nil,
		slot = nil,
		spot = nil,
		state = "Home",
		revengeFor = nil, -- UserId de quien puede recuperarlo con ventaja
		revengeUntil = 0,
		destroyed = false,
	}
	Monsters.setState(monster, "Home")
	prompt.Triggered:Connect(function(player)
		if Monsters.onTriggered then
			Monsters.onTriggered(player, monster)
		end
	end)

	part.Parent = folder
	CollectionService:AddTag(part, "Monstruo")
	return monster
end

function Monsters.setLevel(monster, level)
	monster.level = level
	monster.part:SetAttribute("Level", level)
end

function Monsters.destroy(monster)
	if monster.destroyed then
		return
	end
	monster.destroyed = true
	monster.part:Destroy()
end

function Monsters.spawnWild(spot)
	local net = Config.Nets[spot.zone]
	local variant = ""
	for _, id in Config.VariantOrder do
		if random:NextInteger(1, Config.Variants[id].Odds) == 1 then
			variant = id -- si salen los dos, gana el último, que es el más raro
		end
	end
	local species
	if variant ~= "" then
		species = Economy.pickSpecial(Config, net.Weights, random:NextNumber())
	else
		local rarity = Economy.pickRarity(Config.RarityOrder, net.Weights, random:NextNumber())
		species = Economy.pickSpecies(Config, rarity, random:NextNumber())
	end
	local monster = Monsters.create(species, spot.position, variant)
	if variant ~= "" then
		local info = Config.Variants[variant]
		local where = if info.Zone then "Zona: " .. net.Zone else "Está en algún lugar del mapa..."
		Remotes.Notice:FireAllClients(info.Icon .. " ¡Ha aparecido un " .. monster.part.Name .. "! " .. where, "good")
	end
	monster.part:SetAttribute("Zone", spot.zone)
	monster.spot = spot
	spot.monster = monster
	return monster
end

local function playerNear(position, range)
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - position).Magnitude < range then
			return true
		end
	end
	return false
end

-- Cambia los salvajes que están en su sitio por otros nuevos, poco a poco para no dar tirones.
-- No toca los que alguien lleva o vuelven corriendo.
function Monsters.refreshWild(spots)
	for _, spot in spots do
		local monster = spot.monster
		if monster and not monster.destroyed and monster.spot == spot and monster.state == "Home" then
			if monster.variant == "" or not playerNear(monster.home, Config.WildRefresh.Near) then
				Monsters.destroy(monster)
				Monsters.spawnWild(spot)
				task.wait(0.05)
			end
		end
	end
end

function Monsters.placeHome(monster)
	monster.part.Anchored = true
	monster.part.CFrame = CFrame.new(monster.home)
	Monsters.setState(monster, "Home")
end

function Monsters.flee(monster)
	local part = monster.part
	part.Anchored = true
	Monsters.setState(monster, "Fleeing")
	local start = Vector3.new(part.Position.X, monster.home.Y, part.Position.Z)
	part.CFrame = CFrame.new(start)
	local duration = math.max((monster.home - start).Magnitude / Config.FleeSpeed, 0.1)
	local tween = TweenService:Create(
		part,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ CFrame = CFrame.new(monster.home) }
	)
	tween.Completed:Once(function()
		if not monster.destroyed and monster.state == "Fleeing" then
			Monsters.placeHome(monster)
		end
	end)
	tween:Play()
end

return Monsters
