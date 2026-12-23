-- Botón del modo PvP. Quién puede dañar a quién lo decide el servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer

local PvpButton = {}
local RED = Color3.fromRGB(200, 45, 45)
local button, title, note, edge = nil, nil, nil, nil

function PvpButton.start(gui)
	button = Ui.button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.45, 0), Size = UDim2.fromOffset(150, 52), BackgroundTransparency = 0.12 }, 12, 18, gui)
	Ui.shrink(button, 0.78)
	edge = Ui.stroke(button, Ui.SOFT, 2)
	title = Ui.text({ Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 0, 22) }, 17, button)
	note = Ui.text({ Position = UDim2.fromOffset(8, 29), Size = UDim2.new(1, -16, 0, 16), TextColor3 = Ui.MUTED }, 12, button)
	button.Activated:Connect(function()
		Remotes.SetPvp:FireServer(player:GetAttribute("Pvp") ~= true)
	end)
	return button
end

function PvpButton.step()
	local on = player:GetAttribute("Pvp") == true
	local left = math.max(math.ceil((player:GetAttribute("PvpAt") or 0) - workspace:GetServerTimeNow()), 0)
	local text = if left > 0 then "Cambiar en " .. left .. " s" elseif on then "Toca para quitarlo" else "Toca para activarlo"
	title.Text = if on then "⚔️ PvP: SÍ" else "🕊️ PvP: NO"
	note.Text = text
	button.BackgroundColor3 = if on then RED else Ui.DARK
	edge.Color = if on then Ui.GOLD else Ui.SOFT
end

return PvpButton
