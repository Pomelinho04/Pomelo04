-- Arranque del prototipo: une todos los módulos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local World = require(script.Parent.World)
local Monsters = require(script.Parent.Monsters)
local Bases = require(script.Parent.Bases)
local Carry = require(script.Parent.Carry)
local Bat = require(script.Parent.Bat)
local Remotes = ReplicatedStorage.Remotes

Players.CharacterAutoLoads = false

Monsters.onTriggered = Carry.interact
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
	if base then
		player.RespawnLocation = base.spawnPad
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
Players.PlayerRemoving:Connect(function(player)
	Carry.drop(player, "se ha ido")
	Bases.release(player)
	Bat.forget(player)
end)

Remotes.FuryAnswer.OnServerEvent:Connect(Carry.answer)
RunService.Heartbeat:Connect(Carry.step)
