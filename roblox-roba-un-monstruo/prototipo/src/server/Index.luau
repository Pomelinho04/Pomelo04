-- Índice: qué monstruos ha tenido cada jugador, normales y dorados. No se pierde al renacer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Prizes = require(ReplicatedStorage.Shared.Prizes)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Rewards = require(script.Parent.Rewards)
local Remotes = ReplicatedStorage.Remotes

local Index = {}

local function giveIfComplete(player, golden)
	local data = Data.get(player)
	local prize = if golden then Prizes.Index.Golden else Prizes.Index.Normal
	local have = 0
	for _, species in Config.SpeciesOrder do
		have += if table.find(data.Index, Economy.entry(species, golden)) then 1 else 0
	end
	if have >= prize.Need then
		Rewards.grant(player, prize, "¡Premio del índice!")
	end
end

function Index.add(player, monster)
	local data = Data.get(player)
	local entry = Economy.entry(monster.species, monster.golden)
	if not data or table.find(data.Index, entry) then
		return
	end
	table.insert(data.Index, entry)
	Coins.publish(player)
	Data.saveSoon(player)
	Remotes.Notice:FireClient(player, "📖 Nuevo en tu índice: " .. Economy.monsterName(Config, monster.species, monster.golden), "good")
	giveIfComplete(player, monster.golden)
end

-- Al entrar: cuenta lo que ya había en la base, por si se guardó antes de existir el índice.
function Index.catchUp(player)
	local data = Data.get(player)
	for _, entry in data.Monsters do
		if entry ~= "" and not table.find(data.Index, entry) then
			table.insert(data.Index, entry)
		end
	end
	giveIfComplete(player, false)
	giveIfComplete(player, true)
	Coins.publish(player)
end

return Index
