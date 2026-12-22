-- Bate: cada clic lo mueve; si acierta, empuja y sube la Furia de quien esté cargando.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PropArt = require(ReplicatedStorage.Shared.PropArt)
local Shapes = require(ReplicatedStorage.Shared.Shapes)
local Carry = require(script.Parent.Carry)
local Remotes = ReplicatedStorage.Remotes

local Bat = {}
local lastSwing = {} -- [Player] = último movimiento
local lastHit = {} -- [Player] = último golpe acertado

local function rootOf(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function swing(player, tool)
	local root = rootOf(player)
	local now = os.clock()
	if not root or Carry.isCarrying(player) or now - (lastSwing[player] or -math.huge) < Config.Bat.SwingTime * 0.9 then
		return
	end
	lastSwing[player] = now
	tool:SetAttribute("Swings", (tool:GetAttribute("Swings") or 0) + 1) -- los demás ven el golpe

	-- Fallar no gasta la recarga; acertar sí.
	if now - (lastHit[player] or -math.huge) < Config.Bat.Cooldown then
		return
	end

	local target, targetRoot, best = nil, nil, Config.Bat.Range
	for _, other in Players:GetPlayers() do
		local otherRoot = other ~= player and rootOf(other)
		if otherRoot then
			local offset = otherRoot.Position - root.Position
			-- Solo cuenta lo que hay delante.
			if offset.Magnitude <= best and offset:Dot(root.CFrame.LookVector) > 0 then
				target, targetRoot, best = other, otherRoot, offset.Magnitude
			end
		end
	end
	if target then
		lastHit[player] = now
		local offset = targetRoot.Position - root.Position
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local direction = if flat.Magnitude > 0.1 then flat.Unit else root.CFrame.LookVector
		Remotes.Knock:FireClient(target, direction * Config.Bat.Knockback + Vector3.new(0, 20, 0))
		Carry.hit(target)
	end
end

function Bat.give(player)
	local tool = Instance.new("Tool")
	tool.Name = "Bate"
	tool.CanBeDropped = false
	tool.ToolTip = "Golpea a quien te robe"

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.5, 4, 0.5)
	handle.Transparency = 1
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool
	tool.Grip = CFrame.new(0, -1.4, 0)

	for _, piece in PropArt.bat do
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
	trail.Lifetime = 0.15
	trail.Transparency = NumberSequence.new(0.4, 1)
	trail.LightEmission = 0.6
	trail.Enabled = false
	trail.Parent = handle
	CollectionService:AddTag(tool, "Bate")

	tool.Activated:Connect(function()
		swing(player, tool)
	end)
	tool.Parent = player:WaitForChild("Backpack")
end

function Bat.forget(player)
	lastSwing[player] = nil
	lastHit[player] = nil
end

return Bat
