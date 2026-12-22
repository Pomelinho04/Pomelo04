-- Pone al personaje el aura elegida.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Auras = require(ReplicatedStorage.Shared.Auras)
local Data = require(script.Parent.Data)

local Aura = {}

function Aura.apply(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local old = root:FindFirstChild("Aura")
	if old then
		old:Destroy()
	end
	local data = Data.get(player)
	local item = data and Auras.Items[data.Aura]
	if not item then
		return
	end
	local holder = Instance.new("Attachment")
	holder.Name = "Aura"
	holder.Position = Vector3.new(0, -1.5, 0)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = item.Texture
	emitter.Color = ColorSequence.new(Color3.fromHex(item.Color), Color3.fromHex(item.Color2))
	emitter.Rate = item.Rate
	emitter.Size = NumberSequence.new(item.Size, 0)
	emitter.Transparency = NumberSequence.new(0.2, 1)
	emitter.Speed = NumberRange.new(item.Speed * 0.5, item.Speed)
	emitter.Acceleration = Vector3.new(0, item.Rise, 0)
	emitter.SpreadAngle = Vector2.new(80, 80)
	emitter.Lifetime = NumberRange.new(0.6, 1.3)
	emitter.LightEmission = 0.6
	emitter.Parent = holder
	if item.Light > 0 then
		local light = Instance.new("PointLight")
		light.Range = item.Light
		light.Color = Color3.fromHex(item.Color)
		light.Parent = holder
	end
	holder.Parent = root
end

return Aura
