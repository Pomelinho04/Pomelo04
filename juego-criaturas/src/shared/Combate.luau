-- Combate por turnos. Reglas puras: el servidor lo ejecuta y el cliente solo lo dibuja.
local Criaturas = require(script.Parent.Criaturas)
local Formulas = require(script.Parent.Formulas)

local Combate = {}

local function luchador(especie, nivel, uid)
	local e = Criaturas[especie]
	local function stat(base)
		return math.floor(base * 2 * nivel / 50) + 5
	end
	local vida = stat(e.vida) + nivel + 5
	return {
		uid = uid, especie = especie, nombre = e.nombre, tipo = e.tipo, nivel = nivel,
		vida = vida, max = vida,
		ataque = stat(e.ataque), defensa = stat(e.defensa), velocidad = stat(e.velocidad),
	}
end

-- mios: criaturas del jugador ({e, n, uid})   rival: lista { {especie, nivel}, ... }
function Combate.nuevo(mios, rival)
	local s = { yo = { activo = 1, equipo = {} }, rival = { activo = 1, equipo = {} }, fin = nil }
	for _, c in mios do
		table.insert(s.yo.equipo, luchador(c.e, c.n, c.uid))
	end
	for _, r in rival do
		table.insert(s.rival.equipo, luchador(r[1], r[2]))
	end
	return s
end

local function activo(lado)
	return lado.equipo[lado.activo]
end

local function atacar(s, desde, hacia, ataque, azar, eventos)
	local a, d = activo(s[desde]), activo(s[hacia])
	local mult, poder = 1, 40
	local texto = `{a.nombre} da un golpe.`
	if ataque == "especial" then
		texto = `{a.nombre} usa su ataque de {a.tipo}.`
		if azar() >= 0.8 then
			table.insert(eventos, texto .. " ¡Falla!")
			return
		end
		mult, poder = Formulas.eficacia(a.tipo, d.tipo), 60
	end
	local dano = ((2 * a.nivel / 5 + 2) * poder * a.ataque / d.defensa / 50 + 2) * mult * (0.85 + 0.15 * azar())
	dano = math.max(1, math.floor(dano))
	d.vida = math.max(0, d.vida - dano)
	if mult > 1 then
		texto ..= " ¡Es muy eficaz!"
	elseif mult < 1 then
		texto ..= " No es muy eficaz..."
	end
	table.insert(eventos, `{texto} (-{dano})`)

	if d.vida == 0 then
		table.insert(eventos, `{d.nombre} se debilita.`)
		for i, otro in s[hacia].equipo do
			if otro.vida > 0 then
				s[hacia].activo = i
				table.insert(eventos, `¡Sale {otro.nombre}!`)
				return
			end
		end
		s.fin = if hacia == "rival" then "victoria" else "derrota"
	end
end

-- accion: "golpe", "especial" o el número de la criatura a la que cambias.
-- Devuelve la lista de textos del turno, o nil si la acción no vale.
function Combate.turno(s, accion, azar)
	if s.fin then
		return nil
	end
	local eventos = {}
	local cambio = type(accion) == "number"
	if cambio then
		local nuevo = s.yo.equipo[accion]
		if not nuevo or nuevo.vida == 0 or accion == s.yo.activo then
			return nil
		end
		s.yo.activo = accion
		table.insert(eventos, `¡Adelante, {nuevo.nombre}!`)
	elseif accion ~= "golpe" and accion ~= "especial" then
		return nil
	end

	local yo, rival = activo(s.yo), activo(s.rival)
	local ef = Formulas.eficacia(rival.tipo, yo.tipo)
	local ataqueRival = if ef >= 1 and azar() < 0.7 then "especial" else "golpe"

	if cambio then
		atacar(s, "rival", "yo", ataqueRival, azar, eventos)
	elseif yo.velocidad >= rival.velocidad then
		atacar(s, "yo", "rival", accion, azar, eventos)
		if rival.vida > 0 then
			atacar(s, "rival", "yo", ataqueRival, azar, eventos)
		end
	else
		atacar(s, "rival", "yo", ataqueRival, azar, eventos)
		if yo.vida > 0 then
			atacar(s, "yo", "rival", accion, azar, eventos)
		end
	end
	return eventos
end

return Combate
