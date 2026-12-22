-- Modo PvP de cada jugador y quién está tumbado.
-- El cliente lee los atributos Pvp y PvpAt (hora del servidor desde la que se puede cambiar).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = ReplicatedStorage.Remotes

local Pvp = {}
local downUntil = {} -- [Player] = cuándo se levanta
local shieldUntil = {} -- [Player] = hasta cuándo no recibe daño tras aparecer

local function isOn(player)
	return player:GetAttribute("Pvp") == true
end

-- La cuenta para cambiar de modo empieza otra vez: al cambiar y con cada golpe de una pelea.
local function restart(player)
	player:SetAttribute("PvpAt", workspace:GetServerTimeNow() + Config.Pvp.Switch)
end

-- Espadas sobre la cabeza, para que todos sepan quién pelea.
local function mark(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local old = root:FindFirstChild("MarcaPvp")
	if old then
		old:Destroy()
	end
	if isOn(player) then
		local gui = Instance.new("BillboardGui")
		gui.Name = "MarcaPvp"
		gui.Size = UDim2.fromScale(2, 2)
		gui.StudsOffset = Vector3.new(0, 4.6, 0)
		gui.MaxDistance = 120
		gui.Parent = root
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Text = "⚔️"
		label.Parent = gui
	end
end

function Pvp.request(player, on)
	if type(on) ~= "boolean" or on == isOn(player) or workspace:GetServerTimeNow() < (player:GetAttribute("PvpAt") or 0) then
		return
	end
	player:SetAttribute("Pvp", on)
	restart(player)
	mark(player)
end

-- Al aparecer: sin tumbar, y con un escudo para que no le esperen en la puerta.
function Pvp.onCharacter(player)
	downUntil[player] = nil
	shieldUntil[player] = os.clock() + Config.Pvp.Shield
	mark(player)
end

function Pvp.areFighting(a, b)
	return isOn(a) and isOn(b)
end

function Pvp.isDown(player)
	return os.clock() < (downUntil[player] or 0)
end

-- Con las manos vacías. A quien lleva un monstruo siempre se le puede dar.
function Pvp.canHit(player, target)
	local now = os.clock()
	if Pvp.areFighting(player, target) then
		return now >= (shieldUntil[target] or 0)
	end
	return now >= (downUntil[target] or -math.huge) + Config.Bat.Grace
end

function Pvp.knockDown(player)
	downUntil[player] = os.clock() + Config.Bat.Stun
end

function Pvp.wound(player, target)
	restart(player)
	restart(target)
	shieldUntil[player] = nil -- quien ataca pierde su escudo
	if os.clock() < (shieldUntil[target] or 0) then
		return
	end
	local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
	humanoid.Health = math.max(humanoid.Health - Config.Pvp.Damage, 0)
	if humanoid.Health <= 0 then
		Remotes.Notice:FireClient(player, "⚔️ Has derrotado a " .. target.DisplayName, "good")
		Remotes.Notice:FireClient(target, "⚔️ Te ha derrotado " .. player.DisplayName, "bad")
	end
end

function Pvp.forget(player)
	downUntil[player] = nil
	shieldUntil[player] = nil
end

return Pvp
