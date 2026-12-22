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

---------------------------------------------------------------- Dinosaurios

type Kit = typeof(builder())

-- Patas, cola y dientes que comparten casi todos.
local function fourLegs(b: Kit, x: number, front: number, back: number, w: number, skin: string, nail: string)
	for _, z in { front, back } do
		b.pair("ball", { w, 1.05, w }, { x, -0.95, z }, skin, { tag = "body" })
		b.pair("cyl", { w * 0.92, 0.3, w * 0.92 }, { x, -1.34, z }, skin, { tag = "body" })
		for i = -1, 1 do
			b.pair("ball", { 0.2, 0.18, 0.16 }, { x + i * w * 0.27, -1.4, z - w * 0.44 }, nail)
		end
	end
end
local function twoLegs(b: Kit, skin: string, foot: string, nail: string)
	b.pair("ball", { 0.8, 1.1, 1.05 }, { 0.62, -0.85, 0.25 }, skin, { tag = "body" })
	b.pair("ball", { 0.72, 0.36, 1.05 }, { 0.64, -1.32, -0.12 }, foot)
	for i = -1, 1 do
		b.pair("ball", { 0.2, 0.2, 0.3 }, { 0.64 + i * 0.22, -1.38, -0.62 }, nail)
	end
end
-- Cada tramo: ancho, alto en y, z
local function tail(b: Kit, skin: string, parts: { { number } })
	for _, q in parts do
		b.add("ball", { q[1], q[1] * 0.92, q[1] * 1.45 }, { 0, q[2], q[3] }, skin, { r = { 14, 0, 0 }, tag = "tail" })
	end
end
local function fangs(b: Kit, y: number, z: number, xs: { number })
	for _, x in xs do
		b.pair("wedge", { 0.17, 0.24, 0.12 }, { x, y, z + x * 0.45 }, WHITE, { r = { 180, 0, 0 } })
	end
end

-- Encoge un modelo sin levantarlo del suelo.
local function shrink(list: { Piece }, factor: number)
	for _, piece in list do
		-- Tablas nuevas: las piezas en pareja comparten la del tamaño.
		piece.s = { piece.s[1] * factor, piece.s[2] * factor, piece.s[3] * factor }
		piece.p = { piece.p[1] * factor, piece.p[2] * factor - 1.5 * (1 - factor), piece.p[3] * factor }
	end
end

do -- Rexito: cría de tiranosaurio con brazos diminutos
	local b = builder()
	local skin, dark, belly = "#FF8A5F", "#D4552F", "#FFE3B8"
	b.add("ball", { 1.8, 1.9, 1.9 }, { 0, -0.4, 0.25 }, skin, { tag = "body" })
	b.add("ball", { 1.3, 1.45, 0.8 }, { 0, -0.5, -0.42 }, belly)
	b.add("ball", { 2.05, 1.6, 1.8 }, { 0, 0.9, -0.2 }, skin, { tag = "body" })
	b.add("ball", { 1.6, 0.95, 1.25 }, { 0, 0.62, -1 }, skin, { tag = "body" })
	b.add("ball", { 1.4, 0.45, 1.05 }, { 0, 0.3, -0.98 }, belly)
	b.add("ball", { 1.2, 0.12, 0.3 }, { 0, 0.44, -1.5 }, "#7A2A1A")
	fangs(b, 0.34, -1.58, { 0.18, 0.46 })
	b.pair("ball", { 0.12, 0.14, 0.1 }, { 0.24, 0.86, -1.52 }, dark)
	b.eyes(0.62, 1.22, -0.86, 0.66, "#3E9B3A")
	b.pair("ball", { 0.24, 0.6, 0.24 }, { 0.82, -0.2, -0.55 }, skin, { r = { -55, 0, 12 }, tag = "body" })
	b.pair("ball", { 0.16, 0.16, 0.16 }, { 0.84, -0.08, -0.86 }, WHITE)
	twoLegs(b, skin, dark, WHITE)
	tail(b, skin, { { 1, -0.7, 1.15 }, { 0.68, -0.72, 1.75 }, { 0.4, -0.55, 2.2 } })
	for _, s in { { 1.62, 0.2, 10 }, { 1.45, 0.62, 40 }, { 0.35, 1.08, 65 }, { -0.1, 1.2, 80 } } do
		b.add("ball", { 0.9, 0.14, 0.3 }, { 0, s[1], s[2] }, dark, { r = { s[3], 0, 0 } })
	end
	Art["Rexito"] = b.list
