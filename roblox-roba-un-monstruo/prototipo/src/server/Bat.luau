-- Bate: cada clic lo mueve. Si acierta, quita el monstruo y tumba; entre dos con PvP, quita vida.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bats = require(ReplicatedStorage.Shared.Bats)
local Config = require(ReplicatedStorage.Shared.Config)
local Shapes = require(ReplicatedStorage.Shared.Shapes)
local Boss = require(script.Parent.Boss)
local Carry = require(script.Parent.Carry)
local Data = require(script.Parent.Data)
local Pvp = require(script.Parent.Pvp)
local Remotes = ReplicatedStorage.Remotes

local Bat = {}
local lastSwing = {} -- [Player] = último movimiento
local readyAt = {} -- [Player] = cuándo puede volver a acertar

local function rootOf(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

-- A quién alcanza: el más cercano de los que tiene delante.
local function findTarget(player, root)
	local target, targetRoot, best = nil, nil, Config.Bat.Range
	for _, other in Players:GetPlayers() do
		local otherRoot = other ~= player and rootOf(other)
		local humanoid = otherRoot and other.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 and (Carry.isCarrying(other) or Pvp.canHit(player, other)) then
			local offset = otherRoot.Position - root.Position
			if offset.Magnitude <= best and offset:Dot(root.CFrame.LookVector) > 0 then
				target, targetRoot, best = other, otherRoot, offset.Magnitude
			end
		end
	end
	return target, targetRoot
end

local function swing(player, tool)
	local root = rootOf(player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local now = os.clock()
	if
		not root
		or not humanoid
		or humanoid.Health <= 0
		or Carry.isCarrying(player)
		or Pvp.isDown(player)
		or now - (lastSwing[player] or -math.huge) < Config.Bat.SwingTime * 0.9
	then
		return
	end
	lastSwing[player] = now
	tool:SetAttribute("Swings", (tool:GetAttribute("Swings") or 0) + 1) -- los demás ven el golpe

	-- Fallar no gasta la recarga; acertar a un jugador sí. Al jefe se le puede dar siempre.
	local target, targetRoot = nil, nil
	if now >= (readyAt[player] or 0) then
		target, targetRoot = findTarget(player, root)
	end
	if not target then
		local where = Boss.hit(player, root)
		if where then
			Remotes.BatHit:FireAllClients(where, tool:GetAttribute("Skin"))
		end
		return
	end
	local offset = targetRoot.Position - root.Position
	local flat = Vector3.new(offset.X, 0, offset.Z)
	local direction = if flat.Magnitude > 0.1 then flat.Unit else root.CFrame.LookVector
	Remotes.BatHit:FireAllClients(targetRoot.Position, tool:GetAttribute("Skin"))
	if Carry.drop(target, "golpe") then
		Remotes.Notice:FireClient(player, "¡Se le ha escapado!", "good")
	end
	if Pvp.areFighting(player, target) then
		readyAt[player] = now + Config.Pvp.Cooldown
		Remotes.Knock:FireClient(target, direction * Config.Pvp.Knockback + Vector3.new(0, 12, 0))
		Pvp.wound(player, target)
	else
		readyAt[player] = now + Config.Bat.Cooldown
		Pvp.knockDown(target)
		Remotes.Knock:FireClient(target, direction * Config.Bat.Knockback + Vector3.new(0, 20, 0), Config.Bat.Stun)
	end
end

local function find(player)
	local character, backpack = player.Character, player:FindFirstChild("Backpack")
	local tool = character and character:FindFirstChild("Bate")
	return tool or (backpack and backpack:FindFirstChild("Bate")), tool ~= nil
end

-- Quita el bate mientras se carga un monstruo.
function Bat.take(player)
	local tool = find(player)
	if tool then
		tool:Destroy()
	end
end

-- Cambia el bate por el elegido en el menú, sin soltarlo si lo llevaba en la mano.
function Bat.refresh(player)
	if Carry.isCarrying(player) then
		return -- lo recibirá al soltar el monstruo
	end
	local _, inHand = find(player)
	Bat.give(player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if inHand and humanoid then
		humanoid:EquipTool((find(player)))
	end
end

function Bat.give(player)
	Bat.take(player)
	local data = Data.get(player)
	local id = if data then data.Bat else Bats.Default
	local item = Bats.Items[id]
	local rarity = Bats.Rarities[item.Rarity]
	local colors = ColorSequence.new(Color3.fromHex(item.Color), Color3.fromHex(item.Color2))
	local tool = Instance.new("Tool")
	tool:SetAttribute("Skin", id)
	tool.Name = "Bate"
	tool.CanBeDropped = false
	tool.ToolTip = item.Name

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.5, 4, 0.5)
	handle.Transparency = 1
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool
	tool.Grip = CFrame.new(0, -1.4, 0)

	for _, piece in item.Pieces do
		local object = Shapes.make(piece)
		object.Anchored = false
		object.Massless = true
		local weld = Instance.new("Weld")
		weld.Part0 = handle
		weld.Part1 = object
		weld.C0 = Shapes.offset(piece)
		weld.Parent = object
		object.Parent = tool
	end
	local low, high = Instance.new("Attachment"), Instance.new("Attachment")
	low.Position = Vector3.new(0, 0.3, 0)
	high.Position = Vector3.new(0, 2, 0)
	low.Parent, high.Parent = handle, handle
	local trail = Instance.new("Trail")
	trail.Name = "Estela"
	trail.Attachment0, trail.Attachment1 = low, high
	trail.Lifetime = rarity.Trail
	trail.Color = colors
	trail.Transparency = NumberSequence.new(0.4, 1)
	trail.LightEmission = 0.6
	trail.Enabled = false
	trail.Parent = handle
	-- Cuanto más raro, más se nota: chispas, luz propia y golpe más vistoso (en el cliente).
	if rarity.Particles > 0 then
		local sparks = Instance.new("ParticleEmitter")
		sparks.Rate = rarity.Particles
		sparks.Color = colors
		sparks.LightEmission = 0.8
		sparks.Lifetime = NumberRange.new(0.4, 0.9)
		sparks.Speed = NumberRange.new(0.5, 2)
		sparks.SpreadAngle = Vector2.new(180, 180)
		sparks.Size = NumberSequence.new(0.3, 0)
		sparks.Parent = handle
	end
	if rarity.Light > 0 then
		local light = Instance.new("PointLight")
		light.Range = rarity.Light
		light.Color = Color3.fromHex(item.Color)
		light.Parent = handle
	end
	CollectionService:AddTag(tool, "Bate")

	tool.Activated:Connect(function()
		swing(player, tool)
	end)
	tool.Parent = player:WaitForChild("Backpack")
end

function Bat.forget(player)
	lastSwing[player] = nil
	readyAt[player] = nil
end

return Bat
