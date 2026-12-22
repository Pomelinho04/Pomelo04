--!strict
-- Aspecto de los monstruos, como listas de piezas (sin nada de Roblox dentro).
-- Miran hacia -Z y caben en unos 3 studs. El suelo está en y = -1,5.
-- tag: parte que se anima (eye, brow, wingL, wingR, tent, tail, float) o "body" (enrojece con la Furia).

export type Piece = {
	k: string, -- ball, block, cyl (eje vertical), wedge
	s: { number },
	p: { number },
	r: { number }?, -- grados
	c: string,
	m: string?,
	t: number?,
	tag: string?,
}
type Extra = { r: { number }?, m: string?, t: number?, tag: string? }

local WHITE, BLACK = "#FFFFFF", "#1B1622"

local function builder()
	local list: { Piece } = {}
	local api = { list = list }

	function api.add(k: string, s: { number }, p: { number }, c: string, extra: Extra?)
		local e: Extra = extra or {}
		table.insert(list, { k = k, s = s, p = p, c = c, r = e.r, m = e.m, t = e.t, tag = e.tag })
	end
	-- La misma pieza a izquierda y derecha.
	function api.pair(k: string, s: { number }, p: { number }, c: string, extra: Extra?)
		local e: Extra = extra or {}
		for _, side in { -1, 1 } do
			local r = e.r or { 0, 0, 0 }
			local tag = e.tag
			if tag == "wing" then
				tag = if side < 0 then "wingL" else "wingR"
			end
			api.add(k, s, { p[1] * side, p[2], p[3] }, c, {
				r = { r[1], r[2] * side, r[3] * side },
				m = e.m,
				t = e.t,
				tag = tag,
			})
		end
	end
	-- Ojos grandes con brillo y cejas que solo salen al enfadarse.
	function api.eyes(x: number, y: number, z: number, d: number, iris: string)
		api.pair("ball", { d, d * 1.1, d * 0.5 }, { x, y, z }, WHITE, { tag = "eye" })
		api.pair("ball", { d * 0.66, d * 0.76, d * 0.3 }, { x * 0.95, y - d * 0.02, z - d * 0.16 }, iris, { tag = "eye" })
		api.pair("ball", { d * 0.42, d * 0.52, d * 0.2 }, { x * 0.94, y - d * 0.02, z - d * 0.26 }, BLACK, { tag = "eye" })
		for _, side in { -1, 1 } do
			local px = side * x * 0.94 - d * 0.1
			api.add("ball", { d * 0.18, d * 0.2, d * 0.1 }, { px, y + d * 0.16, z - d * 0.35 }, WHITE, { m = "Neon", tag = "eye" })
		end
		api.pair("block", { d * 1.05, d * 0.26, d * 0.3 }, { x, y + d * 0.55, z - d * 0.28 }, BLACK, { r = { 0, 0, 24 }, tag = "brow" })
	end
	-- Boca abierta con lengua.
	function api.mouth(y: number, z: number, w: number, h: number)
		api.add("ball", { w, h, 0.22 }, { 0, y, z }, "#5A1530")
		api.add("ball", { w * 0.6, h * 0.45, 0.2 }, { 0, y - h * 0.2, z - 0.05 }, "#FF7C93")
	end
	return api
end

local Art: { [string]: { Piece } } = {}