end

do -- Huevosaurio: acaba de romper el cascarón
	local b = builder()
	local skin, dark, shell = "#7CCBFF", "#3F93D6", "#FFF4DC"
	b.add("ball", { 2.5, 2.5, 2.4 }, { 0, -0.5, 0.1 }, shell)
	for i = 0, 8 do -- borde roto
		local a = i / 9 * math.pi * 2
		b.add("block", { 0.62, 0.62, 0.12 }, { math.cos(a) * 1.06, 0.2, 0.1 + math.sin(a) * 1.02 }, shell, { r = { 0, 90 - math.deg(a), 45 } })
	end
	for _, s in { { 0.75, -0.35, -0.82, 0.5 }, { -0.55, -0.95, -0.78, 0.42 }, { -0.95, -0.2, -0.5, 0.36 }, { 0.2, -0.8, 1.16, 0.6 }, { 1.05, -0.7, 0.4, 0.46 } } do
		b.add("ball", { s[4], s[4], s[4] * 0.7 }, { s[1], s[2], s[3] }, "#FF9FB0")
	end
	b.add("ball", { 1.7, 1.5, 1.6 }, { 0, 0.35, 0.05 }, skin, { tag = "body" })
	b.add("ball", { 1.95, 1.6, 1.7 }, { 0, 1.05, -0.15 }, skin, { tag = "body" })
	b.add("ball", { 1.3, 0.8, 0.8 }, { 0, 0.75, -0.85 }, "#CFEEFF")
	b.pair("ball", { 0.1, 0.12, 0.08 }, { 0.18, 0.98, -1.22 }, dark)
	b.add("ball", { 0.6, 0.1, 0.16 }, { 0, 0.62, -1.23 }, "#2A5B8C")
	b.add("wedge", { 0.2, 0.18, 0.1 }, { 0, 0.52, -1.24 }, WHITE, { r = { 180, 0, 0 } })
	b.eyes(0.55, 1.22, -0.82, 0.68, "#7A4FE0")
	b.pair("ball", { 0.36, 0.24, 0.14 }, { 0.8, 0.8, -0.78 }, "#FF9FB0", { r = { 0, -35, 0 } })
	b.pair("ball", { 0.55, 0.36, 0.42 }, { 0.72, 0.28, -0.95 }, skin, { tag = "body" }) -- manos en el borde
	-- Sombrero de cáscara
	b.add("ball", { 1.35, 0.7, 1.3 }, { 0.12, 1.82, 0 }, shell, { r = { 0, 0, -10 } })
	b.add("ball", { 0.36, 0.2, 0.36 }, { 0.3, 2.08, -0.25 }, "#FF9FB0", { r = { 20, 0, -18 } })
	b.pair("ball", { 0.75, 0.42, 0.95 }, { 0.62, -1.3, -0.55 }, dark)
	tail(b, skin, { { 0.62, -0.95, 1.4 }, { 0.4, -0.85, 1.85 } })
	Art["Huevosaurio"] = b.list
end

