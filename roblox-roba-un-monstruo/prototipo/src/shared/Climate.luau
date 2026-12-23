--!strict
-- Eventos climáticos: datos que usan el servidor y el cliente.
export type Kind = { Label: string, Icon: string, Color: string, Time: number, Tip: string, Dark: number }

export type Strike = { Every: number, Warn: number, Radius: number, Near: number, Chance: number, Linger: number, Text: string, Color: string? }

local Climate = {}

-- Dark: cuánto se oscurece el cielo, de 0 a 1.
Climate.Kinds = {
	Lluvia = { Label = "Lluvia", Icon = "🌧️", Color = "#6FB7FF", Time = 60, Tip = "Tranquilo, solo moja", Dark = 0.45 },
	Tormenta = { Label = "Tormenta eléctrica", Icon = "⛈️", Color = "#FFE53B", Time = 60, Tip = "¡Sal de los círculos o ve a tu base!", Dark = 0.8 },
	Meteoritos = { Label = "Lluvia de meteoritos", Icon = "☄️", Color = "#FF6A13", Time = 60, Tip = "¡Sal de los círculos o ve a tu base!", Dark = 0.55 },
	Huracan = { Label = "Huracán", Icon = "🌪️", Color = "#C9D3E6", Time = 60, Tip = "¡Te arrastra y caen rayos! Ve a tu base", Dark = 0.65 },
	Volcan = { Label = "Erupción volcánica", Icon = "🌋", Color = "#FF4A1C", Time = 60, Tip = "¡Llueve lava en todo el mapa! No pises los charcos", Dark = 0.6 },
} :: { [string]: Kind }
Climate.Order = { "Lluvia", "Tormenta", "Meteoritos", "Huracan", "Volcan" }

-- Rayos, meteoritos, bombas de lava y pisotones del jefe (que no es un evento: lo lanza Boss). Every: segundos entre caídas. Warn: aviso en el suelo.
-- Chance: con qué frecuencia caen cerca (Near) de un jugador. Linger: segundos que quema el charco que dejan.
Climate.Strikes = {
	Tormenta = { Every = 0.6, Warn = 1.6, Radius = 6, Near = 14, Chance = 0.45, Linger = 0, Text = "⚡ Te ha caído un rayo" },
	Meteoritos = { Every = 0.45, Warn = 2.2, Radius = 8, Near = 18, Chance = 0.5, Linger = 0, Text = "☄️ Te ha aplastado un meteorito" },
	Huracan = { Every = 1.2, Warn = 1.6, Radius = 6, Near = 14, Chance = 0.4, Linger = 0, Text = "⚡ Te ha caído un rayo", Color = "#FFE53B" },
	Volcan = { Every = 0.14, Warn = 2.8, Radius = 7, Near = 16, Chance = 0.13, Linger = 7, Text = "🌋 Te ha quemado la lava" },
	Jefe = { Every = 0, Warn = 1.6, Radius = 11, Near = 0, Chance = 0, Linger = 0, Text = "👹 Te ha pisado el jefe", Color = "#C02CFF" },
} :: { [string]: Strike }
Climate.Tornado = { Speed = 16, Kill = 8, Pull = 65, PullSpeed = 24, BaseGap = 50, Text = "🌪️ Te ha tragado el huracán" }

-- Fuerza de 0 a 1: crece durante `fade` segundos y mengua antes del final.
function Climate.strength(now: number, startAt: number, endAt: number, fade: number): number
	return math.clamp(math.min(now - startAt, endAt - now) / fade, 0, 1)
end

-- Hora del reloj (0 a 24) tras `elapsed` segundos: amanece a las 6:30 y anochece a las 17:30.
function Climate.hour(elapsed: number, day: number, night: number): number
	local t = elapsed % (day + night)
	return if t < day then 6.5 + 11 * t / day else (17.5 + 13 * (t - day) / night) % 24
end

-- De 0 (día) a 1 (noche cerrada).
function Climate.darkness(hour: number): number
	local late = if hour < 12 then hour + 24 else hour
	return math.clamp(math.min(late - 17.5, 30.5 - late) / 1.5, 0, 1)
end

-- Las bases, con su entrada y sus cajas, son refugio.
function Climate.isSafe(x: number, z: number, bases: { { number } }, half: number, margin: number): boolean
	for _, base in bases do
		local dx, dz = x - base[1], z - base[2]
		if math.abs(dx) < half + 6 + margin and dz > -half - 6 - margin and dz < half + 20 + margin then
			return true
		end
	end
	return false
end

return Climate
