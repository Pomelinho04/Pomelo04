--!strict
-- Misiones diarias y semanales. Solo dan experiencia para el pase.
-- Son las mismas para todos y cambian solas: a medianoche (hora UTC) y los lunes.
export type Mission = { Event: string, Goal: number, Xp: number, Icon: string, Text: string }

local Missions = {}
Missions.DAY = 86400
local PER_LIST = 3

-- Event es lo que se cuenta; lo avisa el servidor (Missions.add).
Missions.Daily = {
	{ Event = "Capture", Goal = 8, Xp = 60, Icon = "🥅", Text = "Captura 8 monstruos" },
	{ Event = "Calm", Goal = 20, Xp = 60, Icon = "😌", Text = "Acierta 20 letras al calmarlos" },
	{ Event = "Steal", Goal = 1, Xp = 80, Icon = "🥷", Text = "Roba 1 monstruo a otro jugador" },
	{ Event = "Survive", Goal = 2, Xp = 70, Icon = "🌪️", Text = "Supera 2 eventos sin morir" },
	{ Event = "Boost", Goal = 1, Xp = 60, Icon = "⬆️", Text = "Mejora 1 monstruo" },
	{ Event = "Boss", Goal = 1, Xp = 90, Icon = "👹", Text = "Ayuda a vencer a 1 jefe" },
	{ Event = "Uncommon", Goal = 5, Xp = 70, Icon = "💠", Text = "Captura 5 poco comunes o mejores" },
	{ Event = "Sell", Goal = 4, Xp = 50, Icon = "💰", Text = "Vende 4 monstruos" },
} :: { Mission }
Missions.Weekly = {
	{ Event = "Capture", Goal = 60, Xp = 300, Icon = "🥅", Text = "Captura 60 monstruos" },
	{ Event = "Boss", Goal = 5, Xp = 400, Icon = "👹", Text = "Ayuda a vencer a 5 jefes" },
	{ Event = "Rebirth", Goal = 1, Xp = 350, Icon = "♻️", Text = "Renace 1 vez" },
	{ Event = "Steal", Goal = 5, Xp = 350, Icon = "🥷", Text = "Roba 5 monstruos a otros jugadores" },
	{ Event = "Calm", Goal = 150, Xp = 300, Icon = "😌", Text = "Acierta 150 letras al calmarlos" },
	{ Event = "Survive", Goal = 12, Xp = 350, Icon = "🌪️", Text = "Supera 12 eventos sin morir" },
	{ Event = "Boost", Goal = 8, Xp = 300, Icon = "⬆️", Text = "Mejora monstruos 8 veces" },
} :: { Mission }

-- Número del día y de la semana (empieza en lunes) para una hora Unix.
function Missions.period(time: number): (number, number)
	local day = math.floor(time / Missions.DAY)
	return day, math.floor((day + 3) / 7)
end

-- Segundos que quedan de día y de semana.
function Missions.left(time: number): (number, number)
	local day, week = Missions.period(time)
	return (day + 1) * Missions.DAY - time, ((week + 1) * 7 - 3) * Missions.DAY - time
end

-- Las tres que tocan. Dos periodos seguidos no repiten ninguna.
function Missions.pick(pool: { Mission }, number: number): { Mission }
	local list = {}
	for i = 0, PER_LIST - 1 do
		table.insert(list, pool[(number * PER_LIST + i) % #pool + 1])
	end
	return list
end

return Missions