do -- Triceratoncho: tres cuernos y una gola enorme
	local b = builder()
	local skin, dark, frill, horn = "#4FA3E8", "#2C6FB5", "#FFB04A", "#FFF6DC"
	b.add("ball", { 2.2, 1.75, 2.4 }, { 0, -0.35, 0.45 }, skin, { tag = "body" })
	b.add("ball", { 1.7, 1, 1.9 }, { 0, -0.72, 0.4 }, "#CFE8FF")
	fourLegs(b, 0.72, -0.35, 1.15, 0.72, skin, horn)
	-- Gola con botones en el borde
	b.add("ball", { 2.7, 2.3, 0.45 }, { 0, 0.85, -0.42 }, dark, { r = { 14, 0, 0 } })
	b.add("ball", { 2.25, 1.85, 0.45 }, { 0, 0.85, -0.5 }, frill, { r = { 14, 0, 0 } })
	for i = 0, 6 do
		local a = math.rad(-8 + i * 32.7)
		b.add("ball", { 0.34, 0.34, 0.3 }, { math.cos(a) * 1.28, 0.88 + math.sin(a) * 1.08, -0.42 + math.sin(a) * 0.26 }, horn)
	end
	b.add("ball", { 1.6, 1.35, 1.4 }, { 0, 0.4, -0.95 }, skin, { tag = "body" })
	b.add("ball", { 1.05, 0.8, 0.85 }, { 0, 0.05, -1.5 }, skin, { tag = "body" })
	b.add("ball", { 0.62, 0.55, 0.5 }, { 0, -0.02, -1.8 }, frill)
	b.eyes(0.5, 0.55, -1.42, 0.52, "#C45A1B")
	b.pair("ball", { 0.27, 1.15, 0.27 }, { 0.46, 1.25, -1.5 }, horn, { r = { -38, 0, -8 } })
	b.add("ball", { 0.26, 0.6, 0.26 }, { 0, 0.55, -1.8 }, horn, { r = { -25, 0, 0 } })
	b.pair("ball", { 0.3, 0.18, 0.12 }, { 0.62, 0.12, -1.55 }, "#FF9FB0", { r = { 0, -35, 0 } })
	for _, s in { { 0.7, 0.35, 0.6 }, { -0.6, 0.42, 0.9 }, { 0.1, 0.52, 0.55 } } do
		b.add("ball", { 0.5, 0.2, 0.5 }, { s[1], s[2], s[3] }, dark)
	end
	tail(b, skin, { { 0.75, -0.5, 1.75 }, { 0.48, -0.62, 2.2 } })
	Art["Triceratoncho"] = b.list
end

do -- Cuellilargo: cuello de jirafa
	local b = builder()
	local skin, dark, belly = "#B08CF5", "#7A52CC", "#F0E3FF"
	b.add("ball", { 2, 1.7, 2.3 }, { 0, -0.4, 0.55 }, skin, { tag = "body" })
	b.add("ball", { 1.6, 1, 1.8 }, { 0, -0.72, 0.5 }, belly)
	fourLegs(b, 0.62, -0.2, 1.25, 0.68, skin, WHITE)
	for _, n in { { 1.15, 0.05, -0.32 }, { 0.98, 0.5, -0.5 }, { 0.86, 0.95, -0.6 }, { 0.8, 1.4, -0.66 }, { 0.78, 1.8, -0.72 } } do
		b.add("ball", { n[1], n[1] * 1.05, n[1] }, { 0, n[2], n[3] }, skin, { tag = "body" })
	end
	b.add("ball", { 1.35, 1.1, 1.25 }, { 0, 2.3, -0.82 }, skin, { tag = "body" })
	b.add("ball", { 1.05, 0.68, 0.85 }, { 0, 2.08, -1.35 }, belly)
	b.pair("ball", { 0.1, 0.12, 0.08 }, { 0.18, 2.26, -1.74 }, dark)
	b.add("ball", { 0.55, 0.08, 0.14 }, { 0, 1.98, -1.75 }, "#4D2F85")
	b.eyes(0.44, 2.5, -1.22, 0.48, "#2FA36B")
	b.pair("ball", { 0.18, 0.4, 0.18 }, { 0.3, 2.92, -0.7 }, dark, { r = { 0, 0, -14 } })
	b.pair("ball", { 0.26, 0.26, 0.26 }, { 0.36, 3.12, -0.7 }, "#FFE066")
	for _, s in { { 0.62, 0.2, 0.5, 0.5 }, { -0.55, 0.28, 0.95, 0.6 }, { 0.15, 0.42, 0.5, 0.46 }, { 0.3, 0.85, -0.3, 0.34 }, { -0.2, 1.5, -0.38, 0.32 } } do
		b.add("ball", { s[4], s[4] * 0.6, s[4] }, { s[1], s[2], s[3] }, dark)
	end
	tail(b, skin, { { 0.8, -0.5, 1.85 }, { 0.5, -0.5, 2.35 }, { 0.3, -0.35, 2.75 } })
	shrink(b.list, 0.82)
	Art["Cuellilargo"] = b.list
