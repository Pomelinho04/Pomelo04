-- Ventana del pase de batalla.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Prizes = require(Shared:WaitForChild("Prizes"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local make = Ui.make
local player = Players.LocalPlayer

local PassMenu = {}
local WIDTH = 104 -- de cada nivel

function PassMenu.start(gui)
	local panel, toggle = Ui.window(gui, "🎟️ Pase de batalla")
	local left = Enum.TextXAlignment.Left
	local levelText = Ui.text({ Position = UDim2.fromOffset(18, 44), Size = UDim2.new(0.5, 0, 0, 20), TextXAlignment = left, ZIndex = 4 }, 16, panel)
	local xp = Config.Pass.Xp
	Ui.text({
		Position = UDim2.new(0.5, 0, 0, 45),
		Size = UDim2.new(0.5, -18, 0, 17),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Ui.MUTED,
		Text = "Captura +" .. xp.Capture .. " o más · Roba a otro +" .. xp.Steal .. " · Renace +" .. xp.Rebirth,
		ZIndex = 4,
	}, 13, panel)
	local setLevel = Ui.bar({ Position = UDim2.fromOffset(18, 68), Size = UDim2.new(1, -36, 0, 12), ZIndex = 4 }, Ui.PURPLE, panel)

	-- Etiquetas fijas a la izquierda; los niveles se deslizan
	local area = make("Frame", { Position = UDim2.fromOffset(12, 88), Size = UDim2.new(1, -24, 1, -148), BackgroundTransparency = 1, ZIndex = 4 }, panel)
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

	local buy = Ui.button({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(0.7, 0, 0, 42), TextColor3 = Ui.DARK, BackgroundColor3 = Ui.GOLD, ZIndex = 4 }, 11, 18, panel)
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
		buy.Text = if premium then "👑 Premium activo" else "👑 Desbloquear premium por " .. price .. " Robux"
		buy.BackgroundColor3 = if premium then Color3.fromRGB(150, 130, 70) else Ui.GOLD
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
