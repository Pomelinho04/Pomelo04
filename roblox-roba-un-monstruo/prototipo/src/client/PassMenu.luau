-- Ventana del pase de batalla.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Missions = require(Shared:WaitForChild("Missions"))
local Prizes = require(Shared:WaitForChild("Prizes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local make = Ui.make
local player = Players.LocalPlayer

local PassMenu = {}
local WIDTH = 104 -- de cada nivel

local function countdown(seconds)
	local hours = math.floor(seconds / 3600)
	return if hours >= 24 then hours // 24 .. " d " .. hours % 24 .. " h" else hours .. " h " .. math.floor(seconds / 60) % 60 .. " min"
end

-- Las seis misiones, en dos columnas, y cuántas van hechas en la pestaña.
function PassMenu.missions(parent, tab)
	local left = Enum.TextXAlignment.Left
	local columns = {}
	for number, info in { { "☀️ Diarias", Missions.Daily }, { "📅 Semanales", Missions.Weekly } } do
		local column = make("Frame", { Position = UDim2.new((number - 1) * 0.5, 4, 0, 0), Size = UDim2.new(0.5, -8, 1, 0), BackgroundTransparency = 1, ZIndex = 4 }, parent)
		Ui.text({ Size = UDim2.new(0.5, 0, 0, 22), TextXAlignment = left, Text = info[1], ZIndex = 5 }, 17, column)
		local timer = Ui.text({ Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Ui.MUTED, ZIndex = 5 }, 13, column)
		local rows = {}
		for i = 1, 3 do
			local row = Ui.frame({ Position = UDim2.new(0, 0, (i - 1) / 3, 26 - (i - 1) * 8), Size = UDim2.new(1, 0, 1 / 3, -16), ZIndex = 5 }, 10, column)
			rows[i] = {
				edge = Ui.stroke(row, Ui.SOFT, 2),
				icon = Ui.text({ Position = UDim2.fromOffset(6, 0), Size = UDim2.new(0, 38, 1, 0), ZIndex = 6 }, 30, row),
				text = Ui.text({ Position = UDim2.new(0, 50, 0.08, 0), Size = UDim2.new(1, -58, 0.36, 0), TextXAlignment = left, ZIndex = 6 }, 15, row),
				note = Ui.text({ Position = UDim2.new(0, 50, 0.46, 0), Size = UDim2.new(1, -58, 0.26, 0), TextXAlignment = left, ZIndex = 6 }, 13, row),
				bar = Ui.bar({ Position = UDim2.new(0, 50, 0.78, 0), Size = UDim2.new(1, -60, 0.12, 0), ZIndex = 6 }, Ui.PURPLE, row),
			}
		end
		columns[number] = { rows = rows, timer = timer, pool = info[2] }
	end
	local function refresh()
		local saved = string.split(player:GetAttribute("Missions") or "0;0;0,0,0;0,0,0", ";")
		local done = 0
		for number, column in columns do
			local progress = string.split(saved[number + 2], ",")
			for i, mission in Missions.pick(column.pool, tonumber(saved[number]) or 0) do
				local row, have = column.rows[i], tonumber(progress[i]) or 0
				local full = have >= mission.Goal
				done += if full then 1 else 0
				row.icon.Text = mission.Icon
				row.text.Text = mission.Text
				row.note.Text = if full then "✔ Hecha · +" .. mission.Xp .. " XP" else have .. " / " .. mission.Goal .. "  ·  +" .. mission.Xp .. " XP"
				row.note.TextColor3 = if full then Ui.GREEN else Ui.GOLD
				row.edge.Color = if full then Ui.GREEN else Ui.SOFT
				row.bar(have / mission.Goal)
			end
		end
		tab.Text = "📜 Misiones " .. done .. "/6"
	end
	player:GetAttributeChangedSignal("Missions"):Connect(refresh)
	refresh()
	task.spawn(function()
		while true do
			local day, week = Missions.left(workspace:GetServerTimeNow())
			columns[1].timer.Text = "Cambian en " .. countdown(day)
			columns[2].timer.Text = "Cambian en " .. countdown(week)
			task.wait(20)
		end
	end)
end

function PassMenu.start(gui)
	local panel, toggle = Ui.window(gui, "🎟️ Pase de batalla")
	local left = Enum.TextXAlignment.Left
	local levelText = Ui.text({ Position = UDim2.fromOffset(18, 44), Size = UDim2.new(0.5, 0, 0, 20), TextXAlignment = left, ZIndex = 4 }, 16, panel)
	local setLevel = Ui.bar({ Position = UDim2.fromOffset(18, 68), Size = UDim2.new(1, -36, 0, 12), ZIndex = 4 }, Ui.PURPLE, panel)

	-- Dos pestañas: premios y misiones
	local rewards = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4 }, panel)
	local tasks = make("Frame", { Position = UDim2.fromOffset(12, 86), Size = UDim2.new(1, -24, 1, -94), BackgroundTransparency = 1, ZIndex = 4, Visible = false }, panel)
	local tabs = make("Frame", { Position = UDim2.new(0.43, 0, 0, 10), Size = UDim2.new(0.57, -58, 0, 34), BackgroundTransparency = 1, ZIndex = 4 }, panel)
	local rewardsTab = Ui.button({ Size = UDim2.new(0.5, -4, 1, 0), Text = "🎁 Premios", ZIndex = 5 }, 10, 15, tabs)
	local tasksTab = Ui.button({ Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, -4, 1, 0), ZIndex = 5 }, 10, 15, tabs)
	local function show(missions)
		rewards.Visible, tasks.Visible = not missions, missions
		rewardsTab.BackgroundColor3 = if missions then Ui.SOFT else Ui.PURPLE
		tasksTab.BackgroundColor3 = if missions then Ui.PURPLE else Ui.SOFT
	end
	rewardsTab.Activated:Connect(function()
		show(false)
	end)
	tasksTab.Activated:Connect(function()
		show(true)
	end)
	show(false)
	PassMenu.missions(tasks, tasksTab)

	-- Etiquetas fijas a la izquierda; los niveles se deslizan
	local area = make("Frame", { Position = UDim2.fromOffset(12, 88), Size = UDim2.new(1, -24, 1, -148), BackgroundTransparency = 1, ZIndex = 4 }, rewards)
	Ui.text({ Size = UDim2.new(0, 74, 0.43, 0), Text = "GRATIS", ZIndex = 5 }, 14, area)
	Ui.text({ Position = UDim2.fromScale(0, 0.55), Size = UDim2.new(0, 74, 0.4, 0), Text = "👑\nPREMIUM", TextColor3 = Ui.GOLD, ZIndex = 5 }, 14, area)
	local scroll = make("ScrollingFrame", {
		Position = UDim2.fromOffset(80, 0),
		Size = UDim2.new(1, -80, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.fromOffset(#Prizes.Pass * (WIDTH + 8), 0),
		ZIndex = 4,
	}, area)

	local cells = {}
	local function cell(index, prize, paid)
		local frame = Ui.frame({
			Position = UDim2.new(0, (index - 1) * (WIDTH + 8) + 3, if paid then 0.55 else 0, 3),
			Size = UDim2.new(0, WIDTH, 0.41, -6),
			ZIndex = 5,
		}, 10, scroll)
		local color = if paid then Ui.GOLD else Ui.SOFT
		local picture = nil
		if prize.Coins then
			Ui.text({ Position = UDim2.fromScale(0.05, 0.1), Size = UDim2.fromScale(0.9, 0.38), Text = "💰", ZIndex = 6 }, 44, frame)
			Ui.text({ Position = UDim2.fromScale(0.05, 0.56), Size = UDim2.fromScale(0.9, 0.2), Text = Economy.format(prize.Coins), TextColor3 = Ui.GOLD, ZIndex = 6 }, 17, frame)
		else
			local kind = if prize.Bat then "Bat" else "Aura"
			local id = prize.Bat or prize.Aura
			picture = Ui.picture({ Position = UDim2.fromScale(0.04, 0.03), Size = UDim2.fromScale(0.92, 0.56), ZIndex = 6 }, frame)
			picture.set(kind, id, true)
			Ui.text({ Position = UDim2.fromScale(0.04, 0.6), Size = UDim2.fromScale(0.92, 0.17), Text = Ui.item(kind, id).Name, TextColor3 = Ui.itemColor(kind, id), ZIndex = 6 }, 13, frame)
		end
		local note = Ui.text({ Position = UDim2.fromScale(0.05, 0.79), Size = UDim2.fromScale(0.9, 0.17), ZIndex = 6 }, 13, frame)
		table.insert(cells, { frame = frame, note = note, edge = Ui.stroke(frame, color, 2), index = index, paid = paid, color = color })
	end
	local badges = {}
	Ui.frame({ Position = UDim2.new(0, 0, 0.48, -2), Size = UDim2.new(0, #Prizes.Pass * (WIDTH + 8), 0, 4), BackgroundColor3 = Ui.SOFT, ZIndex = 5 }, nil, scroll)
	for index, level in Prizes.Pass do
		cell(index, level.Free, false)
		cell(index, level.Paid, true)
		local badge = Ui.frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, (index - 1) * (WIDTH + 8) + 3 + WIDTH / 2, 0.48, 0), Size = UDim2.fromOffset(28, 24), ZIndex = 6 }, 8, scroll)
		Ui.text({ Size = UDim2.fromScale(1, 1), Text = tostring(index), ZIndex = 7 }, 15, badge)
		badges[index] = badge
	end

	local buy = Ui.button({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(0.7, 0, 0, 42), TextColor3 = Ui.DARK, BackgroundColor3 = Ui.GOLD, ZIndex = 4 }, 11, 18, rewards)
	local price = Config.Pass.Price
	local function refresh()
		local level, have, need = Prizes.level(player:GetAttribute("PassXp") or 0, Config.Pass.XpStep)
		local premium = player:GetAttribute("PassOwned") == true
		local full = level >= #Prizes.Pass
		levelText.Text = if full then "¡Pase completado!" else "Nivel " .. level .. "  ·  " .. have .. " / " .. need .. " XP"
		setLevel(if full then 1 else have / need)
		for _, item in cells do
			local reached = item.index <= level
			local got = reached and (premium or not item.paid)
			item.note.Text = if got then "✔ Conseguido" elseif item.paid and not premium then "🔒 Premium" else "Nivel " .. item.index
			item.note.TextColor3 = if got then Ui.GREEN else Ui.MUTED
			item.edge.Color = if got then Ui.GREEN else item.color
			item.frame.BackgroundColor3 = if got then Color3.fromRGB(36, 66, 56) else Ui.PANEL
		end
		for index, badge in badges do
			badge.BackgroundColor3 = if index <= level then Ui.PURPLE else Ui.SOFT
		end
		local sale = Ui.forSale(Config.Pass.GamePassId)
		buy.Text = if premium then "👑 Premium activo" elseif not sale then "👑 Premium: próximamente" else "👑 Desbloquear premium por " .. price .. " Robux"
		buy.BackgroundColor3 = if premium or not sale then Color3.fromRGB(150, 130, 70) else Ui.GOLD
	end
	buy.Activated:Connect(function()
		Remotes.BuyPass:FireServer()
	end)
	player:GetAttributeChangedSignal("PassXp"):Connect(refresh)
	player:GetAttributeChangedSignal("PassOwned"):Connect(refresh)
	refresh()

	-- El precio que cobra Roblox manda sobre el de Config.
	if Config.Pass.GamePassId ~= 0 then
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfoAsync(Config.Pass.GamePassId, Enum.InfoType.GamePass)
			end)
			if ok and info.PriceInRobux then
				price = info.PriceInRobux
				refresh()
			end
		end)
	end
	return toggle
end

return PassMenu