end

do -- Estegochispa: placas que brillan
	local b = builder()
	local skin, dark, plate = "#2FBF9B", "#1B8069", "#FFD83B"
	b.add("ball", { 1.9, 1.85, 2.6 }, { 0, -0.25, 0.4 }, skin, { tag = "body" })
	b.add("ball", { 1.5, 1, 2 }, { 0, -0.7, 0.35 }, "#C9F5DF")
	fourLegs(b, 0.66, -0.4, 1.2, 0.68, skin, WHITE)
	b.add("ball", { 0.95, 0.95, 1 }, { 0, -0.1, -0.85 }, skin, { tag = "body" })
	b.add("ball", { 1.45, 1.2, 1.3 }, { 0, 0.2, -1.3 }, skin, { tag = "body" })
	b.add("ball", { 1.05, 0.65, 0.7 }, { 0, -0.05, -1.78 }, "#C9F5DF")
	b.pair("ball", { 0.1, 0.12, 0.08 }, { 0.18, 0.12, -2.1 }, dark)
	b.add("ball", { 0.55, 0.08, 0.14 }, { 0, -0.18, -2.1 }, "#12584A")
	b.eyes(0.46, 0.45, -1.72, 0.52, "#E0522B")
	-- Dos filas de rombos
	for i, q in { { 0.55, -0.55, 0.62 }, { 0.82, 0, 0.82 }, { 0.85, 0.6, 0.86 }, { 0.62, 1.2, 0.7 }, { 0.2, 1.7, 0.5 } } do
		b.pair("block", { 0.14, q[3], q[3] }, { 0.26, q[1] + 0.18, q[2] }, if i % 2 == 0 then "#FF9A2E" else plate, { r = { 45, 0, -14 }, m = "Neon" })
	end
	tail(b, skin, { { 0.95, -0.4, 1.65 }, { 0.62, -0.4, 2.15 }, { 0.42, -0.2, 2.55 } })
	b.pair("ball", { 0.16, 0.75, 0.16 }, { 0.32, 0.05, 2.5 }, WHITE, { r = { 20, 0, -55 }, tag = "tail" })
	b.pair("ball", { 0.16, 0.65, 0.16 }, { 0.28, 0.1, 2.8 }, WHITE, { r = { 40, 0, -50 }, tag = "tail" })
	Art["Estegochispa"] = b.list
end

