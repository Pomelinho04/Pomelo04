-- Cálculos puros (sin nada de Roblox), compartidos por servidor y cliente.
local Config = require(script.Parent.Config)
local Criaturas = require(script.Parent.Criaturas)

local Formulas = {}
Formulas.NIVEL_MAX = 50

local FUERTE = {
	fuego = { planta = true },
	agua = { fuego = true, roca = true },
	planta = { agua = true, roca = true },
	electrico = { agua = true },
	roca = { fuego = true, electrico = true },
	sombra = { luz = true },
	luz = { sombra = true },
}

function Formulas.eficacia(ataca, defiende)
	if FUERTE[ataca][defiende] then
		return 2
	elseif FUERTE[defiende][ataca] then
		return 0.5
	end
	return 1
end

-- fallos: orbes que ya has fallado con esa misma criatura (se va cansando)
function Formulas.probCaptura(especie, nivelOrbe, fallos)
	local p = Criaturas[especie].captura * (1 + 0.25 * nivelOrbe) * (1 + 0.35 * fallos)
	return math.min(p, 0.95)
end

function Formulas.probDorada(nivelSuerte)
	return 0.01 * (1 + nivelSuerte)
end

function Formulas.ingreso(c)
	local base = Criaturas[c.e].ingreso * (1 + 0.1 * c.n)
	return if c.d then base * 3 else base
end

function Formulas.valorVenta(c)
	return math.floor(Formulas.ingreso(c) * 10)
end

function Formulas.costeMejora(id, nivel)
	local m = Config.MEJORAS[id]
	if nivel >= m.max then
		return nil
	end
	return m.base * m.factor ^ nivel
end

function Formulas.gananciaAlcance(alcance)
	return 30 / alcance
end

function Formulas.xpNecesaria(nivel)
	return math.floor(12 * nivel ^ 1.5)
end

-- Suma experiencia a la criatura. Devuelve niveles subidos y la especie anterior si evolucionó.
function Formulas.darXp(c, xp)
	local subidos, antes = 0, nil
	c.xp += math.floor(xp)
	while c.n < Formulas.NIVEL_MAX and c.xp >= Formulas.xpNecesaria(c.n) do
		c.xp -= Formulas.xpNecesaria(c.n)
		c.n += 1
		subidos += 1
	end
	if c.n >= Formulas.NIVEL_MAX then
		c.xp = 0
	end
	local evo = Criaturas[c.e].evoluciona
	if evo and c.n >= evo.nivel then
		antes = c.e
		c.e = evo.a
	end
	return subidos, antes
end

function Formulas.elegirEspecie(zona, azar)
	local ids, total = {}, 0
	for id, peso in zona.especies do
		table.insert(ids, id)
		total += peso
	end
	table.sort(ids)
	local r = azar() * total
	for _, id in ids do
		r -= zona.especies[id]
		if r < 0 then
			return id
		end
	end
	return ids[#ids]
end

-- Las criaturas van y vienen a lo ancho del carril. Servidor y clientes calculan
-- lo mismo a partir de la hora. Devuelve la X y el sentido (1 o -1).
function Formulas.posicion(c, ahora)
	local ancho = Config.ANCHO_CARRIL
	local s = (c.fase + (ahora - c.t0) * c.vel) % (2 * ancho)
	if s < ancho then
		return s - ancho / 2, 1
	end
	return 1.5 * ancho - s, -1
end

function Formulas.corto(n)
	n = math.floor(n)
	for _, u in { { 1e12, "B" }, { 1e6, "M" }, { 1e3, "K" } } do
		if n >= u[1] then
			return string.format("%.1f%s", math.floor(n / u[1] * 10) / 10, u[2])
		end
	end
	return tostring(n)
end

return Formulas
