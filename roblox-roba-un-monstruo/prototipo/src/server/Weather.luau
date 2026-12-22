-- Eventos climáticos: uno cada cierto tiempo, nunca dos a la vez. Aquí se decide a quién alcanzan.
-- El cliente lee los atributos Weather, WeatherNext, WeatherStart y WeatherEnd de workspace para dibujarlos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Climate = require(ReplicatedStorage.Shared.Climate)
local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = ReplicatedStorage.Remotes

local Weather = {}
local random = Random.new()
local startAt = workspace:GetServerTimeNow() + Config.Weather.Every
local endAt = 0
workspace:SetAttribute("WeatherNext", startAt)
local kind = nil -- anunciado o en curso
local lastKind = nil
local nextStrike = 0
local strikes = {}
local pools = {} -- charcos de lava: { position, rule, untilAt }
local tornado = nil -- { part, target }

local function safe(position, margin)
	return Climate.isSafe(position.X, position.Z, Config.Map.Bases, Config.Map.BaseHalfSize, margin)
end

local function randomPoint(limit)
	local angle, distance = random:NextNumber() * math.pi * 2, math.sqrt(random:NextNumber()) * limit
	return Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
end

-- Jugadores vivos fuera de un refugio
local function exposed()
	local list = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 and not safe(root.Position, 0) then
			table.insert(list, { player = player, root = root, humanoid = humanoid })
		end
	end
	return list
end

local function killAround(position, radius, height, text)
	for _, target in exposed() do
		local offset = target.root.Position - position
		if Vector3.new(offset.X, 0, offset.Z).Magnitude <= radius and offset.Y < height then
			target.humanoid.Health = 0
			Remotes.Notice:FireClient(target.player, text, "bad")
		end
	end
end

local function addStrike(rule, now)
	local position = randomPoint(Config.Map.Radius - 20)
	if kind == "Volcan" then
		-- El volcán tira sobre todo alrededor de sí mismo.
		local centers = Config.Map.Zones[4].Centers
		local center = centers[random:NextInteger(1, #centers)]
		position = Vector3.new(center[1], 0, center[2]) + randomPoint(75)
	end
	local targets = exposed()
	if #targets > 0 and random:NextNumber() < rule.Chance then
		local root = targets[random:NextInteger(1, #targets)].root
		position = Vector3.new(root.Position.X, 0, root.Position.Z) + randomPoint(rule.Near)
	end
	if safe(position, rule.Radius) then
		return
	end
	table.insert(strikes, { position = position, at = now + rule.Warn, rule = rule })
	Remotes.Strike:FireAllClients(kind, position, now + rule.Warn)
end

local function moveTornado(dt, strength)
	local rule = Climate.Tornado
	if not tornado then
		local part = Instance.new("Part")
		part.Name = "Huracan"
		part.Size = Vector3.new(1, 1, 1)
		part.Transparency = 1
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Position = randomPoint(Config.Map.Radius * 0.7)
		part.Parent = workspace
		tornado = { part = part, target = randomPoint(Config.Map.Radius * 0.8) }
	end
	local position = tornado.part.Position
	local way = tornado.target - position
	if way.Magnitude < 5 then
		tornado.target = randomPoint(Config.Map.Radius * 0.8)
	else
		position += way.Unit * math.min(rule.Speed * dt, way.Magnitude)
	end
	-- Rodea las bases en vez de cruzarlas.
	for _, base in Config.Map.Bases do
		local center = Vector3.new(base[1], 0, base[2])
		local away = position - center
		if away.Magnitude < rule.BaseGap then
			local side = Vector3.new(-away.Z, 0, away.X)
			local out = if away.Magnitude > 0.1 then away.Unit else Vector3.new(1, 0, 0)
			position = center + out * rule.BaseGap + (if side.Magnitude > 0.1 then side.Unit * rule.Speed * dt else Vector3.zero)
		end
	end
	tornado.part.Position = position
	killAround(position, rule.Kill * strength, 60, rule.Text)
end

local function clear()
	kind = nil
	table.clear(strikes)
	table.clear(pools)
	if tornado then
		tornado.part:Destroy()
		tornado = nil
	end
	workspace:SetAttribute("Weather", "")
end

-- Empieza el aviso de un evento. Sin nombre, sale uno al azar distinto del anterior.
function Weather.announce(name, now)
	clear()
	if not name then
		local options = {}
		for _, option in Climate.Order do
			if option ~= lastKind then
				table.insert(options, option)
			end
		end
		name = options[random:NextInteger(1, #options)]
	end
	kind, lastKind = name, name
	startAt = now + Config.Weather.Warning
	endAt = startAt + Climate.Kinds[name].Time
	nextStrike = startAt
	workspace:SetAttribute("WeatherStart", startAt)
	workspace:SetAttribute("WeatherEnd", endAt)
	workspace:SetAttribute("Weather", name)
end

function Weather.step(dt)
	local now = workspace:GetServerTimeNow()
	if not kind then
		if now >= startAt - Config.Weather.Warning then
			Weather.announce(nil, now)
		end
		return
	elseif now >= endAt then
		clear()
		startAt += Config.Weather.Every
		workspace:SetAttribute("WeatherNext", startAt)
		return
	elseif now < startAt then
		return
	end
	local strength = Climate.strength(now, startAt, endAt, Config.Weather.Fade)
	local rule = Climate.Strikes[kind]
	if rule and now >= nextStrike and now + rule.Warn + rule.Linger < endAt then
		nextStrike = now + rule.Every / math.max(strength, 0.25) -- pocos al principio y al final
		addStrike(rule, now)
	end
	for i = #strikes, 1, -1 do
		local strike = strikes[i]
		if now >= strike.at then
			table.remove(strikes, i)
			killAround(strike.position, strike.rule.Radius, 40, strike.rule.Text)
			if strike.rule.Linger > 0 then
				table.insert(pools, { position = strike.position, rule = strike.rule, untilAt = now + strike.rule.Linger })
			end
		end
	end
	for i = #pools, 1, -1 do
		local pool = pools[i]
		if now >= pool.untilAt then
			table.remove(pools, i)
		else
			killAround(pool.position, pool.rule.Radius * 0.85, 40, pool.rule.Text) -- un poco menos de lo que se ve
		end
	end
	if kind == "Huracan" then
		moveTornado(dt, strength)
	end
end

return Weather
