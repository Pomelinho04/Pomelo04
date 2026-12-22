-- Cuenta las misiones de cada jugador y entrega su experiencia para el pase.
-- El cliente lee el atributo Missions: "día;semana;progreso diario;progreso semanal".
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local List = require(ReplicatedStorage.Shared.Missions)
local Data = require(script.Parent.Data)
local Pass = require(script.Parent.Pass)
local Remotes = ReplicatedStorage.Remotes

local Missions = {}
local cleanSince = {} -- [Player] = desde cuándo está aquí sin morir

local function publish(player, saved)
	player:SetAttribute("Missions", table.concat({ saved.Day, saved.Week, table.concat(saved.Daily, ","), table.concat(saved.Weekly, ",") }, ";"))
end

-- Pone las del día y la semana actuales; al cambiar, el progreso empieza de cero.
local function renew(player)
	local data = Data.get(player)
	if not data then
		return nil
	end
	local saved = data.Missions
	local day, week = List.period(os.time())
	if saved.Day ~= day or saved.Week ~= week or not player:GetAttribute("Missions") then
		if saved.Day ~= day then
			saved.Day, saved.Daily = day, { 0, 0, 0 }
		end
		if saved.Week ~= week then
			saved.Week, saved.Weekly = week, { 0, 0, 0 }
		end
		publish(player, saved)
	end
	return saved
end

function Missions.setup(player)
	cleanSince[player] = workspace:GetServerTimeNow()
	renew(player)
end

function Missions.add(player, event)
	local saved = renew(player)
	if not saved then
		return
	end
	local changed = false
	for _, group in {
		{ list = List.pick(List.Daily, saved.Day), progress = saved.Daily, name = "Misión diaria" },
		{ list = List.pick(List.Weekly, saved.Week), progress = saved.Weekly, name = "Misión semanal" },
	} do
		for i, mission in group.list do
			if mission.Event == event and group.progress[i] < mission.Goal then
				changed = true
				group.progress[i] += 1
				if group.progress[i] == mission.Goal then
					Remotes.Notice:FireClient(player, "📜 " .. group.name .. " hecha: +" .. mission.Xp .. " XP para el pase", "good")
					Pass.addXp(player, mission.Xp)
					Data.saveSoon(player)
				end
			end
		end
	end
	if changed then
		publish(player, saved)
	end
end

function Missions.onDeath(player)
	cleanSince[player] = workspace:GetServerTimeNow()
end

-- Al acabar un evento: cuenta para quien estaba desde el principio y no ha muerto.
function Missions.onEventEnd(startAt)
	for player, since in table.clone(cleanSince) do
		if since <= startAt then
			Missions.add(player, "Survive")
		end
	end
end

-- Llamar cada segundo: cambia las misiones a su hora aunque nadie salga.
function Missions.step()
	for player in table.clone(cleanSince) do
		renew(player)
	end
end

function Missions.forget(player)
	cleanSince[player] = nil
end

return Missions
