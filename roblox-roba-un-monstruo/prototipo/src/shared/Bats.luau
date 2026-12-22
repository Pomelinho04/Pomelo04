--!strict
-- Bates y cajas. Las skins solo cambian el aspecto y los efectos: todas pegan igual.
-- Bate vertical, con la empuñadura abajo. Centro en (0, 0, 0), unos 4 studs de alto.

type Piece = { k: string, s: { number }, p: { number }, r: { number }?, c: string, m: string?, t: number? }
export type Item = { Name: string, Rarity: string, Color: string, Color2: string, Pieces: { Piece } }

type Rarity = { Label: string, Color: string, Trail: number, Particles: number, Light: number, Burst: number, Wave: number }

local Bats = {}

Bats.RarityOrder = { "Comun", "Raro", "Epico", "Legendario", "Mitico" }
-- Particles: por segundo. Burst: al acertar. Wave: onda expansiva al acertar.
Bats.Rarities = {
	Comun = { Label = "Común", Color = "#B8C0CC", Trail = 0.12, Particles = 0, Light = 0, Burst = 8, Wave = 0 },
	Raro = { Label = "Raro", Color = "#4FA8FF", Trail = 0.18, Particles = 5, Light = 0, Burst = 18, Wave = 0 },
	Epico = { Label = "Épico", Color = "#C77DFF", Trail = 0.24, Particles = 14, Light = 8, Burst = 32, Wave = 0 },
	Legendario = { Label = "Legendario", Color = "#FFB52E", Trail = 0.32, Particles = 28, Light = 13, Burst = 55, Wave = 12 },
	Mitico = { Label = "Mítico", Color = "#FF4B8B", Trail = 0.45, Particles = 45, Light = 18, Burst = 90, Wave = 20 },
} :: { [string]: Rarity }

Bats.Default = "Madera"
Bats.Order = {} :: { string }
Bats.Items = {} :: { [string]: Item }

local function item(id: string, name: string, rarity: string, color: string, color2: string, pieces: { Piece })
	table.insert(Bats.Order, id)
	Bats.Items[id] = { Name = name, Rarity = rarity, Color = color, Color2 = color2, Pieces = pieces }
end

-- Bate clásico con los colores y materiales que se pidan, más los adornos extra.
local function classic(body: string, band: string, grip: string, material: string?, bandMaterial: string?, extra: { Piece }?): { Piece }
	local list: { Piece } = {
		{ k = "ball", s = { 0.62, 0.3, 0.62 }, p = { 0, -1.95, 0 }, c = band, m = bandMaterial },
		{ k = "cyl", s = { 0.36, 1.3, 0.36 }, p = { 0, -1.3, 0 }, c = grip, m = "Fabric" },
		{ k = "cyl", s = { 0.42, 0.12, 0.42 }, p = { 0, -0.65, 0 }, c = band, m = bandMaterial },
		{ k = "cyl", s = { 0.46, 0.7, 0.46 }, p = { 0, -0.3, 0 }, c = body, m = material },
		{ k = "cyl", s = { 0.58, 0.6, 0.58 }, p = { 0, 0.3, 0 }, c = body, m = material },
		{ k = "cyl", s = { 0.72, 1.4, 0.72 }, p = { 0, 1.2, 0 }, c = body, m = material },
		{ k = "ball", s = { 0.72, 0.4, 0.72 }, p = { 0, 1.9, 0 }, c = body, m = material },
		{ k = "cyl", s = { 0.75, 0.14, 0.75 }, p = { 0, 1.55, 0 }, c = band, m = bandMaterial },
		{ k = "cyl", s = { 0.75, 0.14, 0.75 }, p = { 0, 0.85, 0 }, c = band, m = bandMaterial },
	}
	for _, piece in extra or {} do
		table.insert(list, piece)
	end
	return list
end

-- Reparte copias de una pieza alrededor del bate.
local function around(count: number, height: number, radius: number, make: (number) -> Piece): { Piece }
	local list = {}
	for i = 0, count - 1 do
		local a = i / count * math.pi * 2
		local piece = make(i)
		piece.p = { math.cos(a) * radius, height + piece.p[2], math.sin(a) * radius }
		local r = piece.r or { 0, 0, 0 }
		piece.r = { r[1], -math.deg(a), r[3] }
		table.insert(list, piece)
	end
	return list
end

local function join(...: { Piece }): { Piece }
	local list = {}
	for _, part in { ... } do
		for _, piece in part do
			table.insert(list, piece)
		end
	end
	return list
end

item("Madera", "Bate de madera", "Comun", "#D9A566", "#E5484D", classic("#D9A566", "#E5484D", "#2C2C36", "Wood"))
item("Chicle", "Bate de chicle", "Comun", "#FF8AC2", "#FFFFFF", classic("#FF8AC2", "#FFFFFF", "#D94F92"))
item("Marino", "Bate marino", "Comun", "#3F7BD9", "#FFE066", classic("#3F7BD9", "#FFE066", "#1E3B73"))
item("Selva", "Bate de la selva", "Comun", "#5DBB55", "#3E6B35", classic("#5DBB55", "#3E6B35", "#4B3B30", "Grass"))

