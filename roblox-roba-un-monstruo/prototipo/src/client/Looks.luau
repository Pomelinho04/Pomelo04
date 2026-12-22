-- Aspecto y animación de los monstruos. Solo existe en cada cliente:
-- el servidor mueve un cubo invisible y aquí se dibuja el monstruo encima.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local MonsterArt = require(Shared:WaitForChild("MonsterArt"))
local Shapes = require(Shared:WaitForChild("Shapes"))

local Looks = {}
local looks = {} -- [cubo] = aspecto

local FAR = 150 -- más lejos no se anima
local HIDE = 300 -- más lejos ni se dibuja, para que vaya fluido en móvil
local LOOK_AT = 40 -- te miran si estás cerca
local RED = Color3.fromRGB(230, 45, 40)
local SPARKLES = { Legendario = true, Mitico = true, Secreto = true }

local folder = Instance.new("Folder")
folder.Name = "Aspecto"
folder.Parent = workspace

function Looks.add(root)
	local info = Config.Rarities[root:GetAttribute("Rarity")]
	local variant = root:GetAttribute("Variant") or ""
	local special = Config.Variants[variant]
	local model = Instance.new("Model")
	local name = Config.Species[root:GetAttribute("Species")].Name
	model.Name = name

	local items = {}
	for _, piece in MonsterArt[name] do
		local part = Shapes.make(piece)
		Shapes.dress(part, piece, variant)
		part.Parent = model
		table.insert(items, {
			part = part,
			tag = piece.tag,
			offset = Shapes.offset(piece),
			size = part.Size,
			color = part.Color,
			phase = math.atan2(piece.p[3], piece.p[1]),
			rainbow = if variant == "Rainbow" and Shapes.paintable(piece) then piece else nil,
		})
	end
	if special or SPARKLES[root:GetAttribute("Rarity")] then
		local sparkles = Instance.new("ParticleEmitter")
		sparkles.Color = ColorSequence.new(Color3.fromHex(if special then special.Color else info.Color))
		sparkles.LightEmission = 0.8
		sparkles.Rate = if special then 24 else 8
		sparkles.Lifetime = NumberRange.new(0.8, 1.5)
		sparkles.Speed = NumberRange.new(1, 2)
		sparkles.SpreadAngle = Vector2.new(180, 180)
		sparkles.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
		sparkles.Parent = root
	end
	if special then
		local light = Instance.new("PointLight")
		light.Color = Color3.fromHex(special.Color)
		light.Range = 14
		light.Parent = root
	end
	model.Parent = folder

	looks[root] = {
		big = root:GetAttribute("Scale") or 1, -- los jefes son el mismo dibujo, pero gigante
		smooth = root.CFrame,
		model = model,
		items = items,
		yaw = if root:GetAttribute("OwnerId") == 0 then math.pi else 0,
		last = root.Position,
		seed = math.random() * 10,
		drawn = false,
		scale = 1,
		rage = 0,
		blink = false,
	}
	return model
end

function Looks.remove(root)
	local look = looks[root]
	if look then
		looks[root] = nil
		look.model:Destroy()
	end
end

-- Movimiento propio de cada parte, según su etiqueta.
local function pose(item, t, speed, scale)
	local offset = item.offset
	local tag = item.tag
	if tag == "wingL" or tag == "wingR" then
		local side = if tag == "wingL" then -1 else 1
		local pivot = CFrame.new(side * 0.65, 0.1, 0.1)
		offset = pivot * CFrame.Angles(0, 0, side * math.sin(t * 7 * speed) * 0.4) * pivot:Inverse() * offset
	elseif tag == "tent" then
		local reach = Vector3.new(offset.X, 0, offset.Z).Magnitude
		offset = CFrame.Angles(0, math.sin(t * 3 * speed + item.phase * 2) * 0.09 * reach, 0) * offset
	elseif tag == "tail" then
		offset = CFrame.Angles(0, math.sin(t * 4 * speed) * 0.22, 0) * offset
	elseif tag == "float" then
		offset = CFrame.Angles(0, t * 1.2 * speed, 0) * CFrame.new(0, math.sin(t * 2 + item.phase) * 0.12, 0) * offset
	end
	if scale ~= 1 then
		offset = offset.Rotation + offset.Position * scale
	end
	return offset
