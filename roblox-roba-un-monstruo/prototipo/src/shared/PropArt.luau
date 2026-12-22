--!strict
-- Decorado de las bases y bate, en el mismo formato que MonsterArt.
-- Base: centrada en (0, 0, 0), con las placas hacia +Z. `solid` choca con los jugadores.
type Piece = {
	k: string,
	s: { number },
	p: { number },
	r: { number }?,
	c: string,
	m: string?,
	t: number?,
	tag: string?,
	solid: boolean?,
	light: number?,
}

local PropArt = {}

local DARKWOOD = "#5E3D22"
local LIGHT, SOFT = "#F4F5F8", "#E3E6EC"

-- Plataforma lisa con el borde del color del jugador. Nada estorba al entrar.
function PropArt.base(color: string, half: number): { Piece }
	local list: { Piece } = {}
	local function add(k: string, s: { number }, p: { number }, c: string, extra: any?)
		local e = extra or {}
		table.insert(list, { k = k, s = s, p = p, c = c, m = e.m, t = e.t, solid = e.solid, light = e.light })
	end
	local side = half * 2
	add("block", { side + 2, 0.3, side + 2 }, { 0, 0.15, 0 }, color)
	add("block", { side, 0.3, side }, { 0, 0.27, 0 }, LIGHT, { solid = true })
	-- Franja de las placas
	add("block", { side, 0.06, 8.4 }, { 0, 0.43, half - 4.2 }, SOFT)
	-- Peana donde apareces
	add("block", { 9, 0.3, 9 }, { 0, 0.15, half + 5.5 }, color)
	add("block", { 8, 0.3, 8 }, { 0, 0.27, half + 5.5 }, LIGHT, { solid = true })
	-- Cuatro postes finos con luz
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local x, z = sx * (half + 0.4), sz * (half + 0.4)
			add("block", { 0.9, 6, 0.9 }, { x, 3, z }, LIGHT, { solid = true })
			add("block", { 1.1, 1.1, 1.1 }, { x, 6.5, z }, color, { m = "Neon", light = 12 })
		end
	end
	return list
end

-- Bate vertical, con la empuñadura abajo. Centro en (0, 0, 0), 4 studs de alto.
PropArt.bat = {
	{ k = "ball", s = { 0.62, 0.3, 0.62 }, p = { 0, -1.95, 0 }, c = DARKWOOD, m = "Wood" },
	{ k = "cyl", s = { 0.36, 1.3, 0.36 }, p = { 0, -1.3, 0 }, c = "#2C2C36", m = "Fabric" },
	{ k = "cyl", s = { 0.42, 0.12, 0.42 }, p = { 0, -0.65, 0 }, c = "#E5484D" },
	{ k = "cyl", s = { 0.44, 0.7, 0.44 }, p = { 0, -0.3, 0 }, c = "#D9A566", m = "Wood" },
	{ k = "cyl", s = { 0.56, 0.6, 0.56 }, p = { 0, 0.3, 0 }, c = "#D9A566", m = "Wood" },
	{ k = "cyl", s = { 0.72, 1.4, 0.72 }, p = { 0, 1.2, 0 }, c = "#D9A566", m = "Wood" },
	{ k = "ball", s = { 0.72, 0.4, 0.72 }, p = { 0, 1.9, 0 }, c = "#D9A566", m = "Wood" },
	{ k = "cyl", s = { 0.75, 0.14, 0.75 }, p = { 0, 1.55, 0 }, c = "#E5484D" },
	{ k = "cyl", s = { 0.75, 0.14, 0.75 }, p = { 0, 0.85, 0 }, c = "#E5484D" },
} :: { Piece }

return PropArt
