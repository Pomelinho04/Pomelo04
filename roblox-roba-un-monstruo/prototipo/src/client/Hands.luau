-- Brazos en alto de quien carga un monstruo. Cada cliente lo dibuja para todos los jugadores.
-- Hay que llamarlo en PreSimulation: después de las animaciones, para que no lo pisen.
local Players = game:GetService("Players")

local Hands = {}
local UP = math.rad(172)
local joints = setmetatable({}, { __mode = "k" }) -- [personaje] = lista de articulaciones

-- Nombre de cada articulación y su giro: cuerpos R15 y R6.
local POSES = {
	LeftShoulder = CFrame.Angles(UP, 0, 0),
	RightShoulder = CFrame.Angles(UP, 0, 0),
	LeftElbow = CFrame.new(),
	RightElbow = CFrame.new(),
	["Left Shoulder"] = CFrame.Angles(0, 0, -UP),
	["Right Shoulder"] = CFrame.Angles(0, 0, UP),
}

local function find(character)
	local list = {}
	for _, object in character:GetDescendants() do
		local pose = POSES[object.Name]
		if pose and (object:IsA("Motor6D") or object:IsA("AnimationConstraint")) then
			table.insert(list, { joint = object, pose = pose })
		end
	end
	return list
end

function Hands.step()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			if character:GetAttribute("Carrying") then
				joints[character] = joints[character] or find(character)
				for _, entry in joints[character] do
					entry.joint.Transform = entry.pose
				end
			else
				joints[character] = nil -- la animación normal recoloca los brazos sola
			end
		end
	end
end

return Hands
