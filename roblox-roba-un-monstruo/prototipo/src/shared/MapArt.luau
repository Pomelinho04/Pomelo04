--!strict
-- Decorado del mapa como lista de piezas. Siempre sale igual: el azar usa una semilla fija.
-- Los caminos de cada base a cada zona quedan libres para poder cargar monstruos sin chocar.

type Piece = {
	k: string,
	s: { number },
	p: { number },
	r: { number }?,
	c: string,
	m: string?,
	t: number?,
	solid: boolean?,
	light: number?,
	shadow: boolean?,
	tag: string?,
}
type Zone = { Centers: { { number } }, Radius: number, Nests: number }

local MapArt = {}
MapArt.Crater = 49 -- altura de la boca de los volcanes

-- Puntos repartidos en espiral dentro de cada zona, para que no formen filas.
function MapArt.nests(zones: { Zone }): { { zone: number, x: number, z: number } }
	local list = {}
	for index, zone in zones do
		for c, center in zone.Centers do
			for i = 1, zone.Nests do
				local angle = i * 2.4 + index + c * 1.7
				local distance = zone.Radius * (0.28 + 0.42 * (i - 1) / math.max(zone.Nests - 1, 1))
				table.insert(list, {
					zone = index,
					x = center[1] + math.cos(angle) * distance,
					z = center[2] + math.sin(angle) * distance,
				})
			end
		end
	end
	return list
end

-- Copia de la zona más cercana a un punto.
local function nearest(zone: Zone, x: number, z: number): { number }
	local best, bestDistance = zone.Centers[1], math.huge
	for _, center in zone.Centers do
		local distance = math.sqrt((center[1] - x) ^ 2 + (center[2] - z) ^ 2)
		if distance < bestDistance - 0.01 then
			best, bestDistance = center, distance
		end
	end
	return best
end

