-- Nubes que cruzan el cielo despacio. En los eventos se oscurecen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shapes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Shapes"))

local Clouds = {}
local COUNT, HALF, SPEED, EDGE = 22, 900, 6, 160
local WHITE, STORM = Color3.fromRGB(255, 255, 255), Color3.fromRGB(84, 90, 104)
-- Bultos de cada nube: { x, y, z, ancho, alto, fondo }
local PUFFS = { { 0, 0, 0, 62, 20, 38 }, { -26, 2, 4, 38, 17, 30 }, { 27, 1, -3, 42, 18, 30 }, { -8, 9, 2, 34, 22, 28 }, { 14, 7, -4, 28, 17, 24 } }
local clouds = {}
local shownDark = -1

function Clouds.start()
	local folder = Instance.new("Folder")
	folder.Name = "Nubes"
	folder.Parent = workspace
	local random = Random.new(7) -- las mismas nubes para todos
	for i = 1, COUNT do
		local size = 0.8 + random:NextNumber() * 0.9
		local cloud = {
			x = random:NextNumber() * HALF * 2,
			y = 165 + random:NextNumber() * 60,
			z = -HALF + (i - random:NextNumber()) / COUNT * HALF * 2,
			parts = {},
			clear = -1,
		}
		local flip = if random:NextNumber() < 0.5 then -1 else 1
		for n, puff in PUFFS do
			local part = Shapes.make({ k = "ball", s = { puff[4] * size, puff[5] * size, puff[6] * size }, p = { 0, 0, 0 }, c = "#FFFFFF", shadow = false })
			part.Parent = folder
			cloud.parts[n] = { part = part, offset = Vector3.new(puff[1] * flip, puff[2], puff[3]) * size }
		end
		clouds[i] = cloud
	end
end

-- `dark` de 0 (blancas) a 1 (de tormenta).
function Clouds.step(now, dark)
	local parts, frames = {}, {}
	local recolor = math.abs(dark - shownDark) > 0.01
	if recolor then
		shownDark = dark
	end
	local color = WHITE:Lerp(STORM, dark)
	for _, cloud in clouds do
		local x = (cloud.x + now * SPEED) % (HALF * 2) - HALF
		-- Aparecen y se van deshaciéndose, no de golpe.
		local clear = math.floor((1 - math.clamp((HALF - math.abs(x)) / EDGE, 0, 1)) * 20) / 20
		for _, puff in cloud.parts do
			table.insert(parts, puff.part)
			table.insert(frames, CFrame.new(Vector3.new(x, cloud.y, cloud.z) + puff.offset))
			if recolor then
				puff.part.Color = color
			end
			if clear ~= cloud.clear then
				puff.part.Transparency = clear
			end
		end
		cloud.clear = clear
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

return Clouds
