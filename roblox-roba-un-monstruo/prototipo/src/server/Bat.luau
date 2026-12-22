-- Bate: empuja y sube la Furia de quien esté cargando.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Carry = require(script.Parent.Carry)
local Remotes = ReplicatedStorage.Remotes

local Bat = {}
local lastSwing = {} -- [Player] = momento del último golpe

local function rootOf(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function swing(player)
	local root = rootOf(player)
	local now = os.clock()
	if not root or Carry.isCarrying(player) or now - (lastSwing[player] or -math.huge) < Config.Bat.Cooldown then
		return
	end
	lastSwing[player] = now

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
	handle.Color = Color3.fromRGB(160, 110, 60)
	handle.Material = Enum.Material.Wood
	handle.Massless = true
	handle.Parent = tool
	tool.Grip = CFrame.new(0, -1.4, 0)

	tool.Activated:Connect(function()
		swing(player)
	end)
	tool.Parent = player:WaitForChild("Backpack")
end

function Bat.forget(player)
	lastSwing[player] = nil
end

return Bat
