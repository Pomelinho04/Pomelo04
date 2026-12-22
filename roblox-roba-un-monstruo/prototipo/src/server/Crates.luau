-- Cajas de bates: el servidor sortea, cobra y guarda. El cliente solo enseña el resultado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bats = require(ReplicatedStorage.Shared.Bats)
local Bat = require(script.Parent.Bat)
local Carry = require(script.Parent.Carry)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Remotes = ReplicatedStorage.Remotes

local Crates = {}
local random = Random.new()

function Crates.open(player, index)
	local data, crate = Data.get(player), Bats.Crates[index]
	if not data or not crate or Carry.isCarrying(player) then
		return
	end
	if data.Coins < crate.Cost then
		Remotes.Notice:FireClient(player, "Te faltan monedas para la " .. crate.Name, "bad")
		return
	end
	data.Coins -= crate.Cost
	local id = Bats.roll(crate, random:NextNumber(), random:NextNumber())
	local refund = 0
	if table.find(data.Bats, id) then
		refund = math.floor(crate.Cost * Bats.DuplicateRefund)
		data.Coins += refund
	else
		table.insert(data.Bats, id)
	end
	Coins.publish(player)
	Data.saveSoon(player)
	Remotes.CrateResult:FireClient(player, index, id, refund)
end

function Crates.equip(player, id)
	local data = Data.get(player)
	if not data or type(id) ~= "string" or id == data.Bat or not table.find(data.Bats, id) then
		return
	end
	data.Bat = id
	Coins.publish(player)
	Data.saveSoon(player)
	Bat.refresh(player)
end

function Crates.setup(prompts)
	for _, entry in prompts do
		entry.prompt.Triggered:Connect(function(player)
			Crates.open(player, entry.index)
		end)
	end
end

return Crates
