-- Música de fondo: canciones seguidas en orden al azar, y otra para el jefe. Baja cuando hay un evento.
-- Son de APM Music, del catálogo que Roblox tiene licenciado para usar en sus juegos.
-- Para cambiar una: Studio > Caja de herramientas > Audio, copiar su número y ponerlo aquí.
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Ui = require(script.Parent:WaitForChild("Ui"))
local player = Players.LocalPlayer

local Music = {}

local SONGS = {
	"rbxassetid://1837879082", -- Paradise Falls
	"rbxassetid://1837768517", -- Bossa Me (a)
	"rbxassetid://1848354536", -- Relaxed Scene
	"rbxassetid://1841647093", -- Life in an Elevator
	"rbxassetid://9047105533", -- No Smoking
}
local BOSS_SONG = "rbxassetid://9048375035" -- All-Dropping 8-Bit Beats
local VOLUME = 0.3
local PATIENCE = 15 -- si una canción no carga en estos segundos, pasa a la siguiente

local on = true
local current = 0
local startedAt = 0
local main, boss = nil, nil

local function nextSong()
	current = current % #SONGS + 1
	startedAt = os.clock()
	main.SoundId = SONGS[current]
	main:Play()
end

-- `beside`: botón a cuya izquierda se pone el de la música.
function Music.start(beside)
	for i = #SONGS, 2, -1 do
		local j = math.random(1, i)
		SONGS[i], SONGS[j] = SONGS[j], SONGS[i]
	end
	main = Ui.make("Sound", { Name = "Music", Volume = 0 }, SoundService)
	boss = Ui.make("Sound", { Name = "BossMusic", Volume = 0, Looped = true, SoundId = BOSS_SONG }, SoundService)
	main.Ended:Connect(nextSong)
	nextSong()

	local button = Ui.button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -8, 0.5, 0), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Ui.DARK, BackgroundTransparency = 0.12, Text = "🔊" }, 12, 22, beside)
	Ui.stroke(button, Ui.SOFT, 2)
	button.Activated:Connect(function()
		on = not on
		button.Text = if on then "🔊" else "🔇"
		player:SetAttribute("MusicOff", not on)
	end)
end

local function fade(sound, goal, dt)
	sound.Volume += (goal - sound.Volume) * math.min(dt * 1.5, 1)
end

function Music.step(dt)
	local fight = workspace:FindFirstChild("Jefe") ~= nil
	local storm = (workspace:GetAttribute("Weather") or "") ~= ""
	local volume = if not on then 0 elseif storm then VOLUME * 0.4 else VOLUME
	-- Si la del jefe no carga, sigue la normal.
	fight = fight and boss.IsLoaded
	fade(main, if fight then 0 else volume, dt)
	fade(boss, if fight then volume else 0, dt)
	if fight and not boss.IsPlaying then
		boss:Play()
	elseif not fight and boss.IsPlaying and boss.Volume < 0.01 then
		boss:Stop()
	end
	if not main.IsLoaded and os.clock() - startedAt > PATIENCE then
		nextSong()
	end
end

return Music
