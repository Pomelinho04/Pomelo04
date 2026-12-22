-- Movimiento del bate. El propio jugador lo ve al instante; los demás, cuando avisa el servidor.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Bats = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Bats"))
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Swing = {}
local playing = {} -- [Tool] = { weld, rest, start }
local known = {}

-- Grados del bate según avanza el golpe (0 a 1): coge impulso, golpea y vuelve.
local KEYS = { { 0, 0 }, { 0.25, 45 }, { 0.55, -110 }, { 0.7, -110 }, { 1, 0 } }

local function angleAt(alpha)
	for i = 2, #KEYS do
		local from, to = KEYS[i - 1], KEYS[i]
		if alpha <= to[1] then
			local part = (alpha - from[1]) / (to[1] - from[1])
			part = part * part * (3 - 2 * part)
			return from[2] + (to[2] - from[2]) * part
		end
	end
	return 0
end

local function finish(tool)
	local swing = playing[tool]
	if swing then
		playing[tool] = nil
		swing.weld.C0 = swing.rest
		if swing.trail then
			swing.trail.Enabled = false
		end
	end
end

local function play(tool, mine)
	if playing[tool] then
		return
	end
	local character = tool.Parent
	local weld = character and character:IsA("Model") and character:FindFirstChild("RightGrip", true)
	if not weld then
		return
	end
	if mine then
		-- El guion de animación de Roblox lee este valor y mueve el brazo.
		local arm = Instance.new("StringValue")
		arm.Name = "toolanim"
		arm.Value = "Slash"
		arm.Parent = tool
		Debris:AddItem(arm, 1)
	end
	local trail = tool:FindFirstChild("Estela", true)
	if trail then
		trail.Enabled = true
	end
	playing[tool] = { weld = weld, rest = weld.C0, start = os.clock(), trail = trail }
end

local function add(tool)
	if known[tool] then
		return
	end
	known[tool] = true
	local function isMine()
		return tool.Parent == Players.LocalPlayer.Character
	end
	tool.Activated:Connect(function()
		play(tool, true)
	end)
	tool:GetAttributeChangedSignal("Swings"):Connect(function()
		if not isMine() then
			play(tool, false)
		end
	end)
	tool.Unequipped:Connect(function()
		finish(tool)
	end)
	tool.Destroying:Connect(function()
		playing[tool] = nil
		known[tool] = nil
	end)
end

-- Efecto de un golpe acertado, según la rareza del bate.
function Swing.hit(position, id)
	local item = Bats.Items[id]
	local rarity = Bats.Rarities[item.Rarity]
	local colors = ColorSequence.new(Color3.fromHex(item.Color), Color3.fromHex(item.Color2))
	local function ghost(shape, size)
		local part = Instance.new("Part")
		part.Shape = shape
		part.Size = size
		part.Color = Color3.fromHex(item.Color)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.CastShadow = false
		part.CFrame = CFrame.new(position)
		part.Parent = workspace
		Debris:AddItem(part, 1.5)
		return part
	end
	local center = ghost(Enum.PartType.Ball, Vector3.new(1, 1, 1))
	center.Transparency = 1
	local burst = Instance.new("ParticleEmitter")
	burst.Enabled = false
	burst.Color = colors
	burst.LightEmission = 0.8
	burst.Lifetime = NumberRange.new(0.4, 0.9)
	burst.Speed = NumberRange.new(8, 18)
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Size = NumberSequence.new(0.7, 0)
	burst.Parent = center
	burst:Emit(rarity.Burst)
	if rarity.Wave > 0 then
		local wave = ghost(Enum.PartType.Cylinder, Vector3.new(0.3, 2, 2))
		wave.CFrame = CFrame.new(position - Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
		wave.Transparency = 0.3
		TweenService:Create(wave, TweenInfo.new(0.5), { Size = Vector3.new(0.3, rarity.Wave, rarity.Wave), Transparency = 1 }):Play()
	end
end

function Swing.start()
	CollectionService:GetInstanceAddedSignal("Bate"):Connect(add)
	for _, tool in CollectionService:GetTagged("Bate") do
		add(tool)
	end
end

function Swing.step()
	for tool, swing in table.clone(playing) do
		local alpha = (os.clock() - swing.start) / Config.Bat.SwingTime
		if alpha >= 1 or swing.weld.Parent == nil then
			finish(tool)
		else
			swing.weld.C0 = swing.rest * CFrame.Angles(math.rad(angleAt(alpha)), 0, 0)
		end
	end
end

return Swing
