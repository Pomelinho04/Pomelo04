-- Bases, huecos y dueños. Una base sin jugador se llena de monstruos de práctica.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Monsters = require(script.Parent.Monsters)

local Bases = {}
Bases.list = {}
Bases.beforeClear = nil -- lo asigna Main: function(monster), corta un robo en curso

local function ownerId(base)
	return if base.owner then base.owner.UserId else -1
end

-- Copia los monstruos de la base a la partida guardada de su dueño.
local function sync(base)
	local data = base.owner and Data.get(base.owner)
	if data then
		local list = {}
		for slot in base.slots do
			local monster = base.monsters[slot]
			list[slot] = if monster then monster.rarity else ""
		end
		data.Monsters = list
	end
end

function Bases.put(base, slot, monster)
	base.monsters[slot] = monster
	monster.base = base
	monster.slot = slot
	monster.spot = nil
	monster.home = base.slots[slot]
	monster.part:SetAttribute("OwnerId", ownerId(base))
	sync(base)
end

local function addPracticeMonster(base, slot)
	if base.owner == nil and base.monsters[slot] == nil then
		local monster = Monsters.create(Config.BotRarities[slot], base.slots[slot])
		Bases.put(base, slot, monster)
	end
end

local function fillWithPractice(base)
	base.label.Text = "Base de práctica (¡róbala!)"
	for slot in base.slots do
		addPracticeMonster(base, slot)
	end
end

local function clear(base)
	for slot, monster in table.clone(base.monsters) do
		Bases.beforeClear(monster)
		base.monsters[slot] = nil
		Monsters.destroy(monster)
	end
end

function Bases.init(list)
	Bases.list = list
	for _, base in list do
		fillWithPractice(base)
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
			clear(base)
			base.owner = player
			base.label.Text = "Base de " .. player.DisplayName
			return base
		end
	end
	return nil
end

-- Coloca en la base los monstruos guardados.
function Bases.restore(base, rarities)
	for slot, rarity in table.clone(rarities) do
		if rarity ~= "" then
			Bases.put(base, slot, Monsters.create(rarity, base.slots[slot]))
		end
	end
end

function Bases.release(player)
	local base = Bases.of(player)
	if base then
		clear(base)
		base.owner = nil
		fillWithPractice(base)
	end
end

function Bases.freeSlot(base)
	for slot in base.slots do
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

-- Saca al monstruo de su hogar actual y programa el sustituto si hace falta.
function Bases.detach(monster)
	local base, slot, spot = monster.base, monster.slot, monster.spot
	if base then
		base.monsters[slot] = nil
		monster.base, monster.slot = nil, nil
		sync(base)
		if base.owner == nil then
			task.delay(Config.BotRefill, addPracticeMonster, base, slot)
		end
	elseif spot then
		monster.spot = nil
		task.delay(Config.WildRespawn, Monsters.spawnWild, spot)
	end
end

return Bases