do -- Anquilomazo: tanque con un mazo en la cola
	local b = builder()
	local skin, shell, spike = "#E0B062", "#8C5A34", "#FFF1CF"
	b.add("ball", { 2.5, 1.5, 2.6 }, { 0, -0.55, 0.35 }, skin, { tag = "body" })
	b.add("ball", { 2.7, 1.6, 2.7 }, { 0, -0.1, 0.45 }, shell)
	for row = -1, 1 do
		for i = 0, 3 do
			local z = -0.45 + i * 0.6
			local y = 0.62 - math.abs(z - 0.45) ^ 2 * 0.36 - math.abs(row) * 0.2
			b.add("ball", { 0.55, 0.32, 0.55 }, { row * 0.75, y, z }, "#B57A48", { r = { (z - 0.45) * 28, 0, -row * 28 } })
			b.add("ball", { 0.2, 0.42, 0.2 }, { row * 0.82, y + 0.18, z }, spike, { r = { (z - 0.45) * 28, 0, -row * 28 } })
		end
	end
	for i = 0, 3 do
		b.pair("ball", { 0.75, 0.24, 0.32 }, { 1.38 - math.abs(i - 1.5) * 0.1, -0.35, -0.45 + i * 0.6 }, spike, { r = { 0, 0, 12 } })
	end
	fourLegs(b, 0.82, -0.4, 1.2, 0.66, skin, spike)
	b.add("ball", { 1.6, 1.2, 1.3 }, { 0, 0, -1.2 }, skin, { tag = "body" })
	b.add("ball", { 1.55, 0.6, 1.1 }, { 0, 0.42, -1.1 }, shell)
	b.add("ball", { 1.1, 0.65, 0.7 }, { 0, -0.25, -1.68 }, skin, { tag = "body" })
	b.pair("ball", { 0.1, 0.12, 0.08 }, { 0.2, -0.08, -2.02 }, "#6B4326")
	b.add("ball", { 0.62, 0.08, 0.14 }, { 0, -0.36, -2 }, "#6B4326")
	b.eyes(0.48, 0.14, -1.66, 0.5, "#3A8FD9")
	b.pair("ball", { 0.6, 0.28, 0.32 }, { 0.92, 0.4, -0.95 }, spike, { r = { 0, 0, 28 } })
	b.pair("ball", { 0.5, 0.24, 0.28 }, { 0.88, -0.2, -0.95 }, spike, { r = { 0, 0, -18 } })
	tail(b, skin, { { 0.7, -0.45, 1.85 }, { 0.5, -0.4, 2.3 } })
	b.pair("ball", { 0.95, 0.75, 0.95 }, { 0.32, -0.3, 2.75 }, shell, { tag = "tail" })
	b.pair("ball", { 0.36, 0.3, 0.3 }, { 0.8, -0.3, 2.8 }, spike, { tag = "tail" })
	Art["Anquilomazo"] = b.list
end

do -- Velocirrayo: el más rápido, con plumas y rayas de luz
	local b = builder()
	local skin, dark, glow = "#E8407E", "#9C1F52", "#5CF2FF"
	b.add("ball", { 1.35, 1.4, 2 }, { 0, -0.15, 0.2 }, skin, { r = { -18, 0, 0 }, tag = "body" })
	b.add("ball", { 0.95, 1.05, 1.1 }, { 0, -0.3, -0.35 }, "#FFD6E6", { r = { -18, 0, 0 } })
	b.add("ball", { 0.85, 1.25, 0.85 }, { 0, 0.55, -0.72 }, skin, { r = { -18, 0, 0 }, tag = "body" })
	b.add("ball", { 1.45, 1.15, 1.35 }, { 0, 1.2, -0.95 }, skin, { tag = "body" })
	b.add("ball", { 0.95, 0.6, 1.25 }, { 0, 1, -1.6 }, skin, { tag = "body" })
	b.add("ball", { 0.8, 0.1, 0.9 }, { 0, 0.86, -1.78 }, "#5A1030")
	fangs(b, 0.78, -2.12, { 0.12, 0.3 })
	b.pair("ball", { 0.1, 0.1, 0.08 }, { 0.16, 1.16, -2.16 }, dark)
	b.eyes(0.46, 1.42, -1.42, 0.56, "#FFC400")
	for i, q in { { 1.95, -0.8, 5 }, { 1.92, -0.45, 38 }, { 1.68, -0.18, 66 } } do
		b.add("ball", { 0.2, 0.85, 0.34 }, { 0, q[1], q[2] }, if i == 2 then "#FFE53B" else glow, { r = { q[3], 0, 0 }, m = "Neon" })
	end
	-- Brazos con plumas
	b.pair("ball", { 0.32, 0.85, 0.36 }, { 0.72, 0.05, -0.55 }, skin, { r = { -40, 0, 18 }, tag = "body" })
	for i = 0, 2 do
		b.pair("ball", { 0.95 - i * 0.12, 0.26, 0.12 }, { 1.12, 0.25 - i * 0.26, -0.45 + i * 0.16 }, if i == 1 then "#FFE53B" else glow, { r = { 0, 20, 24 - i * 22 }, tag = "wing" })
	end
	twoLegs(b, skin, dark, WHITE)
	b.pair("ball", { 0.16, 0.42, 0.3 }, { 0.64, -1.08, -0.62 }, WHITE, { r = { 35, 0, 0 } }) -- garra
	for i = 0, 2 do
		b.pair("block", { 0.07, 0.5, 0.15 }, { 0.62, 0.08 - i * 0.05, 0.02 + i * 0.36 }, glow, { r = { 18, 0, 18 }, m = "Neon" })
	end
	tail(b, skin, { { 0.72, -0.05, 1.25 }, { 0.5, 0.05, 1.8 }, { 0.34, 0.2, 2.25 } })
	for i = -1, 1 do
		b.add("ball", { 0.24, 0.1, 0.9 }, { i * 0.22, 0.35, 2.7 }, if i == 0 then "#FFE53B" else glow, { r = { 10, i * 22, 0 }, m = "Neon", tag = "tail" })
	end
	Art["Velocirrayo"] = b.list
