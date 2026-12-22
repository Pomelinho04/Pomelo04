-- Jefe gigante: aparece cada cierto tiempo, persigue a quien esté cerca y se le pega con el bate.
-- El cliente lo dibuja sobre la pieza con la etiqueta "Jefe" (atributos Health, MaxHealth, Title y EndsAt).
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Climate = require(ReplicatedStorage.Shared.Climate)
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Coins = require(script.Parent.Coins)
local Remotes = ReplicatedStorage.Remotes

local Boss = {}
Boss.onDefeated = nil -- lo asigna Main: function(player), para cada uno que ha ayudado
local RULE = Config.Boss
local STOMP = Climate.Strikes.Jefe
local random = Random.new()
local nextAt = workspace:GetServerTimeNow() + RULE.First
workspace:SetAttribute("BossNext", nextAt)
local warned = false
local lastKind = 0
local boss = nil

local function flat(vector)
	return Vector3.new(vector.X, 0, vector.Z)
end

local function randomPoint()
	local angle, distance = random:NextNumber() * math.pi * 2, math.sqrt(random:NextNumber()) * Config.Map.Radius * 0.75
	return Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
end

-- Aparta un punto de las bases: ahí los jugadores están a salvo.
local function outside(position)
	for _, base in Config.Map.Bases do
		local center = Vector3.new(base[1], 0, base[2])
		local away = position - center
		if away.Magnitude < RULE.BaseGap then
			return center + (if away.Magnitude > 0.1 then away.Unit else Vector3.new(1, 0, 0)) * RULE.BaseGap
		end
	end
	return position
end

-- Altura del suelo contando las montañas.
local function groundAt(position)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Mapa.Colinas }
	local hit = workspace:Raycast(Vector3.new(position.X, 60, position.Z), Vector3.new(0, -60, 0), params)
	return if hit then hit.Position.Y else 0
end

-- Jugadores vivos fuera de las bases
local function exposed()
	local list = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 and not Climate.isSafe(root.Position.X, root.Position.Z, Config.Map.Bases, Config.Map.BaseHalfSize, 0) then
			table.insert(list, { player = player, root = root, humanoid = humanoid })
		end
	end
	return list
end

