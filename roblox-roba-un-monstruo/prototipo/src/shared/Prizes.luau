--!strict
-- Premios de renacer y del pase. Cada premio es una de estas tablas: { Coins = n }, { Bat = id } o { Aura = id }.
-- El lado de pago del pase solo da premios fijos: con monedas se compran cajas al azar,
-- y Roblox limita los premios al azar de pago (la tienda lo comprueba; el pase, no).

export type Prize = { Coins: number?, Bat: string?, Aura: string? }
local Prizes = {}

-- Premio del renacer 1 al 10. Desde el 11, una caja legendaria gratis cada vez.
Prizes.Rebirth = {
	{ Bat = "Piruleta" }, { Aura = "Chispas" }, { Bat = "Guitarra" }, { Aura = "Fuego" }, { Bat = "Martillo" },
	{ Aura = "Sombra" }, { Bat = "Sable" }, { Aura = "Arcoiris" }, { Bat = "Tridente" }, { Aura = "Suprema" },
} :: { Prize }

Prizes.Pass = {
	{ Free = { Coins = 500 }, Paid = { Bat = "Llave" } },
	{ Free = { Coins = 2000 }, Paid = { Aura = "Burbujas" } },
	{ Free = { Bat = "Helado" }, Paid = { Bat = "Varita" } },
	{ Free = { Coins = 10000 }, Paid = { Aura = "Nieve" } },
	{ Free = { Coins = 25000 }, Paid = { Bat = "Guadana" } },
	{ Free = { Aura = "Hojas" }, Paid = { Aura = "Rayos" } },
	{ Free = { Coins = 75000 }, Paid = { Aura = "Cosmos" } },
	{ Free = { Bat = "Sarten" }, Paid = { Bat = "Dragon" } },
} :: { { Free: Prize, Paid: Prize } }

-- Por haber tenido Need monstruos distintos: todos los normales, o diez dorados.
Prizes.Index = {
	Normal = { Bat = "ReyDragon", Need = 17 } :: Prize & { Need: number },
	Golden = { Aura = "Dorada", Need = 10 } :: Prize & { Need: number },
}

-- Nivel del pase, y experiencia ganada y necesaria dentro del nivel siguiente.
-- `step` es Config.Pass.XpStep.
function Prizes.level(xp: number, step: number): (number, number, number)
	local level, left = 0, xp
	while level < #Prizes.Pass do
		local need = step * (level + 1)
		if left < need then
			return level, left, need
		end
		left -= need
		level += 1
	end
	return level, 0, 0
end

return Prizes
