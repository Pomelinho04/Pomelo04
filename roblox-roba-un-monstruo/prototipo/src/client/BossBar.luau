-- El jefe: su dibujo gigante y la barra de vida de arriba, con la distancia y el tiempo que queda.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Economy = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Economy"))
local Looks = require(script.Parent:WaitForChild("Looks"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local BossBar = {}
local boss = nil
local frame, title, note, setHealth, healthText = nil, nil, nil, nil, nil

local function add(root)
	boss = root
	Looks.add(root)
	Sounds.play("Roar")
end

function BossBar.start(gui)
	frame = Ui.frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 88), Size = UDim2.fromOffset(330, 62), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.15, Visible = false }, 12, gui)
	Ui.shrink(frame, 0.8)
	Ui.stroke(frame, Color3.fromRGB(192, 44, 255), 2)
	title = Ui.text({ Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 21) }, 18, frame)
	local back
	setHealth, back = Ui.bar({ Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -24, 0, 15) }, Ui.RED, frame)
	healthText = Ui.text({ Size = UDim2.fromScale(1, 1), ZIndex = 3 }, 13, back)
	note = Ui.text({ Position = UDim2.fromOffset(10, 44), Size = UDim2.new(1, -20, 0, 14), TextColor3 = Ui.MUTED }, 12, frame)
	CollectionService:GetInstanceAddedSignal("Jefe"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("Jefe"):Connect(function(root)
		Looks.remove(root)
		if boss == root then
			boss = nil
		end
	end)
	for _, root in CollectionService:GetTagged("Jefe") do
		add(root)
	end
end

function BossBar.step()
	frame.Visible = boss ~= nil
	if not boss then
		return
	end
	-- Si coincide con un evento, debajo de su cartel.
	frame.Position = UDim2.new(0.5, 0, 0, if (workspace:GetAttribute("Weather") or "") ~= "" then 140 else 88)
	local health, full = boss:GetAttribute("Health"), boss:GetAttribute("MaxHealth")
	setHealth(health / full)
	healthText.Text = Economy.format(health) .. " / " .. Economy.format(full)
	title.Text = "👹 " .. boss:GetAttribute("Title")
	local left = math.max(math.ceil(boss:GetAttribute("EndsAt") - workspace:GetServerTimeNow()), 0)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local where = ""
	if root then
		-- Una flecha según hacia dónde mira la cámara
		local offset = workspace.CurrentCamera.CFrame:VectorToObjectSpace(boss.Position - root.Position)
		local arrows = { "⬆️", "↗️", "➡️", "↘️", "⬇️", "↙️", "⬅️", "↖️" }
		local turn = math.round(math.atan2(offset.X, -offset.Z) / (math.pi / 4)) % 8
		where = arrows[turn + 1] .. " " .. math.floor(Vector3.new(offset.X, 0, offset.Z).Magnitude) .. " m · "
	end
	note.Text = where .. "Pégale con el bate · Se va en " .. string.format("%d:%02d", left // 60, left % 60)
end

return BossBar
