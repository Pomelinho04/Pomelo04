--!strict
-- Decorado de las bases y bate, en el mismo formato que MonsterArt.
-- Base: centrada en (0, 0, 0), con el bosque hacia -Z. `solid` choca con los jugadores.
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

local STONE, DARKSTONE = "#9A9AA3", "#74747E"
local WOOD, DARKWOOD, PLASTER = "#9B6A3C", "#5E3D22", "#EFE2C6"

function PropArt.base(color: string, half: number): { Piece }
	local list: { Piece } = {}
	local function add(k: string, s: { number }, p: { number }, c: string, m: string?, extra: any?)
		local e = extra or {}
		table.insert(list, { k = k, s = s, p = p, c = c, m = m, r = e.r, t = e.t, solid = e.solid, light = e.light })
	end

	-- Cimiento y suelo de tablones
	add("block", { half * 2 + 4, 0.3, half * 2 + 4 }, { 0, 0.15, 0 }, STONE, "Cobblestone", { solid = true })
	for i = 0, 9 do
		local x = -half + (i + 0.5) * half / 5
		add("block", { half / 5 - 0.1, 0.1, half * 2 }, { x, 0.4, 0 }, if i % 2 == 0 then WOOD else "#8C5E34", "WoodPlanks")
	end
	-- Alfombra desde la entrada
	add("block", { 3.4, 0.06, 17 }, { 0, 0.47, 6.5 }, "#F2D27A", "Fabric")
	add("block", { 2.8, 0.08, 17 }, { 0, 0.48, 6.5 }, color, "Fabric")

	local edge = half + 1
	-- Torres de las esquinas con antorcha
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local x, z = sx * edge, sz * edge
			add("block", { 3, 1, 3 }, { x, 0.8, z }, DARKSTONE, "Slate", { solid = true })
			add("block", { 2.3, 8, 2.3 }, { x, 5, z }, STONE, "Brick", { solid = true })
			add("block", { 3, 0.7, 3 }, { x, 9.3, z }, DARKSTONE, "Slate")
			for _, a in { -1, 1 } do
				for _, b in { -1, 1 } do
					add("block", { 0.9, 0.9, 0.9 }, { x + a * 1.05, 10.1, z + b * 1.05 }, STONE, "Brick")
				end
			end
			add("cyl", { 0.25, 5, 0.25 }, { x, 12, z }, DARKWOOD, "Wood")
			add("block", { 2.6, 1.5, 0.12 }, { x + 1.4, 13.6, z }, color, "Fabric")
			add("block", { 0.5, 0.5, 0.12 }, { x + 1.4, 13.6, z - 0.03 }, "#FFFFFF", "Fabric", { r = { 0, 0, 45 } })
			add("cyl", { 0.35, 1.3, 0.35 }, { x, 6, z - 1.5 }, DARKWOOD, "Wood", { r = { -20, 0, 0 } })
			add("ball", { 0.75, 1, 0.75 }, { x, 7, z - 1.75 }, "#FFA52E", "Neon", { light = 16 })
			add("ball", { 0.4, 0.6, 0.4 }, { x, 7.1, z - 2 }, "#FFF0A0", "Neon")
		end
	end

	-- Valla con una entrada ancha en cada lado
	local gate = 7 -- media anchura de la entrada
	local function fence(place: (number, number) -> { number }, yaw: number)
		for _, side in { -1, 1 } do
			local from, to = gate, edge - 1.3
			local middle, length = side * (from + to) / 2, to - from
			for _, y in { 1.5, 2.8 } do
				add("block", { length, 0.4, 0.3 }, place(middle, y), WOOD, "Wood", { r = { 0, yaw, 0 }, solid = true })
			end
			for i = 0, 3 do
				local along = side * (from + 0.4 + i * (length - 0.8) / 3)
				add("block", { 0.75, 3.4, 0.5 }, place(along, 2), DARKWOOD, "Wood", { r = { 0, yaw, 0 }, solid = true })
				add("block", { 0.53, 0.53, 0.49 }, place(along, 3.7), DARKWOOD, "Wood", { r = { 0, yaw, 45 } })
			end
		end
	end
	fence(function(a, y) return { a, y, -edge } end, 0)
	fence(function(a, y) return { a, y, edge } end, 0)
	fence(function(a, y) return { -edge, y, a } end, 90)
	fence(function(a, y) return { edge, y, a } end, 90)

	-- Arco de entrada hacia el bosque
	for _, side in { -1, 1 } do
		add("block", { 1.3, 9, 1.3 }, { side * gate, 4.8, -edge }, DARKWOOD, "Wood", { solid = true })
		add("block", { 0.6, 3, 0.6 }, { side * (gate - 1.3), 7.9, -edge }, DARKWOOD, "Wood", { r = { 0, 0, side * -45 } })
	end
	add("block", { gate * 2 + 4, 1.2, 1.5 }, { 0, 9.7, -edge }, WOOD, "Wood")
	add("block", { 7, 2.3, 0.4 }, { 0, 9.7, -edge - 0.8 }, color, "WoodPlanks")
	add("block", { 7.5, 0.3, 0.6 }, { 0, 10.95, -edge - 0.8 }, DARKWOOD, "Wood")
	add("block", { 7.5, 0.3, 0.6 }, { 0, 8.45, -edge - 0.8 }, DARKWOOD, "Wood")
	-- Huella de monstruo en el cartel
	add("ball", { 1.1, 0.9, 0.2 }, { 0, 9.4, -edge - 1.02 }, "#FFFFFF")
	for i, x in { -0.65, 0, 0.65 } do
		add("ball", { 0.42, 0.55, 0.2 }, { x, if i == 2 then 10.35 else 10.1, -edge - 1.02 }, "#FFFFFF")
	end

	-- Casa detrás del punto de aparición
	local hz = half + 9
	add("block", { 18, 1, 11 }, { 0, 0.5, hz }, DARKSTONE, "Cobblestone", { solid = true })
	add("block", { 16, 8, 9 }, { 0, 5, hz }, PLASTER, "Concrete", { solid = true })
	for _, x in { -8, -3.2, 3.2, 8 } do
		add("block", { 0.7, 8, 0.7 }, { x, 5, hz - 4.5 }, DARKWOOD, "Wood")
	end
	for _, y in { 1.4, 8.7 } do
		add("block", { 16.6, 0.7, 0.8 }, { 0, y, hz - 4.5 }, DARKWOOD, "Wood")
	end
	add("block", { 3.4, 5.6, 0.4 }, { 0, 3.8, hz - 4.6 }, WOOD, "WoodPlanks")
	add("block", { 4.2, 0.5, 0.7 }, { 0, 6.8, hz - 4.7 }, DARKSTONE, "Slate")
	add("ball", { 0.4, 0.4, 0.4 }, { 1.1, 3.8, hz - 4.95 }, "#FFD21F", "Metal")
	for _, x in { -5.6, 5.6 } do
		add("block", { 2.8, 2.8, 0.3 }, { x, 5.2, hz - 4.6 }, "#FFE08A", "Neon")
		add("block", { 0.25, 2.8, 0.2 }, { x, 5.2, hz - 4.8 }, DARKWOOD, "Wood")
		add("block", { 2.8, 0.25, 0.2 }, { x, 5.2, hz - 4.8 }, DARKWOOD, "Wood")
		add("block", { 3.4, 0.7, 1 }, { x, 3.5, hz - 5 }, DARKWOOD, "Wood")
		for i, c in { "#FF6F91", "#FFE066", "#FF6F91" } do
			add("ball", { 0.8, 0.7, 0.8 }, { x - 2 + i, 4.05, hz - 5 }, c)
		end
	end
	-- Tejado a dos aguas: dos cuñas espalda contra espalda
	for _, side in { -1, 1 } do
		local yaw = if side < 0 then 0 else 180
		add("wedge", { 18.5, 5.6, 6 }, { 0, 11.8, hz + side * 3 }, color, "Slate", { r = { 0, yaw, 0 } })
	end
	add("block", { 19, 0.6, 0.8 }, { 0, 14.6, hz }, DARKWOOD, "Wood")
	add("block", { 2, 5, 2 }, { 5.5, 14, hz + 1.5 }, STONE, "Brick")
	add("block", { 2.6, 0.6, 2.6 }, { 5.5, 16.6, hz + 1.5 }, DARKSTONE, "Slate")

	-- Barriles y cajas
	for _, b in { { -12.5, 12.3 }, { -10.4, 13 } } do
		add("cyl", { 1.9, 2.4, 1.9 }, { b[1], 1.65, b[2] }, WOOD, "Wood", { solid = true })
		for _, y in { 0.95, 2.35 } do
			add("cyl", { 2, 0.2, 2 }, { b[1], y, b[2] }, "#55555E", "Metal")
		end
	end
	add("block", { 2.4, 2.4, 2.4 }, { 12.2, 1.65, 12.4 }, WOOD, "WoodPlanks", { solid = true })
	add("block", { 1.6, 1.6, 1.6 }, { 12, 3.65, 12.5 }, "#B07C48", "WoodPlanks", { r = { 0, 25, 0 } })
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