do -- Mocolino: gota de moco simpática
	local b = builder()
	local skin, dark, light = "#7ED957", "#54B237", "#C4F7A1"
	b.add("ball", { 3.3, 0.5, 3.1 }, { 0, -1.28, 0 }, dark, { t = 0.1 })
	b.add("ball", { 2.8, 2.2, 2.6 }, { 0, -0.4, 0 }, skin, { tag = "body" })
	b.add("ball", { 2.45, 2.5, 2.3 }, { 0, -0.05, 0 }, skin, { tag = "body" })
	b.add("ball", { 1.7, 2.6, 1.6 }, { 0, 0.25, 0 }, skin, { tag = "body" })
	-- Antenas con bolita y burbujas dentro del cuerpo
	b.pair("cyl", { 0.13, 0.75, 0.13 }, { 0.52, 1.5, 0 }, dark, { r = { 0, 0, -28 } })
	b.pair("ball", { 0.42, 0.42, 0.42 }, { 0.72, 1.9, 0 }, "#FFE066")
	for _, bubble in { { 0.5, 0.35, 0.95, 0.42 }, { -0.6, -0.3, 1.08, 0.55 }, { 0.75, -0.75, 0.95, 0.36 }, { -0.15, 0.85, 0.72, 0.3 } } do
		b.add("ball", { bubble[4], bubble[4], bubble[4] * 0.6 }, { bubble[1], bubble[2], bubble[3] }, light)
	end
	b.add("ball", { 0.55, 0.3, 0.3 }, { -0.5, 0.95, -0.55 }, light, { r = { 0, 25, 30 } })
	b.pair("ball", { 0.65, 0.5, 0.65 }, { 1.4, -0.55, -0.3 }, skin, { r = { 0, 0, 25 }, tag = "body" })
	b.pair("ball", { 0.75, 0.4, 0.8 }, { 0.7, -1.25, -1.1 }, skin, { tag = "body" })
	b.pair("ball", { 0.42, 0.24, 0.14 }, { 0.93, -0.45, -1.02 }, "#FF9FB0", { r = { 0, -38, 0 } })
	b.eyes(0.48, 0.02, -1.14, 0.78, "#3E8E2B")
	b.mouth(-0.62, -1.26, 0.72, 0.42)
	b.add("ball", { 0.3, 0.3, 0.3 }, { 1.0, 0.1, 0.75 }, light, { t = 0.3 })
	b.add("ball", { 0.22, 0.22, 0.22 }, { -1.05, 0.05, 0.6 }, light, { t = 0.3 })
	Art["Mocolino"] = b.list
end

do -- Globosapo: sapo hinchado como un globo
	local b = builder()
	local skin, dark, belly = "#3CC8BE", "#1F8F8C", "#FFF3C9"
	b.add("ball", { 2.8, 2.5, 2.6 }, { 0, -0.15, 0.05 }, skin, { tag = "body" })
	b.add("ball", { 2.15, 1.75, 1.2 }, { 0, -0.5, -0.78 }, belly)
	b.pair("ball", { 1.05, 1.05, 1 }, { 0.68, 1.02, -0.45 }, skin, { tag = "body" })
	b.eyes(0.7, 1.08, -0.88, 0.82, "#F2A81D")
	b.add("ball", { 1.75, 0.2, 0.3 }, { 0, 0.28, -1.22 }, "#17615F")
	b.pair("ball", { 0.24, 0.24, 0.24 }, { 0.84, 0.36, -1.06 }, "#17615F")
	b.pair("ball", { 0.1, 0.13, 0.1 }, { 0.14, 0.6, -1.19 }, dark)
	b.pair("ball", { 0.42, 0.26, 0.16 }, { 1.02, 0.02, -0.92 }, "#FF9FB0", { r = { 0, -45, 0 } })
	b.pair("ball", { 1.05, 1.1, 1.4 }, { 1.2, -0.85, 0.35 }, skin, { tag = "body" })
	b.pair("ball", { 0.95, 0.32, 1.2 }, { 1.25, -1.34, -0.35 }, dark)
	b.pair("ball", { 0.35, 0.95, 0.35 }, { 0.92, -0.92, -0.95 }, skin, { r = { 10, 0, 14 }, tag = "body" })
	b.pair("ball", { 0.55, 0.24, 0.6 }, { 1, -1.36, -1.15 }, dark)
	for _, spot in { { 0.75, 0.75, 0.75, 0.6 }, { -0.7, 0.55, 0.98, 0.7 }, { 0.15, 0.35, 1.25, 0.5 }, { -1.22, 0.1, 0.45, 0.5 } } do
		b.add("ball", { spot[4], spot[4], spot[4] }, { spot[1], spot[2], spot[3] }, dark)
	end
	b.add("ball", { 0.36, 0.36, 0.36 }, { 0, -0.2, 1.42 }, "#FF6F7D")
	b.add("cyl", { 0.55, 0.16, 0.55 }, { 0, -0.2, 1.62 }, "#FF6F7D", { r = { 90, 0, 0 } })
	Art["Globosapo"] = b.list