item("Zanahoria", "Zanahoria gigante", "Raro", "#FF8A2B", "#5DBB55", join({
	{ k = "ball", s = { 0.5, 1.6, 0.5 }, p = { 0, -1.35, 0 }, c = "#FF9B45" },
	{ k = "ball", s = { 0.8, 2.4, 0.8 }, p = { 0, -0.3, 0 }, c = "#FF8A2B" },
	{ k = "ball", s = { 1.05, 2.1, 1.05 }, p = { 0, 0.7, 0 }, c = "#FF8A2B" },
	{ k = "ball", s = { 0.24, 1.5, 0.24 }, p = { 0, 2.2, 0 }, c = "#5DBB55" },
}, around(4, 2.05, 0.28, function() return { k = "ball", s = { 0.22, 1.2, 0.22 }, p = { 0, 0, 0 }, r = { 0, 0, -28 }, c = "#74CB62" } end)))
item("Hueso", "Hueso de dinosaurio", "Raro", "#F4EBD9", "#BFAE8E", {
	{ k = "cyl", s = { 0.5, 3, 0.5 }, p = { 0, 0, 0 }, c = "#F4EBD9" },
	{ k = "ball", s = { 0.75, 0.75, 0.7 }, p = { 0.32, 1.65, 0 }, c = "#F4EBD9" },
	{ k = "ball", s = { 0.75, 0.75, 0.7 }, p = { -0.32, 1.65, 0 }, c = "#F4EBD9" },
	{ k = "ball", s = { 0.6, 0.6, 0.55 }, p = { 0.25, -1.65, 0 }, c = "#F4EBD9" },
	{ k = "ball", s = { 0.6, 0.6, 0.55 }, p = { -0.25, -1.65, 0 }, c = "#F4EBD9" },
	{ k = "cyl", s = { 0.54, 0.5, 0.54 }, p = { 0, -1, 0 }, c = "#BFAE8E", m = "Fabric" },
})
item("Pescado", "Pescado fresco", "Raro", "#5FC9E8", "#FFFFFF", {
	{ k = "ball", s = { 1, 2.8, 0.7 }, p = { 0, 0.7, 0 }, c = "#5FC9E8" },
	{ k = "ball", s = { 0.7, 2.2, 0.72 }, p = { 0.16, 0.65, 0 }, c = "#E8F8FF" },
	{ k = "cyl", s = { 0.36, 1.2, 0.36 }, p = { 0, -1.05, 0 }, c = "#3FA3C4" },
	{ k = "ball", s = { 0.4, 1, 0.2 }, p = { 0.32, -1.75, 0 }, r = { 0, 0, 35 }, c = "#3FA3C4" },
	{ k = "ball", s = { 0.4, 1, 0.2 }, p = { -0.32, -1.75, 0 }, r = { 0, 0, -35 }, c = "#3FA3C4" },
	{ k = "ball", s = { 0.3, 0.3, 0.8 }, p = { -0.12, 1.5, 0 }, c = "#FFFFFF" },
	{ k = "ball", s = { 0.16, 0.16, 0.86 }, p = { -0.12, 1.52, 0 }, c = "#1B1622" },
	{ k = "ball", s = { 0.5, 0.9, 0.16 }, p = { -0.52, 0.7, 0 }, r = { 0, 0, 25 }, c = "#3FA3C4" },
})

item("Trueno", "Bate del trueno", "Epico", "#FFE53B", "#8B4FE0", classic("#5B2AA8", "#FFE53B", "#2D1759", "Metal", "Neon",
	around(3, 1.2, 0.42, function() return { k = "block", s = { 0.12, 1, 0.2 }, p = { 0, 0, 0 }, r = { 0, 0, 14 }, c = "#FFE53B", m = "Neon" } end)))
item("Cristal", "Bate de cristal", "Epico", "#5CFFE4", "#7C9BFF", classic("#8FF5E6", "#7C9BFF", "#33507A", "Glass", "Neon",
	around(5, 1.35, 0.4, function(i) return { k = "block", s = { 0.2, 0.7 + (i % 2) * 0.3, 0.2 }, p = { 0, 0, 0 }, r = { 0, 0, -32 }, c = "#5CFFE4", m = "Neon" } end)))

