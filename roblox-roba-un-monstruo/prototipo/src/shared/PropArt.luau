--!strict
-- Bases y cajas, en el mismo formato que MonsterArt.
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

PropArt.FloorHeight = 11

-- Todos los huecos, en orden de compra. Los 12 primeros están abajo; cada uno de los
-- demás trae su propio trozo de suelo, así que los pisos crecen poco a poco.
function PropArt.slots(half: number): { { x: number, y: number, z: number, floor: number, tile: Piece? } }
	local list = {}
	for row = 0, 2 do
		for column = 0, 3 do
			table.insert(list, { x = -10.5 + column * 7, y = 0.4, z = -11 + row * 6.4, floor = 1 })
		end
	end
	for floor = 2, 3 do
		local y = 0.4 + (floor - 1) * PropArt.FloorHeight
		for column = 0, 3 do
			for row = 0, 1 do
				-- Se empieza por el lado donde llega la rampa.
				local x = (-11.25 + column * 7.5) * (if floor == 2 then 1 else -1)
				local z = -9.75 + row * 10.5
				table.insert(list, {
					x = x,
					y = y,
					z = z,
					floor = floor,
					tile = { k = "block", s = { half / 2, 0.5, 10.5 }, p = { x, y - 0.25, z }, c = LIGHT, solid = true },
				})
			end
		end
	end
	return list
end

-- Rampas para subir a los pisos 2 y 3.
function PropArt.ramps(color: string, half: number): { [number]: { Piece } }
	local H = PropArt.FloorHeight
	local function ramp(side: number, floor: number, from: number, to: number): { Piece }
		local low = 0.4 + (floor - 2) * H
		local run = from - to
		local x = side * (half + 2.5)
		local angle = math.deg(math.atan2(H, run))
		local length = math.sqrt(H * H + run * run)
		local list: { Piece } = {
			{ k = "block", s = { 4.4, 0.5, length + 0.4 }, p = { x, low + H / 2 - 0.27, (from + to) / 2 }, r = { angle, 0, 0 }, c = LIGHT, solid = true },
			{ k = "block", s = { 5, 0.5, 4.2 }, p = { x, low + H - 0.25, to - 2.05 }, c = LIGHT, solid = true },
		}
		for _, edge in { -1, 1 } do
			table.insert(list, { k = "block", s = { 0.3, 0.7, length + 0.4 }, p = { x + edge * 2.3, low + H / 2 - 0.1, (from + to) / 2 }, r = { angle, 0, 0 }, c = color })
		end
		if floor > 2 then
			table.insert(list, { k = "block", s = { 5, 0.5, 3.6 }, p = { x, low - 0.25, from + 1.7 }, c = LIGHT, solid = true })
		end
		return list
	end
	return { [2] = ramp(-1, 2, 13, -8), [3] = ramp(1, 3, 2.5, -10.7) }
end

-- Caja cerrada con tapa y cierre.
function PropArt.crate(color: string, trim: string): { Piece }
	local list: { Piece } = {
		{ k = "block", s = { 5, 0.3, 5 }, p = { 0, 0.15, 0 }, c = LIGHT, solid = true },
		{ k = "block", s = { 3.4, 2, 2.8 }, p = { 0, 1.35, 0 }, c = color, m = "WoodPlanks", solid = true },
		{ k = "block", s = { 3.7, 0.9, 3.1 }, p = { 0, 2.75, 0 }, c = color, m = "WoodPlanks", solid = true },
		{ k = "block", s = { 3.8, 0.25, 3.2 }, p = { 0, 2.35, 0 }, c = trim, m = "Metal" },
		{ k = "block", s = { 0.8, 0.9, 0.3 }, p = { 0, 2.3, 1.65 }, c = trim, m = "Metal" },
		{ k = "ball", s = { 0.35, 0.35, 0.3 }, p = { 0, 2.3, 1.82 }, c = "#1B1622" },
	}
	for _, x in { -1.45, 1.45 } do
		table.insert(list, { k = "block", s = { 0.4, 3, 3.25 }, p = { x, 1.8, 0 }, c = trim, m = "Metal" })
	end
	return list
end

return PropArt
