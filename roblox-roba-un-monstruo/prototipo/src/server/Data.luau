-- Guardado con bloqueo de sesión: una partida solo puede estar abierta en un servidor.
-- Si la carga falla, NO se juega con datos vacíos (así nunca se pisa una partida buena).
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Auras = require(ReplicatedStorage.Shared.Auras)
local Bats = require(ReplicatedStorage.Shared.Bats)
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Prizes = require(ReplicatedStorage.Shared.Prizes)

local Data = {}
local profiles = {} -- [Player] = { key, userId, data, canSave, lastSave, wantSave, saving }
local releasing = {} -- [clave] = true mientras se cierra una partida
local serverId = HttpService:GenerateGUID(false)

local store = nil
local function getStore()
	-- GetDataStore da error si el juego no está publicado.
	if not store then
		store = DataStoreService:GetDataStore(Config.Save.StoreName)
	end
	return store
end

local function isMonster(value)
	return type(value) == "string" and Config.Rarities[(Economy.parse(value))] ~= nil
end

local function clean(raw)
	return Economy.sanitize(raw, {
		StartSlots = Config.StartSlots,
		MaxSlots = Config.StartSlots + #Config.SlotCosts,
		MaxNet = #Config.Nets,
		Rebirth = Config.Rebirth,
		Upgrades = Config.Upgrades,
		Bats = Bats.Items,
		DefaultBat = Bats.Default,
		Auras = Auras.Items,
		MaxPass = #Prizes.Pass,
	}, isMonster)
end

-- Devuelve: "ok" + datos, "locked" o "error" + mensaje
local function tryOpen(key, userId)
	local locked = false
	local ok, result = pcall(function()
		return getStore():UpdateAsync(key, function(old)
			local record = old or {}
			local lock = record.Lock
			locked = lock ~= nil and lock.Server ~= serverId and os.time() - lock.Time < Config.Save.LockTimeout
			if locked then
				return nil -- no se escribe nada
			end
			record.Lock = { Server = serverId, Time = os.time() }
			return record, { userId }
		end)
	end)
	if not ok then
		return "error", result
	elseif locked or result == nil then
		return "locked", nil
	end
	return "ok", result.Data
end

-- Espera a tener los datos. Devuelve la partida, o nil y el motivo.
function Data.load(player)
	local key = "Jugador_" .. player.UserId
	while releasing[key] do
		task.wait(0.2)
	end

	local status, result
	for attempt = 1, Config.Save.LoadAttempts do
		status, result = tryOpen(key, player.UserId)
		if status == "ok" or (status == "error" and RunService:IsStudio()) then
			break
		end
		if attempt < Config.Save.LoadAttempts then
			task.wait(Config.Save.RetryDelay)
		end
	end

	local canSave = status == "ok"
	if not canSave then
		warn("[Guardado] No se pudo cargar a " .. player.Name .. ": " .. status .. " " .. tostring(result))
		if status == "locked" then
			return nil, "Tu partida sigue abierta en otro servidor. Vuelve a entrar en unos minutos."
		elseif not RunService:IsStudio() then
			return nil, "No hemos podido cargar tu partida. No se ha perdido nada: vuelve a entrar."
		end
	end

	local profile = {
		key = key,
		userId = player.UserId,
		data = clean(if canSave then result else nil),
		canSave = canSave, -- false solo en Studio sin acceso al almacén
		lastSave = os.clock(),
		wantSave = false,
		saving = false,
	}
	profiles[player] = profile
	return profile, nil
end

function Data.get(player)
	local profile = profiles[player]
	return profile and profile.data
end

function Data.canSave(player)
	local profile = profiles[player]
	return profile ~= nil and profile.canSave
end

-- Escribe la partida. Con `close`, además suelta el bloqueo. Devuelve si se ha guardado.
local function write(profile, close)
	if not profile.canSave then
		return false
	end
	while profile.saving do
		task.wait(0.1)
	end
	profile.saving = true
	profile.wantSave = false
	profile.lastSave = os.clock()
	local saved = false

	for attempt = 1, Config.Save.SaveAttempts do
		local lost = false
		local ok, problem = pcall(function()
			getStore():UpdateAsync(profile.key, function(old)
				lost = old ~= nil and old.Lock ~= nil and old.Lock.Server ~= serverId
				if lost then
					return nil -- otro servidor manda ahora: no se pisa
				end
				return {
					Data = table.clone(profile.data),
					Lock = if close then nil else { Server = serverId, Time = os.time() },
				}, { profile.userId }
			end)
		end)
		if ok then
			saved = not lost
			if lost then
				profile.canSave = false
				warn("[Guardado] Otro servidor tiene abierta la partida " .. profile.key)
			end
			break
		end
		warn("[Guardado] Intento " .. attempt .. " fallido en " .. profile.key .. ": " .. tostring(problem))
		if attempt < Config.Save.SaveAttempts then
			task.wait(2)
		end
	end
	profile.saving = false
	return saved
end

-- Guarda ya y espera. true si ha quedado guardado.
function Data.saveNow(player)
	local profile = profiles[player]
	return profile ~= nil and write(profile, false)
end

-- Pide guardar pronto (tras un robo o una compra).
function Data.saveSoon(player)
	local profile = profiles[player]
	if profile then
		profile.wantSave = true
	end
end

-- Llamar cada segundo.
function Data.step()
	local now = os.clock()
	for player, profile in table.clone(profiles) do
		local waited = now - profile.lastSave
		if not profile.saving and (waited >= Config.Save.AutoSave or (profile.wantSave and waited >= Config.Save.MinGap)) then
			task.spawn(function()
				write(profile, false)
				if not profile.canSave and profiles[player] == profile and not RunService:IsStudio() then
					player:Kick("Tu partida se ha abierto en otro servidor.")
				end
			end)
		end
	end
end

-- Guarda, suelta el bloqueo y olvida al jugador. Se puede llamar dos veces.
function Data.release(player)
	local profile = profiles[player]
	if not profile then
		return
	end
	profiles[player] = nil
	releasing[profile.key] = true
	write(profile, true)
	releasing[profile.key] = nil
end

function Data.isBusy()
	return next(profiles) ~= nil or next(releasing) ~= nil
end

return Data