function Boss.spawn(now)
	local kind = random:NextInteger(1, #RULE.Kinds)
	if kind == lastKind then
		kind = kind % #RULE.Kinds + 1
	end
	lastKind = kind
	local info = RULE.Kinds[kind]
	local health = RULE.Health + RULE.HealthPerPlayer * #Players:GetPlayers()
	local spot = outside(randomPoint())
	local part = Instance.new("Part")
	part.Name = "Jefe"
	part.Size = Vector3.new(1, 1, 1)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CFrame = CFrame.new(spot + Vector3.new(0, groundAt(spot) + 1.5 * RULE.Scale, 0))
	part:SetAttribute("Species", info.Species)
	part:SetAttribute("Rarity", Config.Species[info.Species].Rarity)
	part:SetAttribute("Variant", "")
	part:SetAttribute("State", "Boss")
	part:SetAttribute("Scale", RULE.Scale)
	part:SetAttribute("Title", info.Name)
	part:SetAttribute("Health", health)
	part:SetAttribute("MaxHealth", health)
	part:SetAttribute("EndsAt", now + RULE.Time)
	part.Parent = workspace
	CollectionService:AddTag(part, "Jefe")
	boss = {
		part = part, name = info.Name, health = health, endAt = now + RULE.Time,
		position = spot, ground = groundAt(spot), goal = outside(randomPoint()), look = Vector3.new(0, 0, -1),
		hits = {}, stomps = {}, nextStomp = now + 4, nextLook = 0,
	}
	Remotes.Notice:FireAllClients("👹 ¡" .. info.Name .. " ha aparecido! Id a por él con el bate", "bad")
end

local function remove()
	boss.part:Destroy()
	boss = nil
end

local function defeat()
	local dead = boss
	remove()
	Remotes.Boom:FireAllClients(dead.position + Vector3.new(0, dead.ground + RULE.Scale, 0), 24)
	local best, most = nil, 0
	for player, damage in dead.hits do
		if damage > most then
			best, most = player, damage
		end
	end
	Remotes.Notice:FireAllClients("🏆 ¡" .. dead.name .. " ha caído! El que más ha pegado: " .. best.DisplayName, "good")
	for player, damage in dead.hits do
		if player.Parent and damage >= RULE.MinDamage then
			local prize = math.max(RULE.Coins, (player:GetAttribute("Income") or 0) * RULE.Seconds)
			prize = math.floor(prize * (if player == best then RULE.BestBonus else 1))
			Coins.add(player, prize)
			Remotes.Notice:FireClient(player, "👹 Premio por el jefe: +" .. Economy.format(prize) .. " monedas", "good")
			Boss.onDefeated(player)
		end
	end
end

-- Golpe de bate. Devuelve dónde ha dado, o nil si no llega.
function Boss.hit(player, root)
	if not boss then
		return nil
	end
	local offset = flat(boss.position - root.Position)
	if offset.Magnitude > RULE.Reach or offset.Magnitude > 4 and offset:Dot(root.CFrame.LookVector) <= 0 then
		return nil
	end
	local where = root.Position + root.CFrame.LookVector * 4 + Vector3.new(0, 2, 0)
	boss.hits[player] = (boss.hits[player] or 0) + RULE.Damage
	boss.health -= RULE.Damage
	boss.part:SetAttribute("Health", math.max(boss.health, 0))
	if boss.health <= 0 then
		defeat()
	end
	return where
end

local function stomp(targets, now)
	-- Pisa donde está el más cercano; si no hay nadie a mano, no ataca.
	local target, best = nil, RULE.StompRange
	for _, option in targets do
		local distance = flat(option.root.Position - boss.position).Magnitude
		if distance < best then
			target, best = option, distance
		end
	end
	if not target then
		return
	end
	local position = flat(target.root.Position)
	table.insert(boss.stomps, { position = position, at = now + STOMP.Warn })
	Remotes.Strike:FireAllClients("Jefe", position, now + STOMP.Warn)
end

local function land(targets, position)
	for _, target in targets do
		local away = flat(target.root.Position - position)
		if target.humanoid.Health > 0 and away.Magnitude <= STOMP.Radius then
			target.humanoid.Health = math.max(target.humanoid.Health - RULE.StompDamage, 0)
			local push = if away.Magnitude > 0.1 then away.Unit else Vector3.new(1, 0, 0)
			Remotes.Knock:FireClient(target.player, push * 45 + Vector3.new(0, 30, 0))
			if target.humanoid.Health <= 0 then
				Remotes.Notice:FireClient(target.player, STOMP.Text, "bad")
			end
		end
	end
end

local function move(targets, now, dt)
	-- Va a por el jugador más cercano; si no, pasea.
	local goal, best = boss.goal, RULE.Sight
	for _, option in targets do
		local distance = flat(option.root.Position - boss.position).Magnitude
		if distance < best then
			goal, best = flat(option.root.Position), distance
		end
	end
	local way = goal - boss.position
	if goal == boss.goal and way.Magnitude < 5 then
		boss.goal = outside(randomPoint())
	elseif way.Magnitude > (if goal == boss.goal then 1 else 8) then
		boss.look = way.Unit
		local before = boss.position
		boss.position = outside(before + way.Unit * math.min(RULE.Speed * dt, way.Magnitude))
		if goal == boss.goal and flat(boss.position - before).Magnitude < RULE.Speed * dt * 0.3 then
			boss.goal = outside(randomPoint()) -- atascado contra una base
		end
	end
	if now >= boss.nextLook then
		boss.nextLook = now + 0.25
		boss.height = groundAt(boss.position)
	end
	boss.ground += ((boss.height or 0) - boss.ground) * math.min(dt * 3, 1)
	local feet = boss.position + Vector3.new(0, boss.ground + 1.5 * RULE.Scale, 0)
	boss.part.CFrame = CFrame.lookAt(feet, feet + boss.look)
end

function Boss.step(dt)
	local now = workspace:GetServerTimeNow()
	if not boss then
		if now >= nextAt then
			warned = false
			nextAt += RULE.Every
			workspace:SetAttribute("BossNext", nextAt)
			Boss.spawn(now)
		elseif not warned and now >= nextAt - RULE.Warning then
			warned = true
			Remotes.Notice:FireAllClients("👹 Un jefe gigante llega en " .. RULE.Warning .. " s", "bad")
		end
		return
	elseif now >= boss.endAt then
		Remotes.Notice:FireAllClients("👹 " .. boss.name .. " se ha marchado", "bad")
		remove()
		return
	end
	local targets = exposed()
	move(targets, now, dt)
	if now >= boss.nextStomp then
		boss.nextStomp = now + RULE.StompEvery
		stomp(targets, now)
	end
	for i = #boss.stomps, 1, -1 do
		if now >= boss.stomps[i].at then
			land(targets, table.remove(boss.stomps, i).position)
		end
	end
end

return Boss
