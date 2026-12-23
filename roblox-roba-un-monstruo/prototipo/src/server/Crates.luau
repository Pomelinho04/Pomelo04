-- Cajas y colección: el servidor sortea, cobra y guarda. El cliente solo enseña el resultado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bats = require(ReplicatedStorage.Shared.Bats)
local Aura = require(script.Parent.Aura)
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
	-- Las monedas se venden por Robux: donde Roblox restringe el azar de pago, no hay cajas.
	if player:GetAttribute("CoinShop") ~= true then
		Remotes.Notice:FireClient(player, "Las cajas no están disponibles para tu cuenta o región", "bad")
		return
	end
	if data.Coins < crate.Cost then
		Remotes.Notice:FireClient(player, "Te faltan monedas para la " .. crate.Name, "bad")
		return
	end
	data.Coins -= crate.Cost
	Crates.give(player, index, math.floor(crate.Cost * Bats.DuplicateRefund))
end

-- Sortea un bate de esa caja. Si es repetido, da `consolation` monedas.
function Crates.give(player, index, consolation)
	local data, crate = Data.get(player), Bats.Crates[index]
	local id = Bats.roll(crate, random:NextNumber(), random:NextNumber())
	local refund = nil -- nil: es nuevo
	if table.find(data.Bats, id) then
		refund = consolation
		data.Coins += consolation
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

function Crates.equipAura(player, id)
	local data = Data.get(player)
	if not data or type(id) ~= "string" or id == data.Aura or (id ~= "" and not table.find(data.Auras, id)) then
		return
	end
	data.Aura = id
	Coins.publish(player)
	Data.saveSoon(player)
	Aura.apply(player)
end

function Crates.setup(prompts)
	for _, entry in prompts do
		entry.prompt.Triggered:Connect(function(player)
			Crates.open(player, entry.index)
		end)
	end
end

return Crates
