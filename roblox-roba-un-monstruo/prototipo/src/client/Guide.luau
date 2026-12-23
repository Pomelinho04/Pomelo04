-- Primeros pasos: un cartel y una línea hasta donde hay que ir. Solo para quien no ha capturado nunca.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local Guide = {}
local TIPS = {
	"¡Muy bien! Tus monstruos te dan monedas ellos solos 💰",
	"Pisa las placas de tu base para comprar redes, huecos y velocidad",
	"Puedes robar monstruos de otras bases… ¡y ellos los tuyos! 🔒",
	"Con el bate le quitas el monstruo a quien lo lleve 🏏",
}
local TIP_TIME = 7

local stage = "wait" -- wait, learn, tips, done
local frame, label, marker, beam = nil, nil, nil, nil
local tipsAt = 0
local nextLook = 0

function Guide.start(gui)
	frame = Ui.frame({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -76), Size = UDim2.fromOffset(330, 46), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.1, Visible = false }, 12, gui)
	Ui.shrink(frame, 0.85)
	Ui.stroke(frame, Ui.GOLD, 2)
	label = Ui.text({ Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 1, -10) }, 16, frame)
end

local function finish()
	stage = "done"
	frame.Visible = false
end

local function clearLine()
	if marker then
		marker:Destroy()
		beam:Destroy()
		marker, beam = nil, nil
	end
end

-- Dónde hay que ir: al monstruo libre más cercano del bosque o, si llevas uno, a tu base.
local function target(root, carrying)
	if carrying then
		for _, floor in CollectionService:GetTagged("Base") do
			if floor:GetAttribute("OwnerId") == player.UserId then
				return floor.Position
			end
		end
		return nil
	end
	local best, distance = nil, math.huge
	for _, part in CollectionService:GetTagged("Monstruo") do
		if part:GetAttribute("OwnerId") == 0 and part:GetAttribute("Zone") == 1 and part:GetAttribute("State") == "Home" then
			local gap = (part.Position - root.Position).Magnitude
			if gap < distance then
				best, distance = part.Position, gap
			end
		end
	end
	return best
end

local function draw(root, position)
	if marker and beam.Parent ~= root then
		clearLine() -- ha reaparecido
	end
	if not marker then
		marker = Ui.make("Part", { Name = "Guia", Size = Vector3.new(1, 1, 1), Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false }, workspace)
		local from = Ui.make("Attachment", { Name = "Guia" }, root)
		local to = Ui.make("Attachment", {}, marker)
		beam = Ui.make("Beam", { Attachment0 = from, Attachment1 = to, Width0 = 0.8, Width1 = 0.8, FaceCamera = true, LightInfluence = 0, Color = ColorSequence.new(Ui.GOLD), Transparency = NumberSequence.new(0.35) }, root)
	end
	marker.Position = position
end

function Guide.step(carrying)
	if stage == "done" then
		return
	end
	local now = os.clock()
	if stage == "tips" then
		local number = math.floor((now - tipsAt) / TIP_TIME) + 1
		if number > #TIPS then
			finish()
		else
			label.Text = TIPS[number]
		end
		return
	end
	if now < nextLook then
		return
	end
	nextLook = now + 0.2
	local index = player:GetAttribute("Index")
	if player:GetAttribute("Coins") == nil or index == nil then
		return -- todavía cargando la partida
	end
	if index ~= "" or (player:GetAttribute("Rebirths") or 0) > 0 then
		clearLine()
		if stage == "learn" then
			stage, tipsAt = "tips", now
		else
			finish() -- ya sabía jugar
		end
		return
	end
	stage = "learn"
	frame.Visible = true
	label.Text = if carrying then "2 · ¡Corre a tu base! Pulsa la letra que salga para calmarlo" else "1 · Sigue la línea hasta un monstruo y mantén el botón para capturarlo"
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local position = root and target(root, carrying)
	if position then
		draw(root, position)
	else
		clearLine()
	end
end

return Guide