end

do -- Pterotrueno: volador de tormenta
	local b = builder()
	local skin, dark, sail, bolt = "#4668E8", "#2B3FA6", "#8FB2FF", "#FFE53B"
	b.add("ball", { 1.4, 1.65, 1.5 }, { 0, -0.2, 0.15 }, skin, { tag = "body" })
	b.add("ball", { 1, 1.2, 0.7 }, { 0, -0.28, -0.42 }, "#DCE6FF")
	b.add("ball", { 1.35, 1.2, 1.25 }, { 0, 0.95, -0.2 }, skin, { tag = "body" })
	b.add("ball", { 0.6, 0.42, 1.5 }, { 0, 0.8, -1.15 }, "#FFB02E")
	b.add("ball", { 0.44, 0.24, 1.15 }, { 0, 0.58, -1 }, "#E5881A")
	b.eyes(0.42, 1.08, -0.72, 0.54, "#FF5A3C")
	-- Cresta hacia atrás con un rayo
	b.add("ball", { 0.3, 0.55, 1.5 }, { 0, 1.55, 0.55 }, dark, { r = { 32, 0, 0 } })
	b.add("block", { 0.34, 0.14, 0.6 }, { 0, 1.5, 0.35 }, bolt, { r = { 32, 0, 0 }, m = "Neon" })
	b.add("block", { 0.34, 0.14, 0.5 }, { 0, 1.85, 0.85 }, bolt, { r = { 32, 0, 0 }, m = "Neon" })
	-- Alas: hueso y tres paños
	b.pair("ball", { 1.9, 0.3, 0.32 }, { 1.45, 0.62, 0.1 }, skin, { r = { 0, 0, 22 }, tag = "wing" })
	b.pair("ball", { 1.5, 0.24, 0.26 }, { 2.75, 0.62, 0.2 }, skin, { r = { 0, 0, -28 }, tag = "wing" })
	for i, q in { { 1, 0.05, 1.25, -10 }, { 1.75, 0.12, 1.45, 0 }, { 2.5, 0.12, 1.1, 14 } } do
		b.pair("ball", { 0.95, q[3], 0.12 }, { q[1], q[2], 0.2 }, if i == 2 then "#6F92FF" else sail, { r = { 0, 0, q[4] }, tag = "wing" })
	end
	b.pair("block", { 0.12, 0.45, 0.16 }, { 1.68, 0.3, 0.2 }, bolt, { r = { 0, 0, 25 }, m = "Neon", tag = "wing" })
	b.pair("block", { 0.12, 0.45, 0.16 }, { 1.74, -0.05, 0.2 }, bolt, { r = { 0, 0, -25 }, m = "Neon", tag = "wing" })
	b.pair("ball", { 0.36, 0.6, 0.4 }, { 0.36, -1.02, 0.05 }, skin, { tag = "body" })
	b.pair("ball", { 0.46, 0.2, 0.7 }, { 0.36, -1.38, -0.15 }, "#FFB02E")
	tail(b, skin, { { 0.5, -0.65, 1 }, { 0.32, -0.62, 1.4 } })
	b.add("block", { 0.12, 0.5, 0.5 }, { 0, -0.52, 1.8 }, bolt, { r = { 45, 0, 0 }, m = "Neon", tag = "tail" })
	shrink(b.list, 0.8)
	Art["Pterotrueno"] = b.list