end

function Looks.step(now, dt)
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local character = Players.LocalPlayer.Character
	local me = character and character:FindFirstChild("HumanoidRootPart")
	local parts, frames = {}, {}
	local rageAt, max = Config.Fury.RageAt, Config.Fury.Max

	for root, look in looks do
		local state = root:GetAttribute("State")
		local position = root.Position
		local distance = (position - eye).Magnitude
		if distance > HIDE and look.big == 1 and not root:GetAttribute("RevengeFor") then
			if look.model.Parent then
				look.model.Parent = nil
				look.drawn = false
			end
			look.last = position
			continue
		elseif not look.model.Parent then
			look.model.Parent = folder
		end
		if look.drawn and state == "Home" and position == look.last and distance > FAR then
			continue
		end

		local fury = root:GetAttribute("Fury") or 0
		local rage = math.clamp((fury - rageAt) / (max - rageAt), 0, 1)
		local speed = 1 + rage * 2 + (if state == "Carried" then 0.6 else 0)
		local t = now + look.seed

		-- Hacia dónde mira
		local base
		if state == "Carried" then
			base = root.CFrame
		elseif state == "Boss" then
			look.smooth = look.smooth:Lerp(root.CFrame, math.min(dt * 6, 1)) -- el servidor lo mueve a pasos
			base = look.smooth
		else
			local target = if root:GetAttribute("OwnerId") == 0 then math.pi else 0
			local toward = nil
			if state == "Fleeing" then
				toward = position - look.last
			elseif me and (me.Position - position).Magnitude < LOOK_AT then
				toward = me.Position - position
			end
			if toward and Vector3.new(toward.X, 0, toward.Z).Magnitude > 0.01 then
				target = math.atan2(-toward.X, -toward.Z)
			end
			local turn = (target - look.yaw + math.pi) % (2 * math.pi) - math.pi
			look.yaw += turn * math.min(dt * 8, 1)
			base = CFrame.new(position) * CFrame.Angles(0, look.yaw, 0)
		end
		look.last = position

		-- Respira, corre a saltitos o tiembla de rabia
		local hop = if state == "Fleeing" then math.abs(math.sin(t * 14)) * 0.9 elseif state == "Boss" then math.abs(math.sin(t * 3)) * 0.12 * look.big else math.abs(math.sin(t * 2 * speed)) * 0.1
		local roll = math.sin(t * 2 * speed) * 0.04 + rage * math.sin(t * 45) * 0.12
		base *= CFrame.new(0, hop, 0) * CFrame.Angles(0, 0, roll)

		local scale = look.big * (1 + 0.4 * rage)
		local blink = (t % 3.7) < 0.13
		local resized = math.abs(scale - look.scale) > 0.004 or blink ~= look.blink or not look.drawn
		local recolored = math.abs(rage - look.rage) > 0.01 or (rage == 0) ~= (look.rage == 0) or not look.drawn
		if resized then
			look.scale, look.blink = scale, blink
		end
		if recolored then
			look.rage = rage
		end

		for _, item in look.items do
			table.insert(parts, item.part)
			table.insert(frames, base * pose(item, t, speed, look.scale))
			if resized then
				local size = item.size * look.scale
				if item.tag == "eye" and blink then
					size *= Vector3.new(1, 0.12, 1)
				end
				item.part.Size = size
			end
			if item.rainbow then
				item.part.Color = Shapes.rainbow(item.rainbow, now * 0.25)
			end
			if recolored then
				if item.tag == "body" and not item.rainbow then
					item.part.Color = item.color:Lerp(RED, rage * 0.75)
				elseif item.tag == "brow" then
					item.part.Transparency = if rage > 0 or look.big > 1 then 0 else 1 -- los jefes, siempre con el ceño fruncido
				end
			end
		end
		look.drawn = true
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

return Looks
