-- Dibuja las clasificaciones en los carteles que hay junto a cada base.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local Ranking = {}
local ROW = 46 -- altura de cada fila, en píxeles del cartel
local MEDALS = { "🥇", "🥈", "🥉" }
local KINDS = {
	Rebirths = {
		Title = "🔄 Más renacimientos",
		show = function(value)
			return tostring(value)
		end,
	},
	Played = {
		Title = "⏱️ Más tiempo jugado",
		show = function(value)
			return if value >= 3600 then value // 3600 .. " h " .. value % 3600 // 60 .. " min" else value // 60 .. " min"
		end,
	},
}

local function add(part)
	local kind = part:GetAttribute("Kind")
	local info = KINDS[kind]
	local gui = Ui.make("SurfaceGui", { Face = Enum.NormalId.Front, CanvasSize = Vector2.new(600, 560), LightInfluence = 0, MaxDistance = 220 }, part)
	Ui.text({ Position = UDim2.fromOffset(20, 12), Size = UDim2.new(1, -40, 0, 56), Text = info.Title, TextColor3 = Ui.GOLD }, 46, gui)
	local rows = {}
	for i = 1, Config.Ranking.Size do
		local y = 80 + (i - 1) * ROW
		local name = Ui.text({ Position = UDim2.fromOffset(24, y), Size = UDim2.fromOffset(360, ROW - 8), TextXAlignment = Enum.TextXAlignment.Left }, 32, gui)
		local value = Ui.text({ Position = UDim2.fromOffset(390, y), Size = UDim2.fromOffset(186, ROW - 8), TextXAlignment = Enum.TextXAlignment.Right }, 32, gui)
		rows[i] = { name = name, value = value }
	end
	local function refresh()
		local list = workspace:GetAttribute("Top" .. kind) or ""
		local entries = if list == "" then {} else string.split(list, ";")
		for i, row in rows do
			local entry = entries[i] and string.split(entries[i], "|")
			local mine = entry ~= nil and entry[1] == player.Name
			row.name.Text = if entry then (MEDALS[i] or i .. ".") .. " " .. entry[1] else ""
			row.value.Text = if entry then info.show(tonumber(entry[2])) else ""
			row.name.TextColor3 = if mine then Ui.GOLD else Ui.WHITE
			row.value.TextColor3 = if mine then Ui.GOLD else Ui.WHITE
		end
		if #entries == 0 then
			rows[1].name.Text = "Todavía no hay nadie"
		end
	end
	workspace:GetAttributeChangedSignal("Top" .. kind):Connect(refresh)
	refresh()
end

function Ranking.start()
	CollectionService:GetInstanceAddedSignal("Ranking"):Connect(add)
	for _, part in CollectionService:GetTagged("Ranking") do
		add(part)
	end
end

return Ranking
