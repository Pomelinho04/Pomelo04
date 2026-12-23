-- Día y noche, iguales para todo el servidor. Algunas noches sale la luna roja y se gana más.
-- El cliente dibuja el cielo con los atributos DayStart y RedMoon de workspace.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Remotes = ReplicatedStorage.Remotes

local Night = {}
local random = Random.new()
local startAt = workspace:GetServerTimeNow() - Config.Day.Start
local wasNight = false
workspace:SetAttribute("DayStart", startAt)
workspace:SetAttribute("RedMoon", false)

-- Por cuánto se multiplican ahora los ingresos.
function Night.bonus()
	return if workspace:GetAttribute("RedMoon") then Config.Day.RedBonus else 1
end

-- Llamar cada segundo.
function Night.step()
	local rule = Config.Day
	local night = (workspace:GetServerTimeNow() - startAt) % (rule.Day + rule.Night) >= rule.Day
	if night == wasNight then
		return
	end
	wasNight = night
	if night and random:NextNumber() < rule.RedChance then
		workspace:SetAttribute("RedMoon", true)
		Remotes.Notice:FireAllClients("🔴 ¡Luna roja! " .. Economy.factor(rule.RedBonus) .. " de monedas hasta que amanezca", "good")
	elseif not night and workspace:GetAttribute("RedMoon") then
		workspace:SetAttribute("RedMoon", false)
		Remotes.Notice:FireAllClients("☀️ Amanece y se va la luna roja", "good")
	end
end

return Night
