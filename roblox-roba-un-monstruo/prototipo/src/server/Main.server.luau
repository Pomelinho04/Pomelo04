-- Arranque del juego: une todos los módulos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local World = require(script.Parent.World)
local Monsters = require(script.Parent.Monsters)
local Bases = require(script.Parent.Bases)
local Carry = require(script.Parent.Carry)
local Coins = require(script.Parent.Coins)
local Crates = require(script.Parent.Crates)
local Data = require(script.Parent.Data)
local Aura = require(script.Parent.Aura)
local Index = require(script.Parent.Index)
local Shop = require(script.Parent.Shop)
local Bat = require(script.Parent.Bat)
local Boost = require(script.Parent.Boost)
local Boss = require(script.Parent.Boss)
local Friends = require(script.Parent.Friends)
local Missions = require(script.Parent.Missions)
local Night = require(script.Parent.Night)
local Pass = require(script.Parent.Pass)
local Plates = require(script.Parent.Plates)
local Protect = require(script.Parent.Protect)
local Pvp = require(script.Parent.Pvp)
local Ranking = require(script.Parent.Ranking)
local Rebirth = require(script.Parent.Rebirth)
local Rewards = require(script.Parent.Rewards)
local Upgrades = require(script.Parent.Upgrades)
local Weather = require(script.Parent.Weather)
local Remotes = ReplicatedStorage.Remotes

Players.CharacterAutoLoads = false

Monsters.onTriggered = Carry.interact
Bases.beforeClear = Carry.cancelMonster
Carry.onDelivered = function(player, monster, stolen, fromBase)
	Pass.onDelivered(player, monster.rarity, stolen)
	Index.add(player, monster)
	Missions.add(player, if fromBase then "Steal" else "Capture")
	if not fromBase and monster.rarity ~= Config.RarityOrder[1] then
		Missions.add(player, "Uncommon")
	end
end
Carry.onCalm = function(player)
	Missions.add(player, "Calm")
end
Carry.onSold = function(player)
	Missions.add(player, "Sell")
end
Boss.onDefeated = function(player)
	Missions.add(player, "Boss")
end
Weather.onEnd = Missions.onEventEnd
-- Con un monstruo encima no hay bate, y todos ven los brazos en alto.
Carry.onChange = function(player, carrying)
	if player.Character then
		player.Character:SetAttribute("Carrying", carrying)
	end
	if carrying then
		Bat.take(player)
	elseif player.Parent and player:FindFirstChild("Backpack") then
		Bat.give(player)
	end
end

local layout = World.build()
Bases.init(layout.bases)
Crates.setup(layout.crates)
for _, spot in layout.spots do
	Monsters.spawnWild(spot)
end

local function onCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.WalkSpeed = Upgrades.walkSpeed(player)
	Bat.give(player)
	Aura.apply(player)
	Pvp.onCharacter(player)
	humanoid.Died:Once(function()
		Carry.drop(player, "caído")
		Missions.onDeath(player)
		task.wait(Players.RespawnTime)
		if player.Parent then
			player:LoadCharacter()
		end
	end)
end

local function onPlayer(player)
	local base = Bases.claim(player)
	-- Sin base (servidor lleno) solo se mira: no se abre la partida guardada.
	if base then
		player.RespawnLocation = base.spawnPad
		local profile, problem = Data.load(player)
		if player.Parent == nil then
			Data.release(player) -- se fue mientras cargaba
			return
		end
		if not profile then
			player:Kick(problem)
			return
		end
		Bases.restore(base, profile.data.Monsters)
		Coins.setup(player)
		Rewards.catchUp(player)
		Index.catchUp(player)
		Missions.setup(player)
		task.spawn(Pass.setup, player)
		task.spawn(Friends.setup, player)
		task.spawn(Shop.setup, player)
	end
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	player:LoadCharacter()
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end

local function onLeave(player)
	Carry.drop(player, "se ha ido")
	Bases.release(player)
	Bat.forget(player)
	Protect.forget(player)
	Pvp.forget(player)
	Missions.forget(player)
	Friends.forget(player)
	Plates.forget(player)
	Ranking.leave(player)
	Data.release(player) -- espera a que termine de guardar
end
Players.PlayerRemoving:Connect(onLeave)

-- Al cerrarse el servidor, Roblox da 30 s para terminar de guardar.
game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		task.spawn(onLeave, player)
	end
	local limit = os.clock() + 25
	while Data.isBusy() and os.clock() < limit do
		task.wait(0.1)
	end
end)

Remotes.EquipBat.OnServerEvent:Connect(Crates.equip)
Remotes.EquipAura.OnServerEvent:Connect(Crates.equipAura)
Remotes.BuyPass.OnServerEvent:Connect(Pass.buy)
Remotes.BuyShop.OnServerEvent:Connect(Shop.buy)
Remotes.BoostMonster.OnServerEvent:Connect(Boost.request)
Remotes.SetPvp.OnServerEvent:Connect(Pvp.request)
Remotes.FuryAnswer.OnServerEvent:Connect(Carry.answer)
Remotes.Rebirth.OnServerEvent:Connect(function(player)
	if Plates.isOn(player, "Renacer") then
		Rebirth.request(player)
	end
end)
RunService.Heartbeat:Connect(Plates.step)
RunService.Heartbeat:Connect(Bases.trap)
RunService.Heartbeat:Connect(Weather.step)
RunService.Heartbeat:Connect(Boss.step)
RunService.Heartbeat:Connect(Carry.step)

task.spawn(function()
	while true do
		Ranking.update()
		task.wait(Config.Ranking.Every)
	end
end)

task.spawn(function()
	task.wait(Config.WildRefresh.First)
	while true do
		Monsters.refreshWild(layout.spots)
		task.wait(Config.WildRefresh.Every)
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		Night.step()
		Ranking.step()
		Coins.step()
		Protect.step()
		Missions.step()
		Data.step()
	end
end)
