-- Arranque del prototipo: une todos los módulos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local World = require(script.Parent.World)
local Monsters = require(script.Parent.Monsters)
local Bases = require(script.Parent.Bases)
local Carry = require(script.Parent.Carry)
local Coins = require(script.Parent.Coins)
local Data = require(script.Parent.Data)
local Bat = require(script.Parent.Bat)
local Plates = require(script.Parent.Plates)
local Protect = require(script.Parent.Protect)
local Rebirth = require(script.Parent.Rebirth)
local Remotes = ReplicatedStorage.Remotes

Players.CharacterAutoLoads = false

Monsters.onTriggered = Carry.interact
Monsters.onFavorite = Bases.toggleFavorite
Bases.beforeClear = Carry.cancelMonster

local layout = World.build()
Bases.init(layout.bases)
for _, spot in layout.spots do
	Monsters.spawnWild(spot)
end

local function onCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.WalkSpeed = Config.WalkSpeed
	Bat.give(player)
	humanoid.Died:Once(function()
		Carry.drop(player, "caído")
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
	Plates.forget(player)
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

Remotes.FuryAnswer.OnServerEvent:Connect(Carry.answer)
Remotes.Rebirth.OnServerEvent:Connect(function(player)
	if Plates.isOn(player, "Renacer") then
		Rebirth.request(player)
	end
end)
RunService.Heartbeat:Connect(Plates.step)
RunService.Heartbeat:Connect(Carry.step)

task.spawn(function()
	while true do
		task.wait(1)
		Coins.step()
		Protect.step()
		Data.step()
	end
end)