-- Trayectos que deben quedar libres: de cada base a sus zonas y a las bases vecinas.
function MapArt.routes(bases: { { number } }, zones: { Zone }): { { number } }
	local routes = {}
	for i, base in bases do
		local following = bases[i % #bases + 1]
		table.insert(routes, { base[1], base[2], following[1], following[2] })
		for _, zone in zones do
			local center = nearest(zone, base[1], base[2])
			table.insert(routes, { base[1], base[2], center[1], center[2] })
		end
	end
	return routes
end

-- Dónde está cada volcán: por fuera de su zona, mirando al centro del mapa.
function MapArt.cones(zones: { Zone }): { { number } }
	local cones = {}
	for _, center in zones[4].Centers do
		local length = math.sqrt(center[1] ^ 2 + center[2] ^ 2)
		local reach = (length + zones[4].Radius + 24) / length
		table.insert(cones, { center[1] * reach, center[2] * reach })
	end
	return cones
end

-- `radius` es el del mapa: hasta ahí se puede caminar.
function MapArt.build(bases: { { number } }, zones: { Zone }, radius: number): { Piece }
	local list: { Piece } = {}
	local seed = 20
	local function rnd(low: number, high: number): number
		seed = (seed * 16807) % 2147483647
		return low + (high - low) * (seed / 2147483647)
	end
	local function pick(options: { string }): string
		return options[math.min(math.floor(rnd(1, #options + 1)), #options)]
	end
	local function add(k: string, s: { number }, p: { number }, c: string, m: string?, extra: any?)
		local e = extra or {}
		-- Todo choca salvo lo que se marque con solid = false (suelo, flores, humo).
		table.insert(list, { k = k, s = s, p = p, c = c, m = m, r = e.r, t = e.t, solid = e.solid ~= false, light = e.light, shadow = e.shadow, tag = e.tag })
	end

	---------------------------------------------------------------- Sitio libre

	local nests = MapArt.nests(zones)
	local routes = MapArt.routes(bases, zones)
	local used: { { number } } = {}
	local function routeDistance(x: number, z: number): number
		local best = math.huge
		for _, r in routes do
			local dx, dz = r[3] - r[1], r[4] - r[2]
			local along = math.clamp(((x - r[1]) * dx + (z - r[2]) * dz) / (dx * dx + dz * dz), 0, 1)
			best = math.min(best, math.sqrt((x - r[1] - dx * along) ^ 2 + (z - r[2] - dz * along) ^ 2))
		end
		return best
	end
	local function free(x: number, z: number, radius: number): boolean
		if routeDistance(x, z) < 7 + radius then
			return false
		end
		for _, base in bases do
			if math.abs(x - base[1]) < 24 + radius and math.abs(z - base[2] - 8) < 30 + radius then
				return false
			end
		end
		for _, nest in nests do
			if math.sqrt((x - nest.x) ^ 2 + (z - nest.z) ^ 2) < 6 + radius then
				return false
			end
		end
		for _, other in used do
			if math.sqrt((x - other[1]) ^ 2 + (z - other[2]) ^ 2) < other[3] + radius then
				return false
			end
		end
		return true
	end
	-- Intenta colocar `count` objetos en un círculo; si no caben, pone menos.
	local function scatter(count: number, center: { number }, from: number, to: number, radius: number, draw: (number, number) -> ())
		for _ = 1, count do
			for _ = 1, 25 do
				local angle, distance = rnd(0, math.pi * 2), rnd(from, to)
				local x, z = center[1] + math.cos(angle) * distance, center[2] + math.sin(angle) * distance
				if free(x, z, radius) then
					table.insert(used, { x, z, radius })
					draw(x, z)
					break
				end
			end
		end
	end

	---------------------------------------------------------------- Objetos

	local function blob(center: { number }, radius: number, color: string, material: string, top: number)
		add("cyl", { radius * 1.7, 0.2, radius * 1.7 }, { center[1], top - 0.1, center[2] }, color, material, { shadow = false, solid = false })
		for i = 1, 9 do
			local a = i / 9 * math.pi * 2 + rnd(-0.2, 0.2)
			local d = radius * rnd(0.6, 0.78)
			local size = radius * rnd(0.6, 0.95)
			add("cyl", { size, 0.2, size }, { center[1] + math.cos(a) * d, top - 0.1 - i * 0.004, center[2] + math.sin(a) * d }, color, material, { shadow = false, solid = false })
		end
	end
	-- Copa: una capa ancha y oscura abajo, bolas alrededor y luz arriba. `leaf` = { sombra, medio, luz }
	local SOFT = { solid = false }
	local function crown(x: number, y: number, z: number, s: number, leaf: { string })
		add("ball", { 7.4 * s, 4 * s, 7.4 * s }, { x, y, z }, leaf[1])
		local turn = rnd(0, math.pi * 2)
		for i = 1, 3 do
			local a, w = turn + i / 3 * math.pi * 2, rnd(4.2, 5.2) * s
			add("ball", { w, w * 0.85, w }, { x + math.cos(a) * 2.5 * s, y + rnd(0.5, 1.5) * s, z + math.sin(a) * 2.5 * s }, leaf[2], nil, SOFT)
		end
		add("ball", { 5.4 * s, 4.2 * s, 5.4 * s }, { x + rnd(-0.4, 0.4), y + 2.4 * s, z + rnd(-0.4, 0.4) }, leaf[2], nil, SOFT)
		add("ball", { 3.4 * s, 2.6 * s, 3.4 * s }, { x + rnd(-0.9, 0.9) * s, y + 3.9 * s, z + rnd(-0.9, 0.9) * s }, leaf[3], nil, SOFT)
	end
	local function tree(x: number, z: number, leaf: { string }, fruit: string?)
		local h, s = rnd(5.5, 8), rnd(0.85, 1.25)
		if h > 7.1 then -- uno de cada tres, mucho más alto
			h, s = h * 1.8, s * 1.3
		end
		-- Tronco que se ensancha abajo, y una rama
		add("cyl", { 1.25 * s, h, 1.25 * s }, { x, h / 2, z }, "#7A5132", "Wood")
		add("cyl", { 1.9 * s, 1.3 * s, 1.9 * s }, { x, 0.65 * s, z }, "#6E482C", "Wood", SOFT)
		add("cyl", { 0.5 * s, 3 * s, 0.5 * s }, { x + 1.1 * s, h * 0.68, z }, "#7A5132", "Wood", { r = { 0, 0, -48 }, solid = false })
		crown(x, h + 0.8 * s, z, s, leaf)
		if fruit then
			for i = 1, 3 do
				local a = i * 1.9
				add("ball", { 0.8, 0.8, 0.8 }, { x + math.cos(a) * 3.3 * s, h + rnd(-0.4, 1) * s, z + math.sin(a) * 3.3 * s }, fruit, nil, { solid = false, shadow = false })
			end
		end
	end
	-- Abedul: alto, de tronco blanco con marcas y copa estrecha
	local function birch(x: number, z: number, leaf: { string })
		local s = rnd(0.9, 1.2)
		local h = (if s > 1.1 then 15 else 9) * s
		add("cyl", { 0.95 * s, h, 0.95 * s }, { x, h / 2, z }, "#EDE8DC")
		for i = 1, math.floor(h / 3) do
			local a = i * 2.3 + x
			add("block", { 0.5 * s, 0.22, 0.2 }, { x + math.sin(a) * 0.42 * s, i * 1.5 * s, z + math.cos(a) * 0.42 * s }, "#4A4540", nil, { r = { 0, math.deg(a), 0 }, solid = false, shadow = false })
		end
		add("ball", { 4.8 * s, 5 * s, 4.8 * s }, { x, h - 0.4 * s, z }, leaf[1])
		add("ball", { 4 * s, 4.6 * s, 4 * s }, { x + 0.4 * s, h + 2 * s, z - 0.3 * s }, leaf[2], nil, SOFT)
		add("ball", { 2.6 * s, 3.4 * s, 2.6 * s }, { x, h + 4.3 * s, z }, leaf[3], nil, SOFT)
	end
	-- Pino de faldas caídas que se aclaran hacia la punta
	local function pine(x: number, z: number, ground: number?)
		local s, y = rnd(0.9, 1.5), ground or 0
		local tall = s * (if s > 1.3 then 1.7 else 1) -- los grandes crecen hacia arriba, no a lo ancho
		local tones = { "#1F6B45", "#2A8052", "#379B63", "#52B87C" }
		add("cyl", { 1.1 * s, 3 * tall, 1.1 * s }, { x, y + 1.5 * tall, z }, "#6B4529", "Wood")
		for i = 0, 3 do
			local w = (7.2 - i * 1.6) * s
			add("ball", { w, w * 0.3 * tall / s + 2.4 * tall, w }, { x, y + (3.2 + i * 2) * tall, z }, tones[i + 1], nil, { solid = i < 2 })
		end
		add("ball", { 1 * s, 3 * tall, 1 * s }, { x, y + 10.7 * tall, z }, tones[4], nil, SOFT)
	end
	local function rock(x: number, z: number, size: number, color: string, material: string?)
		add("block", { size, size * 0.8, size * 0.9 }, { x, size * 0.25, z }, color, material or "Slate", { r = { rnd(-20, 20), rnd(0, 90), rnd(-20, 20) }, solid = true })
		add("block", { size * 0.6, size * 0.55, size * 0.6 }, { x + size * 0.6, size * 0.15, z + size * 0.25 }, color, material or "Slate", { r = { rnd(-25, 25), rnd(0, 90), 15 } })
	end
	local function flower(x: number, z: number)
		local h = rnd(0.8, 1.4)
		add("cyl", { 0.14, h, 0.14 }, { x, h / 2, z }, "#3E8E41", nil, { shadow = false, solid = false })
		add("ball", { 0.85, 0.35, 0.85 }, { x, h, z }, pick({ "#FF6F91", "#FFFFFF", "#FFB347", "#B388FF", "#FF5252" }), nil, { shadow = false, solid = false })
		add("ball", { 0.34, 0.4, 0.34 }, { x, h + 0.08, z }, "#FFE066", nil, { shadow = false, solid = false })
	end
	local function bush(x: number, z: number, color: string)
		local s = rnd(0.8, 1.3)
		add("ball", { 3.4 * s, 2.4 * s, 3 * s }, { x, 0.8 * s, z }, color)
		add("ball", { 2.3 * s, 1.9 * s, 2.3 * s }, { x + 1.4 * s, 0.6 * s, z + 0.5 }, color)
	end
	-- Un triángulo cualquiera son dos cuñas. Queda con la cara buena hacia arriba.
	local function triangle(p1: { number }, p2: { number }, p3: { number }, color: string, material: string)
		local function minus(p: { number }, q: { number }): { number }
			return { p[1] - q[1], p[2] - q[2], p[3] - q[3] }
		end
		local function dot(p: { number }, q: { number }): number
			return p[1] * q[1] + p[2] * q[2] + p[3] * q[3]
		end
		local function cross(p: { number }, q: { number }): { number }
			return { p[2] * q[3] - p[3] * q[2], p[3] * q[1] - p[1] * q[3], p[1] * q[2] - p[2] * q[1] }
		end
		local function unit(p: { number }): { number }
			local length = math.sqrt(dot(p, p))
			return { p[1] / length, p[2] / length, p[3] / length }
		end
		-- Se le da la vuelta hasta que el lado bc sea el más largo.
		local a, b, c = p1, p2, p3
		local function long(p: { number }, q: { number }): number
			return dot(minus(p, q), minus(p, q))
		end
		if long(p1, p2) > long(p1, p3) and long(p1, p2) > long(p2, p3) then
			a, b, c = p3, p2, p1
		elseif long(p1, p3) > long(p2, p3) then
			a, b, c = p2, p1, p3
		end
		local ab, ac, bc = minus(b, a), minus(c, a), minus(c, b)
		local right = unit(cross(ac, ab))
		local up = unit(cross(bc, right))
		local back = unit(bc)
		local thick = 2
		local sink = if right[2] > 0 then -thick / 2 else thick / 2
		local function half(foot: { number }, side: { number }, sign: number)
			local x, z = { right[1] * sign, right[2] * sign, right[3] * sign }, { back[1] * sign, back[2] * sign, back[3] * sign }
			local middle = { 0, 0, 0 }
			for axis = 1, 3 do
				middle[axis] = (a[axis] + foot[axis]) / 2 + right[axis] * sink
			end
			-- De los tres ejes a ángulos XYZ
			local angles = {
				math.deg(math.atan2(-z[2], z[3])),
				math.deg(math.asin(math.clamp(z[1], -1, 1))),
				math.deg(math.atan2(-up[1], x[1])),
			}
			add("wedge", { thick, math.abs(dot(ab, up)), math.abs(dot(side, back)) }, middle, color, material, { r = angles, shadow = false, tag = "Colina" })
		end
		half(b, ab, 1)
		half(c, ac, -1)
	end
	-- Loma o montaña baja con caras planas. Con `simple`, un solo anillo de caras.
	local function hill(x: number, z: number, wide: number, high: number, simple: boolean)
		local sides = 6
		local turn = rnd(0, math.pi * 2)
		local top = { x + rnd(-0.14, 0.14) * wide, high, z + rnd(-0.14, 0.14) * wide }
		local function ring(low: number, far: number, shift: number, height: () -> number): { { number } }
			local points = {}
			for i = 1, sides do
				local a = turn + shift + (i + rnd(-0.22, 0.22)) / sides * math.pi * 2
				local d = wide * rnd(low, far)
				points[i] = { x + math.cos(a) * d, height(), z + math.sin(a) * d }
			end
			return points
		end
		local grass = { "#69B556", "#5AA54B", "#74BF5E", "#63AE50" }
		local rocky = high > 11
		local rim = ring(0.82, 1, 0, function() return -0.4 end)
		local middle = if simple then rim else ring(0.42, 0.58, 0.2, function() return high * rnd(0.45, 0.72) end)
		for i = 1, sides do
			local n = i % sides + 1
			triangle(top, middle[i], middle[n], pick(if rocky then { "#9AA3AD", "#8B949F", "#A7AFB8" } else grass), if rocky then "Slate" else "Grass")
			if not simple then
				triangle(middle[i], rim[i], rim[n], pick(grass), "Grass")
				triangle(middle[i], rim[n], middle[n], pick(grass), "Grass")
				if rnd(0, 1) < 0.3 then -- un pino en la ladera, sobre la arista
					local t = rnd(0.25, 0.6)
					local m, r = middle[i], rim[i]
					pine(m[1] + (r[1] - m[1]) * t, m[3] + (r[3] - m[3]) * t, m[2] + (r[2] - m[2]) * t - 0.6)
				end
			end
		end
	end
	-- Charca: orilla de arena, agua clara, fondo oscuro, piedras, juncos y nenúfares
	local FLAT = { solid = false, shadow = false }
	local function pond(x: number, z: number, size: number, water: { string }, shore: string)
		local spots = { { 0, 0, size } }
		local turn = rnd(0, math.pi * 2)
		for i = 0, 2 do
			local a = turn + i * 2.1 + rnd(-0.3, 0.3)
			table.insert(spots, { math.cos(a) * size * 0.32, math.sin(a) * size * 0.32, size * rnd(0.55, 0.75) })
		end
		-- Cada capa es la misma forma, más pequeña y un poco más alta
		for layer, info in { { 1.3, shore, "Sand" }, { 0, water[1], "SmoothPlastic" }, { -1.5, water[2], "SmoothPlastic" } } :: { { any } } do
			for i, spot in spots do
				local w = spot[3] + info[1]
				add("cyl", { w, 0.1, w }, { x + spot[1], layer * 0.06 + i * 0.003 + 0.07, z + spot[2] }, info[2], info[3], FLAT)
			end
		end
		for i = 1, 2 do -- brillos
			add("block", { size * rnd(0.12, 0.24), 0.04, 0.14 }, { x + rnd(-0.25, 0.25) * size, 0.33, z + rnd(-0.3, 0.3) * size }, "#FFFFFF", nil, { r = { 0, 25, 0 }, t = 0.35, solid = false, shadow = false })
		end
		for i = 1, 5 do -- piedras de la orilla, sin tapar un lado
			local a, w = turn + i * 0.8, rnd(0.8, 1.6)
			add("ball", { w * 1.2, w * 0.8, w }, { x + math.cos(a) * size * 0.68, 0.2, z + math.sin(a) * size * 0.68 }, pick({ "#A3A7AE", "#8C9098", "#B9BCC2" }), "Slate", FLAT)
		end
		for i = 1, 2 do -- juncos
			local a, h = turn - 0.5 - i * 0.16, rnd(2, 3.4)
			local rx, rz = x + math.cos(a) * size * 0.6, z + math.sin(a) * size * 0.6
			add("cyl", { 0.16, h, 0.16 }, { rx, h / 2, rz }, "#7D9B4E", nil, FLAT)
			add("cyl", { 0.4, 0.9, 0.4 }, { rx, h, rz }, "#6B4529", nil, FLAT)
		end
		for i = 1, 2 do -- nenúfares
			local a = turn + i * 2.6
			local lx, lz = x + math.cos(a) * size * 0.25, z + math.sin(a) * size * 0.25
			add("cyl", { 1.7, 0.08, 1.7 }, { lx, 0.33, lz }, "#5DBB4A", nil, FLAT)
			if i == 1 then
				add("ball", { 0.8, 0.5, 0.8 }, { lx, 0.55, lz }, "#FF9EC4", nil, FLAT)
				add("ball", { 0.35, 0.4, 0.35 }, { lx, 0.72, lz }, "#FFE066", nil, FLAT)
			end
		end
	end
	local function mushroom(x: number, z: number, cap: string, glow: boolean)
		local h, w = rnd(1.8, 4.5), rnd(2.2, 4)
		add("cyl", { w * 0.28, h, w * 0.28 }, { x, h / 2, z }, "#F3E9D2", nil, { solid = true })
		add("ball", { w, w * 0.62, w }, { x, h, z }, cap, if glow then "Neon" else nil, { light = if glow then 9 else nil })
		for i = 0, 2 do
			local a = i * 2.1 + x
			add("ball", { w * 0.2, w * 0.14, w * 0.2 }, { x + math.cos(a) * w * 0.28, h + w * 0.24, z + math.sin(a) * w * 0.28 }, "#FFFFFF", nil, { shadow = false })
		end
	end
	local function deadTree(x: number, z: number)
		local h = rnd(6, 9)
		add("cyl", { 1.1, h, 1.1 }, { x, h / 2, z }, "#4B3B30", "Wood", { r = { rnd(-6, 6), 0, rnd(-6, 6) }, solid = true })
		for i = 0, 2 do
			local side = if i % 2 == 0 then 1 else -1
			add("cyl", { 0.45, 3.4, 0.45 }, { x + side * 1.3, h * (0.55 + i * 0.17), z }, "#4B3B30", "Wood", { r = { rnd(-25, 25), 0, side * -52 } })
		end
	end
	local function crystal(x: number, z: number, color: string, size: number)
		for i = 0, 3 do
			local a = i * 1.7 + x
			local h = size * (if i == 0 then 1 else rnd(0.45, 0.7))
			local out = if i == 0 then 0 else size * 0.2
			add("block", { h * 0.22, h, h * 0.22 }, { x + math.cos(a) * out, h * 0.4, z + math.sin(a) * out }, color, if i == 0 then "Neon" else "Glass", {
				r = { if i == 0 then 0 else math.sin(a) * 24, 45, if i == 0 then 4 else -math.cos(a) * 24 },
				light = if i == 0 then 12 else nil,
				solid = i == 0,
			})
		end
	end
	-- Un cubo apoyado en una esquina parece una montaña: Ry(giro) · Rz(35,26) · Rx(45), pasado a ángulos XYZ.
	local function mountain(x: number, z: number, size: number, color: string)
		local yaw, tilt, roll = rnd(0, math.pi * 2), math.rad(35.264), math.rad(45)
		local cy, sy, ct, st, cr, sr = math.cos(yaw), math.sin(yaw), math.cos(tilt), math.sin(tilt), math.cos(roll), math.sin(roll)
		local m11, m12, m13 = cy * ct, -cy * st * cr + sy * sr, cy * st * sr + sy * cr
		local m23, m33 = -ct * sr, sy * st * sr * -1 + cy * cr
		local angles = { math.deg(math.atan2(-m23, m33)), math.deg(math.asin(m13)), math.deg(math.atan2(-m12, m11)) }
		add("block", { size, size, size }, { x, 0, z }, color, "Slate", { r = angles, shadow = false })
		local cap = size * 0.36
		add("block", { cap, cap, cap }, { x, (size - cap) * 0.866 + 0.6, z }, "#F4FAFF", "SmoothPlastic", { r = angles, shadow = false })
	end

	---------------------------------------------------------------- Suelo y caminos

	for _ = 1, 26 do
		local a, d = rnd(0, math.pi * 2), radius * math.sqrt(rnd(0, 0.85))
		blob({ math.cos(a) * d, math.sin(a) * d }, rnd(12, 26), pick({ "#77C25F", "#62AD4E" }), "Grass", 0.03 + rnd(0, 0.02))
	end
	for i, r in routes do
		local dx, dz = r[3] - r[1], r[4] - r[2]
		local full = math.sqrt(dx * dx + dz * dz)
		local length = full * (if (i - 1) % (#zones + 1) == 0 then 1 else 0.84) -- acaba al entrar en la zona
		local mid = length / full / 2
		add("block", { 7, 0.2, length }, { r[1] + dx * mid, 0, r[2] + dz * mid }, "#D9BE8A", "Sand", { r = { 0, math.deg(math.atan2(dx, dz)), 0 }, shadow = false, solid = false })
	end

	---------------------------------------------------------------- Zonas

	-- 1: Pradera
	local z1 = zones[1]
	for _, center in z1.Centers do
		blob(center, z1.Radius, "#8FD66B", "Grass", 0.16)
		scatter(5, center, z1.Radius * 0.6, z1.Radius * 1.15, 4, function(x, z) tree(x, z, { "#F07FAE", "#FF9EC4", "#FFC4DC" }) end)
		scatter(18, center, 4, z1.Radius, 0.6, flower)
		scatter(4, center, z1.Radius * 0.4, z1.Radius * 1.1, 2.2, function(x, z) bush(x, z, "#5DBB55") end)
	end

	-- 2: Pantano
	local z2 = zones[2]
	for _, center in z2.Centers do
		blob(center, z2.Radius, "#5A7050", "Ground", 0.16)
		scatter(4, center, z2.Radius * 0.3, z2.Radius * 0.95, 5.5, function(x, z)
			pond(x, z, 8.5, { "#5DB39A", "#2F7F6C" }, "#4A5A3C")
		end)
		scatter(5, center, z2.Radius * 0.5, z2.Radius * 1.15, 2.5, deadTree)
		scatter(8, center, z2.Radius * 0.2, z2.Radius * 1.1, 2.6, function(x, z)
			mushroom(x, z, pick({ "#E5484D", "#B04FE0", "#52E0C4" }), rnd(0, 1) > 0.6)
		end)
	end

	-- 3: Cuevas
	local z3 = zones[3]
	for _, center in z3.Centers do
		blob(center, z3.Radius, "#80808C", "Slate", 0.16)
		scatter(8, center, z3.Radius * 0.85, z3.Radius * 1.2, 6, function(x, z)
			local h = rnd(12, 24)
			add("block", { 7.5, h, 7.5 }, { x, h * 0.3, z }, pick({ "#62626E", "#74747F", "#555561" }), "Slate", { r = { rnd(-14, 14), rnd(0, 90), rnd(-14, 14) } })
		end)
		scatter(5, center, z3.Radius * 0.15, z3.Radius * 0.85, 2.5, function(x, z) crystal(x, z, pick({ "#4FD8FF", "#7C9BFF", "#5CFFC4" }), rnd(4, 7)) end)
		scatter(4, center, z3.Radius * 0.3, z3.Radius * 0.95, 2.6, function(x, z) rock(x, z, rnd(1.8, 3), "#74747F") end)
	end

	-- 4: Volcán, con el cono en el lado de fuera
	local z4 = zones[4]
	local cones = MapArt.cones(zones)
	for c, center in z4.Centers do
		blob(center, z4.Radius, "#4A3A3A", "Basalt", 0.16)
		local length = math.sqrt(center[1] ^ 2 + center[2] ^ 2)
		local ux, uz = center[1] / length, center[2] / length
		local vx, vz = cones[c][1], cones[c][2]
		local yaw = math.deg(math.atan2(ux, uz))
		for i = 0, 6 do
			local w = 62 - i * 7.4
			add("cyl", { w, 7.4, w }, { vx, 3.5 + i * 7, vz }, if i % 2 == 0 then "#4E3B3A" else "#5B4542", "Basalt")
			for _, side in { -5, 6 } do
				do
					-- Lava que baja escalón a escalón hacia la zona
					local face = math.sqrt((w / 2) ^ 2 - side * side) + 0.1
					local x, z = vx - ux * face + uz * side, vz - uz * face - ux * side
					add("block", { 4, 7.6, 1 }, { x, 3.5 + i * 7, z }, "#FF6A13", "Neon", { r = { 0, yaw, 0 }, shadow = false })
					add("block", { 4, 0.5, 4.6 }, { x + ux * 2, 7.3 + i * 7, z + uz * 2 }, "#FFA031", "Neon", { r = { 0, yaw, 0 }, shadow = false })
				end
			end
		end
		add("cyl", { 14, 1, 14 }, { vx, MapArt.Crater + 0.2, vz }, "#FF7A1A", "Neon", { light = 40, shadow = false })
		for i, s in { { 0, 9 }, { 5, 6 }, { -6, 7 } } do
			add("ball", { s[2] * 1.6, s[2], s[2] * 1.6 }, { vx + s[1], MapArt.Crater + 5 + i * 5, vz }, "#6E6468", nil, { t = 0.35, shadow = false, solid = false })
		end
		scatter(4, center, z4.Radius * 0.3, z4.Radius * 0.95, 5, function(x, z)
			add("cyl", { 9, 0.2, 9 }, { x, 0.12, z }, "#2E2323", "Basalt", { shadow = false, solid = false })
			add("cyl", { 7.4, 0.2, 7.4 }, { x, 0.16, z }, "#FF6A13", "Neon", { light = 14, shadow = false, solid = false })
			add("cyl", { 3.4, 0.2, 3.4 }, { x + 0.8, 0.19, z }, "#FFC043", "Neon", { shadow = false, solid = false })
		end)
		scatter(8, center, z4.Radius * 0.4, z4.Radius * 1.1, 4, function(x, z) rock(x, z, rnd(2.5, 5), pick({ "#3B2F30", "#52403F" }), "Basalt") end)
	end

	-- 5: Abismo, en el centro del mapa, con el portal flotando encima
	local z5 = zones[5]
	local c5 = z5.Centers[1]
	blob(c5, z5.Radius, "#3A2A66", "Slate", 0.16)
	for i = 0, 17 do
		local a = i / 18 * math.pi * 2
		add("block", { 5, 3.4, 4 }, { c5[1] + math.cos(a) * 14, 34 + math.sin(a * 3) * 0.8, c5[2] + math.sin(a) * 14 }, if i % 2 == 0 then "#4B3A7D" else "#2D2150", "Slate", { r = { 0, -math.deg(a), 0 } })
	end
	add("cyl", { 25, 0.6, 25 }, { c5[1], 34, c5[2] }, "#B14BFF", "Neon", { t = 0.25, light = 45, shadow = false })
	add("cyl", { 13, 1, 13 }, { c5[1], 34, c5[2] }, "#F0C2FF", "Neon", { t = 0.2, shadow = false })
	scatter(14, c5, z5.Radius * 0.25, z5.Radius * 1.1, 3.4, function(x, z) crystal(x, z, pick({ "#B14BFF", "#FF4BD8", "#6A5CFF" }), rnd(5, 10)) end)
	scatter(10, c5, z5.Radius * 0.5, z5.Radius * 1.3, 3.5, function(x, z)
		-- Islas que flotan
		local y, s = rnd(13, 26), rnd(4, 8)
		add("ball", { s, s * 0.9, s }, { x, y, z }, "#3B2D63", "Slate")
		add("cyl", { s * 1.05, 0.7, s * 1.05 }, { x, y + s * 0.18, z }, "#7A5CC9", "Grass")
		add("block", { 0.7, 2.2, 0.7 }, { x, y + s * 0.18 + 1.2, z }, "#FF8BF0", "Neon", { r = { 8, 45, 0 }, shadow = false })
	end)

	---------------------------------------------------------------- Resto del mapa

	-- Fuera de las zonas y dentro de los límites
	local function wild(x: number, z: number): boolean
		if math.sqrt(x * x + z * z) > radius - 8 then
			return false
		end
		for _, cone in cones do
			if math.sqrt((x - cone[1]) ^ 2 + (z - cone[2]) ^ 2) < 40 then
				return false
			end
		end
		for _, zone in zones do
			for _, center in zone.Centers do
				if math.sqrt((x - center[1]) ^ 2 + (z - center[2]) ^ 2) < zone.Radius * 1.25 then
					return false
				end
			end
		end
		return true
	end
	local function fill(count: number, size: number, draw: (number, number) -> ())
		local placed, tries = 0, 0
		while placed < count and tries < count * 30 do
			tries += 1
			local x, z = rnd(-radius, radius), rnd(-radius, radius)
			if wild(x, z) and free(x, z, size) then
				table.insert(used, { x, z, size })
				placed += 1
				draw(x, z)
			end
		end
	end
	-- Primero lo grande, para que quede sitio
	for _, size in { 34, 26, 18 } do
		fill(12, size, function(x, z) hill(x, z, size, size * rnd(0.4, 0.52), false) end)
	end
	fill(26, 12, function(x, z) hill(x, z, 12, rnd(2.5, 4.5), true) end)
	fill(18, 8, function(x, z) pond(x, z, rnd(7.5, 11), { "#7CD3F2", "#3C9FDB" }, "#D8C08C") end)
	fill(64, 5.5, function(x, z)
		local kind = rnd(0, 1)
		if kind < 0.45 then
			tree(x, z, { "#3F9142", "#55B04E", "#83D163" })
		elseif kind < 0.7 then
			tree(x, z, { "#5E9A35", "#7DBB45", "#A9DB62" }, "#E5484D")
		else
			tree(x, z, { "#D9772B", "#F09A3E", "#FFC65C" })
		end
	end)
	fill(26, 4, function(x, z) birch(x, z, { "#6FB54A", "#8FCF5E", "#B5E57C" }) end)
	fill(38, 4.8, function(x, z) pine(x, z) end)
	fill(28, 4, function(x, z) rock(x, z, rnd(2, 4.5), "#9A9AA3") end)
	fill(45, 2.6, function(x, z) bush(x, z, pick({ "#5DBB55", "#4CA84A" })) end)
	fill(55, 0.6, flower)

	-- Montañas que cierran el mapa
	for i = 0, 29 do
		local a = i / 30 * math.pi * 2
		local x, z = math.cos(a) * (radius + 62), math.sin(a) * (radius + 62)
		mountain(x, z, rnd(70, 105), pick({ "#7F8A99", "#8D97A5", "#717C8C" }))
		local hx, hz, clear = math.cos(a) * (radius + 22), math.sin(a) * (radius + 22), true
		for _, cone in cones do
			clear = clear and math.sqrt((hx - cone[1]) ^ 2 + (hz - cone[2]) ^ 2) > 75
		end
		if clear then
			hill(hx, hz, rnd(38, 50), rnd(12, 19), true)
		end
	end
	return list
end

return MapArt