item("Lava", "Bate de lava", "Legendario", "#FF6A13", "#FFD21F", classic("#3B2B2B", "#FF6A13", "#1E1616", "Basalt", "Neon", join(
	around(4, 1.2, 0.35, function() return { k = "block", s = { 0.1, 1.2, 0.14 }, p = { 0, 0, 0 }, r = { 0, 0, 8 }, c = "#FFA031", m = "Neon" } end),
	around(6, 1.95, 0.3, function(i) return { k = "ball", s = { 0.26, 0.8 + (i % 2) * 0.35, 0.26 }, p = { 0, 0.1, 0 }, r = { 0, 0, -18 }, c = if i % 2 == 0 then "#FF6A13" else "#FFD21F", m = "Neon" } end)
)))
item("Glacial", "Bate glacial", "Legendario", "#9BE8FF", "#FFFFFF", classic("#BDEFFF", "#FFFFFF", "#2F6FA8", "Ice", "Neon", join(
	around(6, 1.75, 0.42, function() return { k = "ball", s = { 0.2, 0.95, 0.2 }, p = { 0, 0, 0 }, r = { 0, 0, -48 }, c = "#E6FBFF", m = "Neon" } end),
	around(4, 0.75, 0.42, function() return { k = "ball", s = { 0.17, 0.7, 0.17 }, p = { 0, 0, 0 }, r = { 0, 0, -48 }, c = "#9BE8FF", m = "Neon" } end)
)))

item("Galaxia", "Bate de la galaxia", "Mitico", "#7A5CFF", "#FF4BD8", classic("#1C1240", "#FF4BD8", "#0E0922", "SmoothPlastic", "Neon", join(
	around(10, 1.2, 0.36, function(i) return { k = "ball", s = { 0.1, 0.1, 0.1 }, p = { 0, (i * 0.37) % 1.3 - 0.65, 0 }, c = if i % 3 == 0 then "#5CFFE4" else "#FFFFFF", m = "Neon" } end),
	around(12, 1.25, 0.85, function(i) return { k = "ball", s = { 0.16, 0.16, 0.16 }, p = { 0, math.sin(i / 12 * math.pi * 2) * 0.3, 0 }, c = if i % 2 == 0 then "#FFD21F" else "#7A5CFF", m = "Neon" } end),
	{ { k = "ball", s = { 0.6, 0.6, 0.6 }, p = { 0, 2.35, 0 }, c = "#B388FF", m = "Neon" } :: Piece }
)))
item("PomeloReal", "Cetro del Pomelo", "Mitico", "#FF8A5C", "#FFD21F", join({
	{ k = "ball", s = { 0.5, 0.5, 0.5 }, p = { 0, -2, 0 }, c = "#FF4B8B", m = "Neon" },
	{ k = "cyl", s = { 0.34, 2.8, 0.34 }, p = { 0, -0.6, 0 }, c = "#FFD21F", m = "Metal" },
	{ k = "cyl", s = { 0.42, 1, 0.42 }, p = { 0, -1.25, 0 }, c = "#7A2F45", m = "Fabric" },
	{ k = "ball", s = { 0.95, 0.4, 0.95 }, p = { 0, 0.75, 0 }, c = "#FFD21F", m = "Metal" },
	{ k = "ball", s = { 1.5, 1.45, 1.5 }, p = { 0, 1.5, 0 }, c = "#FF8A5C", m = "Neon" },
	{ k = "ball", s = { 0.85, 0.14, 0.4 }, p = { 0.35, 2.3, 0 }, r = { 0, 0, 25 }, c = "#5DBB55" },
	{ k = "cyl", s = { 0.14, 0.4, 0.14 }, p = { 0, 2.3, 0 }, c = "#7A4B2A" },
}, around(6, 1, 0.72, function() return { k = "block", s = { 0.14, 0.75, 0.3 }, p = { 0, 0, 0 }, r = { 0, 0, -10 }, c = "#FFD21F", m = "Metal" } end)))

-- Weights: % de cada rareza, en el orden de RarityOrder.
Bats.Crates = {
	{ Name = "Caja básica", Cost = 1000, Color = "#A9713F", Trim = "#6B4529", Weights = { 75, 22, 3, 0, 0 } },
	{ Name = "Caja brillante", Cost = 10000, Color = "#4FA8FF", Trim = "#E8F4FF", Weights = { 25, 50, 21, 4, 0 } },
	{ Name = "Caja legendaria", Cost = 1000000, Color = "#7A3FD1", Trim = "#FFD21F", Weights = { 0, 0, 45, 45, 10 } },
}
Bats.DuplicateRefund = 0.25 -- parte del precio que vuelve si sale repetido

-- Los dos sorteos van de 0 a 1 (sin incluir el 1).
function Bats.roll(crate: { Weights: { number } }, rarityRoll: number, itemRoll: number): string
	local left, rarity = rarityRoll * 100, ""
	for i, weight in crate.Weights do
		if weight > 0 then
			rarity = Bats.RarityOrder[i]
			if left < weight then
				break
			end
			left -= weight
		end
	end
	local options = {}
	for _, id in Bats.Order do
		if Bats.Items[id].Rarity == rarity then
			table.insert(options, id)
		end
	end
	return options[math.floor(itemRoll * #options) + 1]
end

function Bats.odds(crate: { Weights: { number } }): string
	local parts: { string } = {}
	for i, weight in crate.Weights do
		if weight > 0 then
			table.insert(parts, Bats.Rarities[Bats.RarityOrder[i]].Label .. " " .. weight .. " %")
		end
	end
	return table.concat(parts, " · ")
end

return Bats