end

do -- Cactusaurio: dinosaurio cactus en su maceta... sin maceta
	local b = builder()
	local skin, dark, thorn = "#4DB35A", "#2F8242", "#FFF6D8"
	b.add("ball", { 1.9, 2.1, 1.9 }, { 0, -0.45, 0.2 }, skin, { tag = "body" })
	b.add("ball", { 1.3, 1.5, 0.7 }, { 0, -0.55, -0.5 }, "#BFE8A0")
	b.add("ball", { 1.85, 1.45, 1.6 }, { 0, 0.8, -0.2 }, skin, { tag = "body" })
	b.add("ball", { 1.45, 0.85, 1.1 }, { 0, 0.52, -0.95 }, skin, { tag = "body" })
	b.pair("ball", { 0.13, 0.16, 0.1 }, { 0.25, 0.76, -1.42 }, dark)
	b.add("ball", { 1.05, 0.13, 0.3 }, { 0, 0.36, -1.36 }, "#1F5B31")
	b.pair("wedge", { 0.18, 0.2, 0.1 }, { 0.3, 0.25, -1.44 }, WHITE, { r = { 180, 0, 0 } })
	b.eyes(0.56, 1.12, -0.86, 0.62, "#D9822B")
	b.pair("ball", { 0.75, 0.42, 0.42 }, { 1.05, -0.25, -0.2 }, skin, { r = { 0, 0, 10 }, tag = "body" })
	b.pair("ball", { 0.4, 0.8, 0.4 }, { 1.36, 0.08, -0.2 }, skin, { tag = "body" })
	b.pair("ball", { 0.75, 0.85, 0.95 }, { 0.6, -1.05, 0 }, skin, { tag = "body" })
	b.pair("ball", { 0.7, 0.35, 0.95 }, { 0.62, -1.33, -0.3 }, dark)
	b.add("ball", { 0.95, 0.85, 1.2 }, { 0, -0.95, 1.05 }, skin, { r = { 20, 0, 0 }, tag = "tail" })
	b.add("ball", { 0.6, 0.55, 1 }, { 0, -1, 1.65 }, skin, { r = { -20, 0, 0 }, tag = "tail" })
	for _, spike in { { 1.42, 0.5, -35 }, { 0.95, 0.85, -60 }, { 0.15, 1.12, -85 }, { -0.4, 1.25, -80 } } do
		b.add("ball", { 0.16, 0.6, 0.32 }, { 0, spike[1], spike[2] }, "#F6C945", { r = { -spike[3], 0, 0 } })
	end
	for _, t in { { 0.78, 0.15, -0.35 }, { 0.92, -0.65, 0.1 }, { 0.85, 1.05, 0.15 }, { 0.72, -0.1, 0.8 } } do
		b.pair("ball", { 0.34, 0.08, 0.08 }, { t[1] + 0.1, t[2], t[3] }, thorn, { r = { 0, 0, 20 } })
	end
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		b.add("ball", { 0.42, 0.18, 0.42 }, { 0.4 + math.cos(a) * 0.25, 1.52, -0.3 + math.sin(a) * 0.25 }, "#FF6FB1")
	end
	b.add("ball", { 0.28, 0.24, 0.28 }, { 0.4, 1.6, -0.3 }, "#FFE066")
	Art["Cactusaurio"] = b.list
end