end

do -- Espinorrey: rey con vela en la espalda
	local b = builder()
	local skin, dark, sail, gold = "#15807A", "#0C5450", "#FF5F3A", "#FFD21F"
	b.add("ball", { 1.8, 1.8, 2.3 }, { 0, -0.3, 0.3 }, skin, { tag = "body" })
	b.add("ball", { 1.3, 1.4, 0.95 }, { 0, -0.45, -0.5 }, "#F7E3B0")
	b.add("ball", { 1.5, 1.25, 1.4 }, { 0, 0.75, -0.65 }, skin, { tag = "body" })
	-- Morro de cocodrilo
	b.add("ball", { 1.05, 0.6, 1.8 }, { 0, 0.68, -1.55 }, skin, { tag = "body" })
	b.add("ball", { 0.92, 0.34, 1.55 }, { 0, 0.36, -1.45 }, "#F7E3B0")
	b.add("ball", { 0.95, 0.12, 1.6 }, { 0, 0.5, -1.52 }, "#4A1522")
	fangs(b, 0.42, -2.28, { 0.12, 0.3 })
	b.pair("ball", { 0.12, 0.12, 0.1 }, { 0.2, 0.92, -2.25 }, dark)
	b.eyes(0.52, 1.08, -1.12, 0.6, "#FFC400")
	-- Vela en abanico
	for i = 0, 6 do
		local a = -62 + i * 20
		local h = 2.1 - math.abs(i - 2.7) * 0.22
		local rad = math.rad(a)
		b.add("ball", { 0.16, h, 0.62 }, { 0, 0.35 + math.cos(rad) * h * 0.45, 0.45 + math.sin(rad) * h * 0.45 }, if i % 2 == 0 then sail else "#FFA03A", { r = { a, 0, 0 } })
		b.add("ball", { 0.2, 0.26, 0.2 }, { 0, 0.35 + math.cos(rad) * h * 0.94, 0.45 + math.sin(rad) * h * 0.94 }, gold, { m = "Neon" })
	end
	-- Corona
	b.add("cyl", { 0.85, 0.22, 0.85 }, { 0, 1.42, -0.75 }, gold, { m = "Metal" })
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2 - math.pi / 2
		b.add("ball", { 0.18, 0.42, 0.18 }, { math.cos(a) * 0.36, 1.66, -0.75 + math.sin(a) * 0.36 }, gold, { m = "Metal" })
	end
	b.add("ball", { 0.2, 0.2, 0.14 }, { 0, 1.44, -1.18 }, "#FF3B5C", { m = "Neon" })
	b.pair("ball", { 0.34, 0.85, 0.36 }, { 0.92, -0.3, -0.55 }, skin, { r = { -45, 0, 14 }, tag = "body" })
	b.pair("ball", { 0.24, 0.2, 0.34 }, { 0.98, -0.02, -0.98 }, gold)
	twoLegs(b, skin, dark, gold)
	tail(b, skin, { { 1, -0.5, 1.45 }, { 0.7, -0.5, 2.05 }, { 0.44, -0.35, 2.55 } })
	Art["Espinorrey"] = b.list
