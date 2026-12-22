-- Más monedas por cada amigo que esté en el mismo servidor. Coins lee el atributo Friends.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = ReplicatedStorage.Remotes

local Friends = {}
local with = {} -- [Player] = { [Player amigo] = true }

local function publish(player)
	local count = 0
	for _ in with[player] do
		count += 1
	end
	player:SetAttribute("Friends", count)
end

local function greet(player, friend)
	Remotes.Notice:FireClient(player, "👥 " .. friend.DisplayName .. " está aquí: +" .. math.round(Config.Friends.Bonus * 100) .. " % de monedas", "good")
end

-- Pregunta a Roblox por cada jugador del servidor. Puede tardar.
function Friends.setup(player)
	with[player] = {}
	publish(player)
	for _, other in Players:GetPlayers() do
		if other == player or not with[other] then
			continue
		end
		local ok, friends = pcall(function()
			return player:IsFriendsWithAsync(other.UserId)
		end)
		-- Mientras respondía, cualquiera de los dos se ha podido ir.
		if ok and friends and with[player] and with[other] then
			with[player][other], with[other][player] = true, true
			publish(player)
			publish(other)
			greet(player, other)
			greet(other, player)
		end
	end
end

function Friends.forget(player)
	for friend in with[player] or {} do
		if with[friend] then
			with[friend][player] = nil
			publish(friend)
		end
	end
	with[player] = nil
end

return Friends