do -- Relampagato: gato eléctrico
	local b = builder()
	local skin, dark, bolt = "#8B4FE0", "#5B2AA8", "#FFE53B"
	b.add("ball", { 1.7, 1.5, 1.8 }, { 0, -0.65, 0.35 }, skin, { tag = "body" })
	b.add("ball", { 1.05, 1.05, 0.7 }, { 0, -0.65, -0.32 }, "#E7D6FF")
	b.add("ball", { 2.35, 1.85, 1.8 }, { 0, 0.55, -0.25 }, skin, { tag = "body" })
	b.pair("wedge", { 0.28, 0.95, 0.62 }, { 0.78, 1.5, -0.2 }, skin, { r = { 0, 90, -12 }, tag = "body" })
	b.pair("wedge", { 0.14, 0.62, 0.38 }, { 0.78, 1.42, -0.32 }, bolt, { r = { 0, 90, -12 }, m = "Neon" })
	b.eyes(0.5, 0.62, -1.05, 0.72, "#F5C400")
	b.pair("ball", { 0.48, 0.38, 0.3 }, { 0.17, 0.13, -1.1 }, "#E7D6FF")
	b.add("ball", { 0.22, 0.16, 0.16 }, { 0, 0.29, -1.25 }, "#FF7CA8")
	b.pair("block", { 0.08, 0.16, 0.08 }, { 0.12, -0.06, -1.16 }, WHITE)
	for _, w in { { 0.28, 8 }, { 0.12, -6 } } do
		b.pair("block", { 0.75, 0.05, 0.05 }, { 1.1, w[1], -0.95 }, bolt, { r = { 0, -20, w[2] }, m = "Neon" })
	end
	-- Rayo de la frente
	b.add("block", { 0.17, 0.4, 0.12 }, { -0.05, 1.27, -0.82 }, bolt, { r = { 35, 0, -28 }, m = "Neon" })
	b.add("block", { 0.17, 0.4, 0.12 }, { 0.07, 1.05, -0.98 }, bolt, { r = { 28, 0, -28 }, m = "Neon" })
	b.pair("ball", { 0.55, 0.85, 0.6 }, { 0.48, -1.05, -0.35 }, skin, { tag = "body" })
	b.pair("ball", { 0.6, 0.36, 0.7 }, { 0.48, -1.33, -0.5 }, "#E7D6FF")
	b.pair("ball", { 0.75, 0.8, 0.95 }, { 0.65, -1.02, 0.7 }, skin, { tag = "body" })
	b.pair("block", { 0.1, 0.16, 0.75 }, { 0.7, -0.42, 0.5 }, dark, { r = { 0, 0, 35 } })
	-- Cola en zigzag
	b.add("block", { 0.24, 0.95, 0.24 }, { 0, -0.35, 1.45 }, bolt, { r = { 40, 0, 0 }, m = "Neon", tag = "tail" })
	b.add("block", { 0.28, 0.8, 0.28 }, { 0, 0.25, 1.48 }, bolt, { r = { -45, 0, 0 }, m = "Neon", tag = "tail" })
	b.add("block", { 0.34, 1.05, 0.34 }, { 0, 0.88, 1.55 }, bolt, { r = { 40, 0, 0 }, m = "Neon", tag = "tail" })
	Art["Relampagato"] = b.list
end

