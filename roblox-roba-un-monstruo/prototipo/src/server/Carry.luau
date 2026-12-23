-- Cargar, Furia, entrega y escape. El servidor decide todo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Fury = require(ReplicatedStorage.Shared.Fury)
local Bases = require(script.Parent.Bases)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Monsters = require(script.Parent.Monsters)
local Protect = require(script.Parent.Protect)
local Pvp = require(script.Parent.Pvp)
local Upgrades = require(script.Parent.Upgrades)
local Remotes = ReplicatedStorage.Remotes

local Carry = {}
Carry.onChange = nil -- lo asigna Main: function(player, carrying)
Carry.onDelivered = nil -- igual: function(player, monster, robado a otro jugador, robado de una base, también de práctica)
Carry.onCalm = nil -- igual: function(player), al acertar una letra
Carry.onSold = nil -- igual: function(player)
local active = {} -- [Player] = carga en curso
local stats = { steal = { tries = 0, wins = 0 }, wild = { tries = 0, wins = 0 } }
local random = Random.new()

local function randomKey()
	return random:NextInteger(1, #Fury.KEYS)
end

local function aliveParts(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and root and humanoid.Health > 0 then
		return humanoid, root
	end
	return nil, nil
end

-- Quita la carga al jugador. No decide adónde va el monstruo.
-- won = nil: intento cortado, no cuenta para el porcentaje de éxito.
local function stop(carry, won, reason)
	active[carry.player] = nil
	carry.weld:Destroy()
	carry.humanoid.WalkSpeed = Upgrades.walkSpeed(carry.player)
	Carry.onChange(carry.player, false)

	local part = carry.monster.part
	part.Anchored = true
	part:SetAttribute("Fury", 0)
	part:SetAttribute("CarrierId", 0)

	local kind = if carry.victim then "steal" else "wild"
	local s = stats[kind]
	if won ~= nil then
		s.tries += 1
		s.wins += if won then 1 else 0
	end
	if RunService:IsStudio() then
		print(string.format(
			"[Prueba] %s | %s | %s | %.1f s | éxito acumulado %d/%d (%d %%)",
			if carry.victim then "ROBO" else "CAPTURA",
			carry.monster.rarity,
			reason,
			os.clock() - carry.startedAt,
			s.wins,
			s.tries,
			math.round(100 * s.wins / math.max(s.tries, 1))
		))
	end

	if not won and carry.paid > 0 then
		Coins.add(carry.player, carry.paid) -- solo se paga si llega a tu base
	end

	Remotes.CarryChanged:FireClient(carry.player, nil)
	if carry.victim and carry.victim.owner then
		Remotes.Alarm:FireClient(carry.victim.owner, nil)
	end
end

local function escape(carry, reason)
	stop(carry, false, reason)
	Monsters.flee(carry.monster)
	Remotes.Notice:FireClient(carry.player, if carry.paid > 0 then "¡Se ha escapado! Recuperas tus monedas" else "¡Se ha escapado!", "bad")
	if carry.victim and carry.victim.owner then
		Remotes.Notice:FireClient(carry.victim.owner, "¡Tu monstruo vuelve a casa!", "good")
	end
end

local function deliver(carry)
	local base = Bases.of(carry.player)
	local slot = base and Bases.freeSlot(base)
	if not slot then
		escape(carry, "sin hueco")
		return
	end
	if carry.victim and carry.victim.owner and not carry.revenge and not Protect.canLose(carry.victim.owner) then
		escape(carry, "límite de robos")
		return
	end
	-- Llegar mucho más rápido de lo posible huele a teletransporte.
	local distance = (carry.root.Position - carry.startPosition).Magnitude
	local maxSpeed = Upgrades.walkSpeed(carry.player) * Config.CarrySpeedFactor * Config.SprintFactor * 1.4
	if os.clock() - carry.startedAt < distance / maxSpeed then
		escape(carry, "velocidad imposible")
		return
	end

	local victimOwner = carry.victim and carry.victim.owner
	stop(carry, true, "entregado")
	-- Único momento en que cambia el dueño.
	Bases.detach(carry.monster)
	Bases.put(base, slot, carry.monster)
	Monsters.placeHome(carry.monster)

	Carry.onDelivered(carry.player, carry.monster, victimOwner ~= nil and not carry.revenge, carry.victim ~= nil and not carry.revenge)

	local name = Economy.monsterName(Config, carry.monster.species, carry.monster.variant)
	Remotes.Notice:FireClient(carry.player, "¡" .. name .. " es tuyo!", "good")
	if victimOwner then
		-- Las dos partidas se guardan pronto para que no se pierda ni se duplique.
		Data.saveSoon(carry.player)
		Data.saveSoon(victimOwner)
		Protect.onStolen(carry.player, victimOwner, carry.monster, carry.revenge)
		Remotes.Notice:FireClient(victimOwner, if carry.revenge then name .. " ha vuelto con su dueño" else "Te han robado: " .. name .. ". ¡Recupéralo! 🔥", "bad")
	end
end

function Carry.isCarrying(player)
	return active[player] ~= nil
end

-- Un jugador ha completado el botón sobre un monstruo.
function Carry.interact(player, monster)
	if active[player] or Pvp.isDown(player) or monster.destroyed or monster.state ~= "Home" then
		return
	end
	local humanoid, root = aliveParts(player)
	if not humanoid or (root.Position - monster.part.Position).Magnitude > Config.PickupDistance then
		return
	end
	local base = Bases.of(player)
	if not base then
		Remotes.Notice:FireClient(player, "No quedan bases libres en este servidor", "bad")
		return
	end
	if monster.base == base then
		local price = Coins.salePrice(player, monster)
		Bases.detach(monster)
		Monsters.destroy(monster)
		Coins.add(player, price)
		Carry.onSold(player)
		Remotes.Notice:FireClient(player, "Vendido por " .. price .. " monedas", "good")
		return
	end
	if monster.base and Bases.isLocked(monster.base) then
		Remotes.Notice:FireClient(player, "🔒 La base está cerrada", "bad")
		return
	end
	local reason = Protect.blockReason(player, monster)
	if reason then
		Remotes.Notice:FireClient(player, "🛡 No se puede robar: " .. reason, "bad")
		return
	end
	if monster.spot and monster.spot.zone > Coins.net(player) then
		Remotes.Notice:FireClient(player, "Necesitas la red " .. monster.spot.zone, "bad")
		return
	end
	if not Bases.freeSlot(base) then
		Remotes.Notice:FireClient(player, "Base llena: vende un monstruo", "bad")
		return
	end

	local cost = if monster.spot then Coins.captureCost(player, monster) else 0
	local missing = cost - Data.get(player).Coins
	if missing > 0 then
		Remotes.Notice:FireClient(player, "Te faltan " .. Economy.format(math.ceil(missing)) .. " monedas para capturarlo", "bad")
		return
	end
	if cost > 0 then
		Coins.add(player, -cost)
	end

	local now = os.clock()
	local victim = monster.base
	local revenge = Protect.isRevenge(player, monster)
	if victim and victim.owner and not revenge then
		Protect.onAttack(player)
	end
	local fury = Fury.new(Config.Fury, Config.Rarities[monster.rarity].Fury, victim ~= nil, now)
	if revenge then
		fury.rate *= Config.Protect.RevengeFury
		Remotes.Notice:FireClient(player, "🔥 ¡Venganza! Se enfada la mitad", "good")
	end
	Carry.onChange(player, true)
	humanoid.WalkSpeed = Upgrades.walkSpeed(player) * Config.CarrySpeedFactor

	local part = monster.part
	part.CFrame = root.CFrame * CFrame.new(0, 5, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = part
	weld.Parent = part
	part.Anchored = false
	part:SetAttribute("CarrierId", player.UserId)
	Monsters.setState(monster, "Carried")

	active[player] = {
		player = player,
		humanoid = humanoid,
		root = root,
		monster = monster,
		victim = victim,
		weld = weld,
		fury = fury,
		revenge = revenge,
		paid = cost,
		startedAt = now,
		startPosition = root.Position,
		nextSync = 0,
	}
	Remotes.CarryChanged:FireClient(player, part)
	if victim and victim.owner then
		Remotes.Alarm:FireClient(victim.owner, player)
	end
end

function Carry.answer(player, id, key)
	local carry = active[player]
	if not carry or type(id) ~= "number" or type(key) ~= "number" or not Fury.KEYS[key] then
		return
	end
	local success = Fury.answer(carry.fury, id, key, os.clock())
	if success ~= nil then
		Remotes.FuryResult:FireClient(player, if success then "ok" else "fail")
		if success then
			Carry.onCalm(player)
		end
	end
end

-- Suelta el monstruo, que vuelve a su sitio: al morir, al irse o por un golpe. Dice si llevaba algo.
function Carry.drop(player, reason)
	local carry = active[player]
	if carry then
		escape(carry, reason)
	end
	return carry ~= nil
end

-- La base del monstruo se vacía: se corta el robo sin premio.
function Carry.cancelMonster(monster)
	for _, carry in table.clone(active) do
		if carry.monster == monster then
			stop(carry, nil, "robo cortado")
			Remotes.Notice:FireClient(carry.player, "El dueño se ha ido o ha renacido", "bad")
		end
	end
end

function Carry.step(dt)
	local now = os.clock()
	for player, carry in table.clone(active) do
		local missed, prompt = Fury.step(carry.fury, dt, now, randomKey)
		if missed then
			Remotes.FuryResult:FireClient(player, "fail")
		end
		if prompt then
			Remotes.FuryPrompt:FireClient(player, prompt.id, prompt.key)
		end

		if carry.humanoid.Health <= 0 or carry.root.Parent == nil then
			escape(carry, "caído")
		elseif Fury.escaped(carry.fury) then
			-- Le explota en las manos: empujón hacia atrás y a casa.
			local blast = Config.FuryBlast
			local look = carry.root.CFrame.LookVector
			local push = Vector3.new(-look.X, 0, -look.Z) * blast.Push + Vector3.new(0, blast.Up, 0)
			Remotes.Boom:FireAllClients(carry.monster.part.Position, 9)
			Remotes.Knock:FireClient(player, push, blast.Stun)
			escape(carry, "Furia al máximo")
		elseif Bases.contains(Bases.of(player), carry.root.Position) then
			deliver(carry)
		elseif now >= carry.nextSync then
			carry.nextSync = now + 0.1
			carry.monster.part:SetAttribute("Fury", carry.fury.value)
		end
	end
end

return Carry
