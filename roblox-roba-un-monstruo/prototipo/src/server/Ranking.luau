-- Clasificaciones mundiales: quién ha renacido más y quién ha jugado más tiempo.
-- El cliente dibuja los carteles con los atributos TopRebirths y TopPlayed de workspace: "nombre|valor;nombre|valor".
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)

local Ranking = {}
local KINDS = { "Rebirths", "Played" }
local stores = {} -- [clase] = almacén
local known = { Rebirths = {}, Played = {} } -- [clase] = { [UserId] = valor }, lo último que se pudo leer
local sent = {} -- [Player] = { [clase] = valor }, para no escribir lo mismo dos veces
local names = {} -- [UserId] = nombre

local function getStore(kind)
	stores[kind] = stores[kind] or DataStoreService:GetOrderedDataStore(Config.Ranking.Stores[kind])
	return stores[kind]
end

local function submit(userId, kind, value)
	return (pcall(function()
		getStore(kind):SetAsync(tostring(userId), value)
	end))
end

local function nameOf(userId)
	if not names[userId] then
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if not ok then
			return "Jugador"
		end
		names[userId] = name
	end
	return names[userId]
end

-- Manda lo que haya cambiado. Se puede quedar esperando a Roblox.
local function save(player, values)
	for _, kind in KINDS do
		local value = values[kind]
		if value > 0 and (not sent[player] or sent[player][kind] ~= value) and submit(player.UserId, kind, value) and player.Parent then
			sent[player] = sent[player] or {}
			sent[player][kind] = value
		end
	end
end

local function read(kind)
	local ok, page = pcall(function()
		return getStore(kind):GetSortedAsync(false, Config.Ranking.Size):GetCurrentPage()
	end)
	if ok then
		known[kind] = {}
		for _, row in page do
			known[kind][tonumber(row.key)] = row.value
		end
	end
	-- Los que están aquí salen con su valor de ahora mismo.
	local best = table.clone(known[kind])
	for _, player in Players:GetPlayers() do
		local data = Data.get(player)
		if data then
			best[player.UserId] = data[kind]
			names[player.UserId] = player.Name
		end
	end
	local rows = {}
	for userId, value in best do
		if value > 0 then
			table.insert(rows, { userId = userId, value = value })
		end
	end
	table.sort(rows, function(a, b)
		return if a.value == b.value then a.userId < b.userId else a.value > b.value
	end)
	local list = {}
	for i = 1, math.min(#rows, Config.Ranking.Size) do
		list[i] = nameOf(rows[i].userId) .. "|" .. rows[i].value
	end
	workspace:SetAttribute("Top" .. kind, table.concat(list, ";"))
end

-- Guarda a los presentes y vuelve a leer las dos listas.
function Ranking.update()
	for _, player in Players:GetPlayers() do
		local data = Data.get(player)
		if data and Data.canSave(player) then
			save(player, { Rebirths = data.Rebirths, Played = data.Played })
		end
	end
	for _, kind in KINDS do
		read(kind)
	end
end

-- Llamar cada segundo: cuenta el tiempo jugado.
function Ranking.step()
	for _, player in Players:GetPlayers() do
		local data = Data.get(player)
		if data then
			data.Played += 1
		end
	end
end

-- Llamar antes de cerrar la partida.
function Ranking.leave(player)
	local data = Data.get(player)
	if data and Data.canSave(player) then
		task.spawn(save, player, { Rebirths = data.Rebirths, Played = data.Played })
	end
	sent[player] = nil
end

return Ranking
