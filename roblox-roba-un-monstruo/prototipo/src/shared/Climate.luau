--!strict
-- Eventos climáticos: datos que usan el servidor y el cliente.
export type Kind = { Label: string, Icon: string, Color: string, Time: number, Tip: string, Dark: number }

local Climate = {}

-- Dark: cuánto se oscurece el cielo, de 0 a 1.
Climate.Kinds = {
	Lluvia = { Label = "Lluvia", Icon = "🌧️", Color = "#6FB7FF", Time = 60, Tip = "Tranquilo, solo moja", Dark = 0.45 },
	Tormenta = { Label = "Tormenta eléctrica", Icon = "⛈️", Color = "#FFE53B", Time = 45, Tip = "¡Sal de los círculos o ve a tu base!", Dark = 0.8 },
	Meteoritos = { Label = "Lluvia de meteoritos", Icon = "☄️", Color = "#FF6A13", Time = 45, Tip = "¡Sal de los círculos o ve a tu base!", Dark = 0.55 },
	Huracan = { Label = "Huracán", Icon = "🌪️", Color = "#C9D3E6", Time = 50, Tip = "¡Te arrastra! Aléjate o ve a tu base", Dark = 0.65 },
} :: { [string]: Kind }
Climate.Order = { "Lluvia", "Tormenta", "Meteoritos", "Huracan" }

-- Rayos y meteoritos. Every: segundos entre caídas. Warn: aviso en el suelo. Near: cerca de un jugador.
Climate.Strikes = {
	Tormenta = { Every = 1.5, Warn = 1.6, Radius = 6, Near = 12, Text = "⚡ Te ha caído un rayo" },
	Meteoritos = { Every = 0.9, Warn = 2.2, Radius = 8, Near = 16, Text = "☄️ Te ha aplastado un meteorito" },
}
Climate.Tornado = { Speed = 13, Kill = 8, Pull = 65, PullSpeed = 24, BaseGap = 50, Text = "🌪️ Te ha tragado el huracán" }

-- Fuerza de 0 a 1: crece durante `fade` segundos y mengua antes del final.
function Climate.strength(now: number, startAt: number, endAt: number, fade: number): number
	return math.clamp(math.min(now - startAt, endAt - now) / fade, 0, 1)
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