end

do -- Magmarex: tiranosaurio de lava
	local b = builder()
	local skin, dark, lava, hot = "#4A343A", "#2A1D22", "#FF6A13", "#FFC043"
	b.add("ball", { 2, 2, 2.1 }, { 0, -0.3, 0.3 }, skin, { m = "Basalt", tag = "body" })
	b.add("ball", { 1.2, 1.35, 0.8 }, { 0, -0.4, -0.5 }, lava, { m = "Neon" })
	for i = 0, 2 do
		b.add("block", { 1.3 - i * 0.16, 0.13, 0.4 }, { 0, -0.02 - i * 0.38, -0.78 + i * 0.03 }, dark, { m = "Basalt" })
	end
	b.add("ball", { 2.2, 1.6, 1.9 }, { 0, 1, -0.25 }, skin, { m = "Basalt", tag = "body" })
	b.add("ball", { 1.75, 0.9, 1.4 }, { 0, 0.85, -1.1 }, skin, { m = "Basalt", tag = "body" })
	b.add("ball", { 1.5, 0.5, 1.2 }, { 0, 0.42, -1.02 }, lava, { m = "Neon" }) -- boca encendida
	b.add("ball", { 1.6, 0.42, 1.2 }, { 0, 0.18, -0.95 }, dark, { m = "Basalt" })
	fangs(b, 0.5, -1.72, { 0.2, 0.5 })
	b.pair("ball", { 0.2, 0.16, 0.14 }, { 0.3, 1.02, -1.74 }, hot, { m = "Neon" })
	b.eyes(0.64, 1.32, -0.98, 0.64, "#FF4B1F")
	b.pair("ball", { 0.32, 1, 0.32 }, { 0.92, 1.85, 0 }, dark, { r = { 12, 0, -32 }, m = "Basalt" })
	b.pair("ball", { 0.22, 0.4, 0.22 }, { 1.16, 2.26, 0.08 }, hot, { r = { 12, 0, -32 }, m = "Neon" })
	-- Grietas y lomo de fuego
	for _, c in { { 0.92, 0.1, 0.1, 25 }, { 0.96, -0.35, 0.55, -30 }, { 0.8, 0.3, 0.75, 40 } } do
		b.pair("block", { 0.1, 0.6, 0.12 }, { c[1], c[2], c[3] }, lava, { r = { c[4], 0, 12 }, m = "Neon" })
	end
	for i, q in { { 1.85, 0.05, 8, 0.75 }, { 1.6, 0.6, 42, 0.8 }, { 0.75, 1.15, 55, 0.95 }, { 0.2, 1.42, 72, 0.75 } } do
		b.add("ball", { 0.26, q[4], 0.42 }, { 0, q[1], q[2] }, if i % 2 == 0 then hot else lava, { r = { q[3], 0, 0 }, m = "Neon" })
	end
	b.pair("ball", { 0.3, 0.7, 0.3 }, { 0.98, -0.1, -0.6 }, skin, { r = { -50, 0, 12 }, m = "Basalt", tag = "body" })
	b.pair("ball", { 0.2, 0.2, 0.26 }, { 1, 0.1, -0.94 }, hot, { m = "Neon" })
	twoLegs(b, skin, dark, hot)
	tail(b, skin, { { 1.05, -0.55, 1.4 }, { 0.74, -0.55, 2 }, { 0.46, -0.4, 2.5 } })
	b.add("ball", { 0.5, 0.7, 0.5 }, { 0, -0.15, 2.85 }, lava, { m = "Neon", tag = "tail" })
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		b.add("block", { 0.18, 0.18, 0.18 }, { math.cos(a) * 1.8, 0.4 + (i % 3) * 0.7, math.sin(a) * 1.5 }, if i % 2 == 0 then hot else lava, { r = { 45, 45, 0 }, m = "Neon", tag = "float" })
	end
	Art["Magmarex"] = b.list
end

return Art
