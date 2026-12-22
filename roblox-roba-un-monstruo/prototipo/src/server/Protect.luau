-- Protecciones contra robos entre jugadores. La base de práctica no usa nada de esto.
-- Regla común: quien ataca a otro jugador pierde su protección. Vengarse no cuenta como atacar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Bases = require(script.Parent.Bases)
local Data = require(script.Parent.Data)
local Remotes = ReplicatedStorage.Remotes

local Protect = {}
local sessions = {} -- [Player] = { losses, shieldUntil }

local function sessionOf(player)
	local session = sessions[player]
	if not session then
		session = { losses = 0, shieldUntil = 0 }
		sessions[player] = session
	end
	return session
end

-- Devuelve el motivo por el que no se puede robar a este jugador y hasta cuándo (0 = sin hora).
local function shieldOf(player)
	if not Data.get(player) then
		return "Cargando", 0
	end
	local now = workspace:GetServerTimeNow()
	local session = sessionOf(player)
	if session.losses >= Config.Protect.MaxLosses then
		return "Ya le han robado bastante", 0
	elseif now < session.shieldUntil then
		return "Recién robado", session.shieldUntil
	end
	return nil, 0
end

local function refresh(base)
	local reason, untilTime = nil, 0
	if base.owner then
		reason, untilTime = shieldOf(base.owner)
		base.label.Text = "Base de " .. base.owner.DisplayName .. (if reason then "\n🛡 " .. reason else "")
	end
	base.floor:SetAttribute("Shield", reason or "")
	base.floor:SetAttribute("ShieldUntil", math.floor(untilTime + 0.5))
end

local function setRevenge(monster, player, untilTime)
	monster.revengeUntil = untilTime
	monster.revengeFor = if player then player.UserId else nil
	monster.part:SetAttribute("RevengeFor", monster.revengeFor)
end

-- ¿Este jugador está recuperando algo que le acaban de robar?
function Protect.isRevenge(player, monster)
	return monster.revengeFor == player.UserId and workspace:GetServerTimeNow() < monster.revengeUntil
end

-- nil si se puede robar.
function Protect.blockReason(player, monster)
	local victim = monster.base and monster.base.owner
	if not victim or Protect.isRevenge(player, monster) then
		return nil
	end
	return (shieldOf(victim))
end

-- El jugador empieza a robar a otro sin ser venganza: renuncia a su protección.
function Protect.onAttack(player)
	local session = sessionOf(player)
	local had = shieldOf(player)
	session.losses = 0
	session.shieldUntil = 0
	if had then
		Remotes.Notice:FireClient(player, "Has atacado: pierdes tu protección 🛡", "bad")
		refresh(Bases.of(player))
	end
end

-- El límite se mira otra vez al entregar, por si hubo varios ladrones a la vez.
function Protect.canLose(victim)
	return sessionOf(victim).losses < Config.Protect.MaxLosses
end

-- Robo completado. Recuperar lo tuyo no da venganza al otro: así no hay ida y vuelta sin fin.
function Protect.onStolen(thief, victim, monster, revenge)
	if revenge then
		local session = sessionOf(thief)
		session.losses = math.max(session.losses - 1, 0)
		setRevenge(monster, nil, 0)
	else
		local now = workspace:GetServerTimeNow()
		local session = sessionOf(victim)
		session.losses += 1
		session.shieldUntil = now + Config.Protect.ShieldTime
		setRevenge(monster, victim, now + Config.Protect.RevengeTime)
	end
	refresh(Bases.of(thief))
	refresh(Bases.of(victim))
end

function Protect.forget(player)
	sessions[player] = nil
end

-- Llamar cada segundo.
function Protect.step()
	local now = workspace:GetServerTimeNow()
	for _, base in Bases.list do
		for _, monster in base.monsters do
			if monster.revengeFor and now >= monster.revengeUntil then
				setRevenge(monster, nil, 0)
			end
		end
		refresh(base)
	end
end

return Protect
