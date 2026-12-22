-- Entrega premios fijos: monedas, bates y auras.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Economy = require(ReplicatedStorage.Shared.Economy)
local Prizes = require(ReplicatedStorage.Shared.Prizes)
local Coins = require(script.Parent.Coins)
local Crates = require(script.Parent.Crates)
local Data = require(script.Parent.Data)
local Remotes = ReplicatedStorage.Remotes

local Rewards = {}
local LEGENDARY = 3

-- `reason` se enseña al jugador; sin ella, se entrega en silencio.
function Rewards.grant(player, prize, reason)
	local data = Data.get(player)
	if not data then
		return
	end
	if prize.Coins then
		data.Coins += prize.Coins
		if reason then
			Remotes.Notice:FireClient(player, reason .. ": +" .. Economy.format(prize.Coins) .. " monedas", "good")
		end
	else
		local kind = if prize.Bat then "Bat" else "Aura"
		local id = prize.Bat or prize.Aura
		local list = if prize.Bat then data.Bats else data.Auras
		if not table.find(list, id) then
			table.insert(list, id)
			if reason then
				Remotes.Reward:FireClient(player, kind, id, reason)
			end
		end
	end
	Coins.publish(player)
	Data.saveSoon(player)
end

function Rewards.onRebirth(player)
	local data = Data.get(player)
	local prize = Prizes.Rebirth[data.Rebirths]
	if prize then
		Rewards.grant(player, prize, "Premio por renacer " .. data.Rebirths)
	else
		Crates.give(player, LEGENDARY, 0)
	end
end

-- Quien renació antes de que hubiera premios los recibe al entrar.
function Rewards.catchUp(player)
	for i = 1, math.min(Data.get(player).Rebirths, #Prizes.Rebirth) do
		Rewards.grant(player, Prizes.Rebirth[i], nil)
	end
end

return Rewards
