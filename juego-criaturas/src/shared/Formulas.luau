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

function Formulas.dano(nivelRifle)
	return 1 + nivelRifle
end

function Formulas.vidaSalvaje(especie)
	return Config.VIDA_RAREZA[Criaturas[especie].rareza]
end

function Formulas.recarga(nivelRifle)
	return Config.ESPERA_DISPARO * (1 - 0.06 * nivelRifle)
end

-- Alcance entrenado con los muñecos + mejora de la tienda
function Formulas.alcance(d)
	return math.min(Config.ALCANCE_MAX, d.alcance + Config.ALCANCE_POR_MIRA * d.mira)
end

-- Probabilidades (suman 1) de cada variante. La suerte sube todas menos la Normal.
function Formulas.probVariantes(nivelSuerte)
	local p, total = {}, 0
	for i, v in Config.VARIANTES do
		p[i] = if i == 1 then v.peso else v.peso * (1 + 0.15 * nivelSuerte)
		total += p[i]
	end
	for i in p do
		p[i] /= total
	end
	return p
end

function Formulas.elegirVariante(nivelSuerte, azar)
	local r = azar()
	for i, p in Formulas.probVariantes(nivelSuerte) do
		r -= p
		if r < 0 then
			return i
		end
	end
	return 1
end

-- El índice guarda, por especie, un número con un bit por variante conseguida.
function Formulas.tieneVariante(d, especie, v)
	return bit32.btest(d.indice[especie] or 0, bit32.lshift(1, v - 1))
end

-- Apunta la variante en el índice. Devuelve true si es nueva.
function Formulas.apuntarIndice(d, c)
	if Formulas.tieneVariante(d, c.e, c.v) then
		return false
	end
	d.indice[c.e] = bit32.bor(d.indice[c.e] or 0, bit32.lshift(1, c.v - 1))
	return true
end

function Formulas.ingreso(c)
	return Criaturas[c.e].ingreso * (1 + 0.1 * c.n) * Config.VARIANTES[c.v].mult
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
	local total = 0
	for _, id in zona.especies do
		total += Config.PESO_RAREZA[Criaturas[id].rareza]
	end
	local r = azar() * total
	for _, id in zona.especies do
		r -= Config.PESO_RAREZA[Criaturas[id].rareza]
		if r < 0 then
			return id
		end
	end
	return zona.especies[1]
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
