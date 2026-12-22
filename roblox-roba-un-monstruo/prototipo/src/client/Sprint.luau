-- Correr: Shift en ordenador, L3 en mando y un botón en móvil. Cargando no se corre.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Sprint = {}
local toggled = false
local button = nil

local function held()
	return UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
end

function Sprint.start(gui)
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonL3 then
			toggled = not toggled
		end
	end)
	if UserInputService.TouchEnabled then
		button = Instance.new("TextButton")
		button.AnchorPoint = Vector2.new(1, 1)
		button.Position = UDim2.new(1, -110, 1, -24)
		button.Size = UDim2.fromOffset(74, 74)
		button.Font = Enum.Font.GothamBold
		button.Text = "Correr"
		button.TextSize = 16
		button.TextColor3 = Color3.new(1, 1, 1)
		button.BackgroundTransparency = 0.3
		button.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = button
		button.Activated:Connect(function()
			toggled = not toggled
		end)
	end
end

function Sprint.step(carrying, dt)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local running = not carrying and (toggled or held())
	local walk = Config.WalkSpeed + (Players.LocalPlayer:GetAttribute("Speed") or 0) * Config.Upgrades.Speed.Step
	local speed = if carrying
		then walk * Config.CarrySpeedFactor
		elseif running then walk * Config.SprintFactor
		else walk
	if math.abs(humanoid.WalkSpeed - speed) > 0.01 then
		humanoid.WalkSpeed = speed
	end
	if button then
		button.Visible = not carrying
		button.BackgroundColor3 = if toggled then Color3.fromRGB(70, 200, 90) else Color3.fromRGB(30, 30, 40)
	end
	-- La cámara se abre un poco al correr de verdad.
	local camera = workspace.CurrentCamera
	if camera then
		local target = if running and humanoid.MoveDirection.Magnitude > 0.1 then 78 else 70
		camera.FieldOfView += (target - camera.FieldOfView) * math.min(dt * 8, 1)
	end
end

return Sprint