do -- Krakenito: pulpo con corona
	local b = builder()
	local skin, dark, pale = "#FF9F2E", "#D9701A", "#FFE0A3"
	b.add("ball", { 2.5, 2.35, 2.3 }, { 0, 0.3, 0.05 }, skin, { tag = "body" })
	b.add("ball", { 2.1, 1, 1.95 }, { 0, -0.6, 0 }, skin, { tag = "body" })
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * math.pi * 2
		local x, z = math.cos(a), math.sin(a)
		local yaw = -math.deg(a)
		b.add("ball", { 0.8, 0.62, 0.6 }, { x * 0.95, -0.92, z * 0.95 }, skin, { r = { 0, yaw, -30 }, tag = "tent" })
		b.add("ball", { 0.75, 0.42, 0.46 }, { x * 1.42, -1.24, z * 1.42 }, skin, { r = { 0, yaw, -8 }, tag = "tent" })
		b.add("ball", { 0.42, 0.52, 0.34 }, { x * 1.78, -1.08, z * 1.78 }, dark, { r = { 0, yaw, -25 }, tag = "tent" })
		b.add("ball", { 0.2, 0.2, 0.2 }, { x * 1.25, -1.02, z * 1.25 }, pale, { tag = "tent" })
	end
	b.eyes(0.52, 0.28, -1.05, 0.88, "#2B6FD6")
	b.mouth(-0.42, -1.06, 0.55, 0.36)
	b.pair("ball", { 0.4, 0.24, 0.14 }, { 0.93, -0.22, -0.8 }, "#FF6F6F", { r = { 0, -42, 0 } })
	for _, s in { { 0.85, 0.95, 0.5, 0.42 }, { -0.75, 0.9, 0.7, 0.5 }, { 0.2, 0.7, 1.05, 0.45 }, { -1.1, 0.35, 0.45, 0.36 } } do
		b.add("ball", { s[4], s[4], s[4] }, { s[1], s[2], s[3] }, pale)
	end
	b.add("cyl", { 1.15, 0.28, 1.15 }, { 0, 1.42, 0 }, "#FFD21F", { m = "Metal" })
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2 - math.pi / 2
		b.add("block", { 0.24, 0.42, 0.12 }, { math.cos(a) * 0.5, 1.7, math.sin(a) * 0.5 }, "#FFD21F", { r = { 0, 90 - math.deg(a), 0 }, m = "Metal" })
		b.add("ball", { 0.17, 0.17, 0.17 }, { math.cos(a) * 0.5, 1.95, math.sin(a) * 0.5 }, "#FF3B5C", { m = "Neon" })
	end
	Art["Krakenito"] = b.list
end

do -- Fénix Glacial: ave de hielo
	local b = builder()
	local skin, deep, ice = "#7FDDFF", "#2F8FE0", "#E6FBFF"
	b.add("ball", { 1.6, 1.9, 1.6 }, { 0, -0.35, 0.05 }, skin, { tag = "body" })
	b.add("ball", { 1.15, 1.35, 0.7 }, { 0, -0.4, -0.52 }, ice)
	b.add("ball", { 1.4, 1.3, 1.3 }, { 0, 0.82, -0.15 }, skin, { tag = "body" })
	b.eyes(0.36, 0.9, -0.72, 0.52, "#6A3BE0")
	b.add("ball", { 0.36, 0.3, 0.6 }, { 0, 0.62, -0.92 }, "#FFC83D")
	b.add("ball", { 0.24, 0.16, 0.36 }, { 0, 0.48, -0.86 }, "#F09A1C")
	for i, c in { { 0, 1.78, 0.05, 12, 0.95 }, { 0, 1.62, 0.4, 42, 0.85 }, { 0, 1.32, 0.68, 68, 0.75 } } do
		b.add("ball", { 0.24, c[5], 0.36 }, { c[1], c[2], c[3] }, if i == 2 then ice else deep, { r = { c[4], 0, 0 }, m = "Neon", t = 0.1 })
	end
	-- Alas: tres capas de plumas
	b.pair("ball", { 1.15, 0.7, 0.4 }, { 1.05, 0.1, 0.15 }, skin, { r = { 0, 0, 25 }, tag = "wing" })
	for i = 0, 4 do
		local a = 62 - i * 26
		local len = 1.45 - i * 0.12
		local rad = math.rad(a)
		b.pair("ball", { len, 0.32, 0.16 }, { 1.35 + math.cos(rad) * len * 0.42, 0.2 + math.sin(rad) * len * 0.42, 0.2 + i * 0.03 }, if i % 2 == 0 then deep else ice, { r = { 0, 0, a }, m = "Neon", t = 0.1, tag = "wing" })
	end
	for i = -2, 2 do
		b.add("ball", { 0.32, 0.16, 1.7 - math.abs(i) * 0.2 }, { i * 0.3, -0.7 - math.abs(i) * 0.06, 1.2 }, if i % 2 == 0 then deep else ice, { r = { 16, i * 16, 0 }, m = "Neon", t = 0.1, tag = "tail" })
	end
	b.pair("cyl", { 0.14, 0.4, 0.14 }, { 0.32, -1.25, 0 }, "#FFC83D")
	b.pair("ball", { 0.42, 0.16, 0.6 }, { 0.32, -1.42, -0.12 }, "#FFC83D")
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2 + 0.6
		b.add("block", { 0.2, 0.2, 0.2 }, { math.cos(a) * 1.75, 1.05 + (i % 2) * 0.55, math.sin(a) * 1.3 }, ice, { r = { 45, 45, 0 }, m = "Neon", tag = "float" })
	end
	Art["Fénix Glacial"] = b.list
