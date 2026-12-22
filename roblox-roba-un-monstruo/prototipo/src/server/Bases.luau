-- Bases, huecos y dueños. Una base sin jugador se llena de monstruos de práctica.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Data = require(script.Parent.Data)
local Monsters = require(script.Parent.Monsters)

local Remotes = ReplicatedStorage.Remotes

local Bases = {}
Bases.list = {}
Bases.beforeClear = nil -- lo asigna Main: function(monster), corta un robo en curso

local function ownerId(base)
	return if base.owner then base.owner.UserId else -1
end

-- Copia los monstruos de la base a la partida guardada de su dueño.
function Bases.sync(base)
	local data = base.owner and Data.get(base.owner)
	if data then
		local list = {}
		for slot in base.slots do
			local monster = base.monsters[slot]
			list[slot] = if monster then Economy.entry(Config, monster.species, monster.variant, monster.level) else ""
		end
		data.Monsters = list
		base.owner:SetAttribute("HasMonsters", next(base.monsters) ~= nil)
	end
end

function Bases.put(base, slot, monster)
	base.monsters[slot] = monster
	monster.base = base
	monster.slot = slot
	monster.spot = nil
	monster.home = base.slots[slot]
	monster.part:SetAttribute("Slot", slot)
	monster.part:SetAttribute("OwnerId", ownerId(base))
	Bases.sync(base)
end

local function addPracticeMonster(base, slot)
	if base.owner == nil and base.monsters[slot] == nil then
		local monster = Monsters.create(Config.BotRarities[slot], base.slots[slot])
		Bases.put(base, slot, monster)
	end
end

local function fillWithPractice(base)
	base.label.Text = "Base de práctica (¡róbala!)"
	for slot in Config.BotRarities do
		addPracticeMonster(base, slot)
	end
end

function Bases.clear(base)
	for slot, monster in table.clone(base.monsters) do
		Bases.beforeClear(monster)
		base.monsters[slot] = nil
		Monsters.destroy(monster)
	end
	if base.owner then
		base.owner:SetAttribute("HasMonsters", false)
	end
end

function Bases.slotCount(base)
	local data = base.owner and Data.get(base.owner)
	return if data then data.Slots else Config.StartSlots
end

-- Pone al día lo que se ve de la base: huecos, dueño y cerrojo.
function Bases.refresh(base)
	local count = Bases.slotCount(base)
	for slot, pad in base.pads do
		pad.Color = if slot <= count then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(175, 180, 190)
	end
	for slot, parts in base.extras do
		for _, part in parts do
			part.Parent = if slot <= count then base.folder else nil
		end
	end
	local perFloor = (#base.pads - Config.GroundSlots) / 2
	for floor, ramp in base.ramps do
		ramp.Parent = if count > Config.GroundSlots + (floor - 2) * perFloor then base.folder else nil
	end
	-- Con pisos, los muros del cerrojo tienen que ser más altos.
	local height = if count > Config.GroundSlots then 36 else 14
	for _, wall in base.walls do
		wall.Size = Vector3.new(wall.Size.X, height, wall.Size.Z)
		wall.Position = Vector3.new(wall.Position.X, height / 2, wall.Position.Z)
	end
	base.floor:SetAttribute("OwnerId", ownerId(base))
	base.floor:SetAttribute("LockedUntil", base.lockedUntil)
end

function Bases.isLocked(base)
	return workspace:GetServerTimeNow() < base.lockedUntil
end

function Bases.lock(player)
	local base = Bases.of(player)
	if not base or not Data.get(player) then
		return
	end
	local now = workspace:GetServerTimeNow()
	if base.lockedUntil > 0 and now < base.lockedUntil + Config.Lock.Cooldown then
		if now >= base.lockedUntil then
			local left = math.ceil(base.lockedUntil + Config.Lock.Cooldown - now)
			Remotes.Notice:FireClient(player, "El cerrojo se recarga en " .. left .. " s", "bad")
		end
		return
	end
	base.lockedUntil = now + Config.Lock.Duration
	Remotes.Notice:FireClient(player, "🔒 Base cerrada " .. Config.Lock.Duration .. " s", "good")
	Bases.refresh(base)
end

local function resetTimers(base)
	base.lockedUntil = 0
end

function Bases.init(list)
	Bases.list = list
	for _, base in list do
		fillWithPractice(base)
		Bases.refresh(base)
	end
end

function Bases.of(player)
	for _, base in Bases.list do
		if base.owner == player then
			return base
		end
	end
	return nil
end

function Bases.claim(player)
	for _, base in Bases.list do
		if base.owner == nil then
			Bases.clear(base)
			base.owner = player
			resetTimers(base)
			Bases.refresh(base)
			base.label.Text = "Base de " .. player.DisplayName
			return base
		end
	end
	return nil
end

-- Coloca en la base los monstruos guardados.
function Bases.restore(base, entries)
	for slot, entry in table.clone(entries) do
		if entry ~= "" then
			local species, variant, level = Economy.parse(Config, entry)
			Bases.put(base, slot, Monsters.create(species, base.slots[slot], variant, level))
		end
	end
	Bases.refresh(base)
end

function Bases.release(player)
	local base = Bases.of(player)
	if base then
		Bases.clear(base)
		base.owner = nil
		resetTimers(base)
		fillWithPractice(base)
		Bases.refresh(base)
	end
end

function Bases.freeSlot(base)
	for slot = 1, Bases.slotCount(base) do
		if base.monsters[slot] == nil then
			return slot
		end
	end
	return nil
end

function Bases.contains(base, position)
	local half = Config.Map.BaseHalfSize
	return math.abs(position.X - base.center.X) <= half and math.abs(position.Z - base.center.Z) <= half
end

-- Con la base cerrada, cualquiera que no sea el dueño muere si está dentro. Llamar a menudo.
function Bases.trap()
	for _, base in Bases.list do
		if base.owner and Bases.isLocked(base) then
			for _, player in Players:GetPlayers() do
				local character = player ~= base.owner and player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if root and humanoid and humanoid.Health > 0 and Bases.contains(base, root.Position) then
					humanoid.Health = 0
					Remotes.Notice:FireClient(player, "🔒 La base se cerró contigo dentro", "bad")
					Remotes.Notice:FireClient(base.owner, "🔒 ¡" .. player.DisplayName .. " ha quedado atrapado!", "good")
				end
			end
		end
	end
end

-- Saca al monstruo de su hogar actual y programa el sustituto si hace falta.
function Bases.detach(monster)
	local base, slot, spot = monster.base, monster.slot, monster.spot
	if base then
		base.monsters[slot] = nil
		monster.base, monster.slot = nil, nil
		Bases.sync(base)
		if base.owner == nil then
			task.delay(Config.BotRefill, addPracticeMonster, base, slot)
		end
	elseif spot then
		monster.spot = nil
		task.delay(Config.WildRespawn, Monsters.spawnWild, spot)
	end
end

return Bases
