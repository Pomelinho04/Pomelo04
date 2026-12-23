-- Sonidos de los eventos. Para cambiar uno, basta con cambiar aquí su número.
-- Los "rbxasset" vienen dentro de Roblox; los demás son de Roblox y de Pro Sound Effects, públicos en su tienda.
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")

local Sounds = {}

local IDS = {
	Rain = { Id = "rbxassetid://9112853422", Volume = 0.3 }, -- Rain Heavy Rainfall Grass Wooden Roof 1
	Wind = { Id = "rbxasset://sounds/action_falling.ogg", Volume = 0.45, Speed = 0.7 },
	Rumble = { Id = "rbxassetid://9112795463", Volume = 0.4 }, -- Hollow Rumble 1
	Warning = { Id = "rbxassetid://9120018695", Volume = 0.35 }, -- Thunder Distant Rumble 2
	Thunder = { Id = "rbxassetid://12222030", Volume = 0.45 }, -- HalloweenThunder
	Explosion = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.4 },
	Launch = { Id = "rbxassetid://9120705982", Volume = 0.3, Speed = 0.8 }, -- Whoosh Explosion 1
	Roar = { Id = "rbxassetid://9114628818", Volume = 0.5, Speed = 0.6 }, -- Goliath Vocal Deep Growling Voice 22
	Fall = { Id = "rbxasset://sounds/action_falling.ogg", Volume = 0.25, Speed = 1.4 },
}
local HEAR = 260 -- más lejos no se oye, ni se crea

local function new(name, parent)
	local info = IDS[name]
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = info.Id
	sound.Volume = info.Volume
	sound.PlaybackSpeed = info.Speed or 1
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 25
	sound.RollOffMaxDistance = HEAR
	sound.Parent = parent
	return sound
end

-- Sonido de fondo, igual en todo el mapa. `level` de 0 (callado) a 1; llamar en cada fotograma.
local loops = {}
function Sounds.loop(name, level)
	local sound = loops[name]
	if level <= 0 then
		if sound then
			sound:Destroy()
			loops[name] = nil
		end
		return
	end
	if not sound then
		sound = new(name, SoundService)
		sound.Looped = true
		sound:Play()
		loops[name] = sound
	end
	sound.Volume = IDS[name].Volume * level
end

-- Un aviso que oye este jugador, esté donde esté.
function Sounds.play(name)
	local sound = new(name, SoundService)
	sound:Play()
	Debris:AddItem(sound, 12)
end

-- Sonido en un punto del mapa, con el tono un poco distinto cada vez.
function Sounds.at(name, position)
	local camera = workspace.CurrentCamera
	if not camera or (camera.CFrame.Position - position).Magnitude > HEAR then
		return
	end
	local spot = Instance.new("Part")
	spot.Size = Vector3.new(1, 1, 1)
	spot.Transparency = 1
	spot.Anchored = true
	spot.CanCollide, spot.CanTouch, spot.CanQuery = false, false, false
	spot.Position = position
	spot.Parent = workspace:FindFirstChild("Clima") or workspace
	local sound = new(name, spot)
	sound.PlaybackSpeed *= 0.85 + math.random() * 0.3
	sound:Play()
	Debris:AddItem(spot, 8)
end

-- Sonido continuo pegado a algo que se mueve; se va con ello.
function Sounds.attach(name, part)
	local sound = new(name, part)
	sound.Looped = true
	sound:Play()
end

return Sounds