end

do -- El Pomelo Ancestral: fruta sabia con barba de raíces
	local b = builder()
	local skin, dark, gold = "#FF8A5C", "#E0603A", "#FFD21F"
	b.add("ball", { 2.95, 2.75, 2.85 }, { 0, -0.05, 0 }, skin, { m = "Sand", tag = "body" })
	-- Poros de la piel
	for _, pore in { { 0.5, 0.6, 1.16 }, { -0.6, 0.3, 1.24 }, { 0.15, -0.3, 1.38 }, { -0.35, -0.75, 1.13 }, { 0.85, -0.35, 1.08 }, { 1.3, 0.35, 0.35 }, { -1.3, 0.4, 0.3 } } do
		b.add("ball", { 0.24, 0.24, 0.24 }, { pore[1], pore[2], pore[3] }, dark, { m = "Sand" })
	end
	b.eyes(0.55, 0.28, -1.22, 0.74, "#FFB300")
	b.pair("ball", { 0.95, 0.3, 0.3 }, { 0.55, 0.78, -1.28 }, "#F4EBD9", { r = { 0, 0, -14 } })
	b.add("ball", { 0.5, 0.42, 0.42 }, { 0, -0.06, -1.42 }, dark, { m = "Sand" })
	b.pair("ball", { 0.95, 0.36, 0.34 }, { 0.42, -0.36, -1.38 }, "#F4EBD9", { r = { 0, -12, -18 } })
	for i = -3, 3 do
		local len = 1.35 - math.abs(i) * 0.2
		b.add("ball", { 0.38, len, 0.34 }, { i * 0.29, -0.62 - len * 0.32, -1.24 + math.abs(i) * 0.09 }, if i % 2 == 0 then "#F4EBD9" else "#DCCFB4", { r = { -8, 0, i * 7 } })
	end
	b.add("cyl", { 0.24, 0.6, 0.24 }, { 0, 1.5, 0 }, "#7A4B2A", { r = { 0, 0, -10 }, m = "Wood" })
	b.add("ball", { 1.15, 0.16, 0.6 }, { 0.62, 1.68, 0 }, "#4CAF50", { r = { 0, 15, 18 } })
	b.add("ball", { 0.85, 0.14, 0.48 }, { -0.42, 1.62, 0.12 }, "#6CCB5F", { r = { 0, -20, -22 } })
	-- Aureola dorada que gira
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		b.add("ball", { 0.3, 0.3, 0.3 }, { math.cos(a) * 1.35, 1.75, math.sin(a) * 1.35 }, if i % 2 == 0 then gold else "#FF6F91", { m = "Neon", tag = "float" })
	end
	b.pair("ball", { 0.55, 0.55, 0.55 }, { 1.55, -0.65, -0.35 }, skin, { m = "Sand", tag = "body" })
	b.pair("ball", { 0.8, 0.4, 0.95 }, { 0.65, -1.35, -0.25 }, dark, { m = "Sand" })
	Art["El Pomelo Ancestral"] = b.list
end

return Art
