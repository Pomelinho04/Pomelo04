-- El dibujo de cada bicho: una lista de piezas (solo datos).
-- Miran hacia -Z, con los pies en Y = 0. La primera pieza es el cuerpo, centrada en Y = 2.6.
local Criaturas = require(script.Parent.Criaturas)

local NEGRO, BLANCO, ROSA = { 25, 22, 32 }, { 255, 255, 255 }, { 250, 130, 130 }
local CREMA, MARRON = { 255, 238, 200 }, { 120, 75, 45 }

-- p(tam, pos, color, rot, forma, material): añade una pieza
-- par(...): igual, pero dos piezas simétricas a los lados
local dibujos = {}

local function cara(p, par, y, z, sep, tam)
	par({ 0.75 * tam, 0.95 * tam, 0.35 }, { sep, y, z }, BLANCO)
	par({ 0.45 * tam, 0.6 * tam, 0.3 }, { sep, y, z - 0.12 }, NEGRO)
	par({ 0.17 * tam, 0.2 * tam, 0.15 }, { sep + 0.08, y + 0.15 * tam, z - 0.25 }, BLANCO)
end

-- Ratón con orejas redondas, bigotes y cola de enchufe
function dibujos.chispacho(p, par, c)
	p({ 2.7, 3, 2.4 }, { 0, 2.6, 0.3 }, c)
	p({ 2, 2.2, 1 }, { 0, 2.4, -0.55 }, CREMA)
	p({ 3.2, 2.7, 2.7 }, { 0, 4.6, 0 }, c)
	par({ 1.7, 1.7, 0.5 }, { 1.45, 6.1, 0.2 }, c, { 0, 0, -0.3 })
	par({ 1.1, 1.1, 0.35 }, { 1.45, 6.1, 0 }, ROSA, { 0, 0, -0.3 })
	cara(p, par, 4.8, -1.2, 0.72, 1)
	p({ 1.3, 0.9, 1 }, { 0, 4.05, -1.25 }, CREMA)
	p({ 0.45, 0.35, 0.35 }, { 0, 4.35, -1.75 }, ROSA)
	for _, a in { -0.15, 0.15 } do
		par({ 1.2, 0.07, 0.07 }, { 1.15, 4.05 + a, -1.4 }, NEGRO, { 0, 0, a }, "caja")
	end
	par({ 0.8, 1.3, 0.8 }, { 1.35, 2.9, -0.5 }, c, { 0.6, 0, 0.4 })
	par({ 1.1, 0.7, 1.7 }, { 0.8, 0.8, -0.4 }, c)
	-- Cable y enchufe
	p({ 0.3, 0.3, 2 }, { 0, 1.9, 2.1 }, NEGRO, { -0.5, 0, 0 }, "caja")
	p({ 0.3, 1.6, 0.3 }, { 0, 3.1, 3 }, NEGRO, nil, "caja")
	p({ 1.2, 0.9, 0.8 }, { 0, 4.2, 3 }, { 90, 200, 255 }, nil, "caja")
	par({ 0.18, 0.7, 0.3 }, { 0.3, 4.9, 3 }, { 255, 255, 140 }, nil, "caja", "neon")
end

function dibujos.voltacho(p, par, c)
	dibujos.chispacho(p, par, c)
	-- Tupé eléctrico y guantes de goma
	for i, x in { -0.7, 0, 0.7 } do
		p({ 0.45, 1.7 - math.abs(x), 0.45 }, { x, 6.4, -0.3 }, { 255, 250, 130 }, { 0, 0, -x * 0.6 }, "caja", "neon")
	end
	par({ 1.1, 1.1, 1.1 }, { 1.6, 2.4, -1 }, { 90, 200, 255 })
end

-- Lagarto a dos patas con un mechero en la cola
function dibujos.mecherito(p, par, c)
	p({ 2.4, 3.2, 2.2 }, { 0, 2.6, 0.2 }, c)
	p({ 1.7, 2.6, 1 }, { 0, 2.4, -0.55 }, CREMA)
	p({ 2.5, 2.1, 2.3 }, { 0, 4.8, -0.1 }, c)
	p({ 2, 1.1, 1.9 }, { 0, 4.35, -1.2 }, c)
	par({ 0.15, 0.15, 0.15 }, { 0.3, 4.6, -2.1 }, NEGRO)
	cara(p, par, 5.3, -0.95, 0.75, 0.95)
	for i = 0, 3 do
		p({ 0.3, 0.8, 0.8 }, { 0, 5.9 - i * 1.05, 0.5 + math.min(i, 1.7) * 0.5 }, { 120, 60, 150 }, { 0.8, 0, 0 }, "caja")
	end
	par({ 0.65, 1.5, 0.65 }, { 1.25, 2.9, -0.5 }, c, { 0.7, 0, 0.4 })
	par({ 1.1, 1.5, 1.6 }, { 0.8, 0.8, -0.1 }, c)
	p({ 1, 1, 2.4 }, { 0, 1.5, 1.9 }, c, { -0.2, 0, 0 })
	p({ 0.7, 0.7, 1.8 }, { 0, 2.1, 3 }, c, { -0.7, 0, 0 })
	-- El mechero
	p({ 0.8, 1.2, 0.5 }, { 0, 3.1, 3.6 }, { 60, 180, 190 }, nil, "caja")
	p({ 0.6, 0.3, 0.45 }, { 0, 3.8, 3.6 }, { 190, 190, 200 }, nil, "caja")
	p({ 0.7, 1.3, 0.7 }, { 0, 4.5, 3.6 }, { 255, 140, 40 }, nil, nil, "neon")
	p({ 0.4, 0.7, 0.8 }, { 0, 4.3, 3.6 }, { 255, 235, 120 }, nil, nil, "neon")
end

function dibujos.dragonazo(p, par, c)
	dibujos.mecherito(p, par, c)
	par({ 0.4, 1.5, 0.4 }, { 0.7, 6.2, 0.5 }, CREMA, { -0.5, 0, -0.35 })
	-- Alas de murciélago
	par({ 2.6, 0.3, 0.3 }, { 2, 4.6, 1.2 }, { 120, 60, 150 }, { 0, 0, 0.6 }, "caja")
	for i = 0, 2 do
		par({ 1, 2.4 - i * 0.4, 0.15 }, { 1.4 + i * 0.85, 3.7 + i * 0.6, 1.2 }, { 160, 90, 190 }, { 0, 0, 0.25 })
	end
end

-- Tortuga a cuatro patas con gafas de buceo
function dibujos.tortugota(p, par, c)
	local caparazon = { 190, 110, 70 }
	p({ 4, 2.8, 4.4 }, { 0, 2.6, 0.4 }, caparazon)
	p({ 4.3, 0.9, 4.7 }, { 0, 1.9, 0.4 }, CREMA)
	for _, q in { { 0, 3.95, 0.4 }, { 0, 3.55, -1 }, { 0, 3.55, 1.8 } } do
		p({ 1.2, 0.35, 1 }, q, { 225, 150, 95 })
	end
	par({ 0.9, 0.4, 1.2 }, { 1.2, 3.55, 0.4 }, { 225, 150, 95 }, { 0, 0, -0.6 })
	p({ 1.2, 1.2, 1.6 }, { 0, 2.6, -2 }, c)
	p({ 2.4, 2.2, 2.2 }, { 0, 3.5, -2.8 }, c)
	cara(p, par, 3.7, -3.75, 0.55, 0.85)
	p({ 0.9, 0.15, 0.2 }, { 0, 2.95, -3.75 }, NEGRO)
	-- Gafas subidas en la frente y tubo
	p({ 2.1, 0.8, 0.5 }, { 0, 4.55, -3.3 }, { 240, 70, 80 }, { 0.5, 0, 0 }, "caja")
	p({ 1.7, 0.5, 0.55 }, { 0, 4.57, -3.36 }, { 170, 240, 255 }, { 0.5, 0, 0 }, "caja")
	p({ 0.3, 2.4, 0.3 }, { 1.35, 4.4, -2.6 }, { 240, 70, 80 }, nil, "caja")
	for _, z in { -1.1, 1.9 } do
		par({ 1.3, 1.6, 1.4 }, { 1.7, 0.8, z }, c)
	end
	p({ 0.6, 0.6, 1.3 }, { 0, 1.8, 3 }, c)
end

function dibujos.tortugon(p, par, c)
	dibujos.tortugota(p, par, c)
	-- Lleva una isla con palmera encima
	p({ 2.8, 0.9, 2.8 }, { 0, 4.1, 0.6 }, { 245, 220, 150 })
	p({ 0.45, 2.6, 0.45 }, { 0.1, 5.4, 0.6 }, MARRON, { 0, 0, -0.12 }, "caja")
	for i = 1, 5 do
		local a = i / 5 * 2 * math.pi
		p({ 0.7, 0.25, 2 }, { 0.25 + math.sin(a) * 0.9, 6.6, 0.6 + math.cos(a) * 0.9 }, { 70, 180, 80 }, { 0, a, 0 })
	end
end

-- Rana con una col por sombrero
function dibujos.ranacol(p, par, c)
	p({ 3.6, 2.8, 3.2 }, { 0, 2.6, 0.2 }, c)
	p({ 2.8, 2, 1.4 }, { 0, 2.1, -0.85 }, { 235, 245, 190 })
	par({ 1.3, 1.3, 1.2 }, { 1, 4.05, -0.6 }, c)
	cara(p, par, 4.1, -1.15, 1, 0.95)
	p({ 2.2, 0.16, 0.3 }, { 0, 2.95, -1.4 }, NEGRO)
	par({ 0.6, 0.4, 0.3 }, { 1.25, 3.1, -1.15 }, ROSA)
	par({ 0.8, 1.7, 0.8 }, { 1.2, 0.95, -1 }, c)
	par({ 1.3, 0.4, 1.2 }, { 1.3, 0.2, -1.4 }, c)
	par({ 1.2, 1.8, 2.4 }, { 1.8, 1.1, 0.9 }, c)
	-- La col
	p({ 1.9, 1.7, 1.9 }, { 0, 4.6, 0.8 }, { 190, 235, 140 })
	for i = 1, 6 do
		local a = i / 6 * 2 * math.pi
		p({ 1.5, 1.5, 0.35 }, { math.sin(a) * 1, 4.4, 0.8 + math.cos(a) * 1 }, { 90, 185, 85 }, { 0, a, 0 })
	end
end

function dibujos.ranaselva(p, par, c)
	dibujos.ranacol(p, par, c)
	-- La col ha dado un girasol
	p({ 0.35, 2.2, 0.35 }, { 0, 6, 0.8 }, { 70, 150, 60 }, nil, "caja")
	for i = 1, 8 do
		local a = i / 8 * 2 * math.pi
		p({ 0.7, 1.3, 0.25 }, { math.sin(a) * 1.05, 7.5 + math.cos(a) * 1.05, 0.7 }, { 255, 200, 50 }, { 0, 0, -a })
	end
	p({ 1.4, 1.4, 0.6 }, { 0, 7.5, 0.65 }, MARRON)
end

-- Pedrusco cuadrado con cejas y puños
function dibujos.pedrolo(p, par, c)
	local osc = { c[1] * 0.7, c[2] * 0.7, c[3] * 0.7 }
	p({ 3.4, 3, 2.8 }, { 0, 2.6, 0 }, c, { 0, 0, 0.05 }, "caja", "roca")
	p({ 2.5, 1, 2.2 }, { 0.2, 4.4, 0.1 }, osc, { 0, 0.2, -0.05 }, "caja", "roca")
	p({ 1.6, 0.35, 1.5 }, { 0.2, 5, 0.1 }, { 110, 180, 80 })
	cara(p, par, 3, -1.45, 0.75, 1)
	par({ 1.1, 0.35, 0.4 }, { 0.75, 3.65, -1.5 }, osc, { 0, 0, 0.3 }, "caja")
	p({ 1.2, 0.18, 0.2 }, { 0, 1.95, -1.45 }, NEGRO, nil, "caja")
	par({ 1.4, 1.5, 1.5 }, { 2.6, 2.2, -0.5 }, osc, { 0.2, 0.3, 0.1 }, "caja", "roca")
	par({ 1.2, 1.1, 1.5 }, { 0.95, 0.55, -0.1 }, osc, nil, "caja", "roca")
end

function dibujos.pedrolon(p, par, c)
	dibujos.pedrolo(p, par, c)
	-- Cristales a la espalda y puños
	for i, x in { -1.1, 0, 1.1 } do
		p({ 0.8, 2.6 - math.abs(x) * 0.6, 0.8 }, { x, 4.6, 1.3 }, { 120, 240, 230 }, { 0.4, 0.7, -x * 0.35 }, "caja", "neon")
	end
	par({ 0.6, 1, 0.6 }, { 2.7, 3.2, -0.5 }, { 120, 240, 230 }, { 0, 0.7, -0.3 }, "caja", "neon")
end

-- Fantasma de sábana con lengua y farol
function dibujos.fantasmon(p, par, c)
	local claro = { 180, 140, 230 }
	p({ 3.4, 3.8, 3 }, { 0, 2.6, 0 }, c)
	p({ 2.9, 2.6, 2.6 }, { 0, 4.1, 0 }, c)
	for i = 1, 7 do
		local a = i / 7 * 2 * math.pi
		p({ 1.2, 1.5, 1.2 }, { math.sin(a) * 1.1, 0.9, math.cos(a) * 0.95 }, c)
	end
	par({ 0.95, 1.2, 0.35 }, { 0.65, 4.2, -1.2 }, { 255, 240, 120 }, { 0, 0, 0.3 }, nil, "neon")
	par({ 0.35, 0.6, 0.3 }, { 0.6, 4.15, -1.38 }, NEGRO)
	p({ 1.7, 1, 0.4 }, { 0, 2.95, -1.4 }, NEGRO)
	p({ 0.7, 1.3, 0.35 }, { 0.25, 2.4, -1.6 }, ROSA)
	par({ 0.8, 1.7, 0.8 }, { 1.9, 2.9, -0.5 }, claro, { 0.8, 0, 0.6 })
	p({ 0.12, 0.8, 0.12 }, { 2.2, 2.4, -1.4 }, NEGRO, nil, "caja")
	p({ 0.8, 1, 0.8 }, { 2.2, 1.6, -1.4 }, { 140, 255, 170 }, nil, "caja", "neon")
end

-- Gato astronauta con casco y anillo de planeta
function dibujos.michigalactico(p, par, c)
	local morado = { 110, 90, 200 }
	p({ 2.3, 2.9, 2.1 }, { 0, 2.6, 0 }, morado)
	p({ 1.5, 1.7, 0.7 }, { 0, 2.6, -0.8 }, c)
	p({ 3, 2.5, 2.5 }, { 0, 4.8, 0 }, c)
	par({ 1, 1.4, 0.45 }, { 0.95, 6.05, 0 }, c, { 0, 0, -0.35 })
	par({ 0.55, 0.85, 0.3 }, { 0.95, 6, -0.2 }, ROSA, { 0, 0, -0.35 })
	cara(p, par, 4.95, -1.1, 0.7, 1.05)
	p({ 0.35, 0.25, 0.3 }, { 0, 4.35, -1.3 }, ROSA)
	par({ 1.1, 0.07, 0.07 }, { 1.2, 4.3, -1.05 }, morado, { 0, 0, 0.1 }, "caja")
	for i = 1, 16 do
		local a = i / 16 * 2 * math.pi
		p({ 1, 0.25, 0.4 }, { math.cos(a) * 2.7, 2.7 + math.cos(a) * 0.7, math.sin(a) * 2.5 }, { 255, 220, 110 }, { 0, -a + math.pi / 2, 0 }, nil, "neon")
	end
	par({ 0.7, 1.4, 0.7 }, { 1.2, 3.1, -0.4 }, morado, { 0.6, 0, 0.5 })
	par({ 0.9, 1.5, 1 }, { 0.65, 0.9, 0 }, morado)
	p({ 0.5, 0.5, 1.8 }, { 0, 1.9, 1.6 }, c, { -0.6, 0, 0 })
	p({ 0.5, 1.8, 0.5 }, { 0, 3.1, 2.4 }, c)
	p({ 0.9, 0.9, 0.9 }, { 0, 4.2, 2.4 }, { 255, 220, 110 }, nil, nil, "neon")
end

-- Ciervo con astas de luz
function dibujos.ciervolux(p, par, c)
	local luz = { 255, 235, 120 }
	p({ 2.2, 2.2, 3.8 }, { 0, 2.6, 0.5 }, c)
	p({ 1.3, 2.4, 1.3 }, { 0, 3.9, -1.2 }, c, { -0.4, 0, 0 })
	p({ 1.8, 1.7, 1.9 }, { 0, 5.1, -1.7 }, c)
	p({ 1.1, 0.9, 1.2 }, { 0, 4.8, -2.6 }, CREMA)
	p({ 0.45, 0.35, 0.3 }, { 0, 5.05, -3.15 }, MARRON)
	cara(p, par, 5.4, -2.4, 0.55, 0.75)
	par({ 1.2, 0.5, 0.3 }, { 1.2, 5.6, -1.4 }, c, { 0, 0, 0.35 })
	par({ 0.22, 1.9, 0.22 }, { 0.75, 6.6, -1.5 }, luz, { 0, 0, -0.35 }, "caja", "neon")
	par({ 0.2, 1.1, 0.2 }, { 1.45, 6.9, -1.5 }, luz, { 0, 0, -1 }, "caja", "neon")
	par({ 0.2, 1, 0.2 }, { 0.7, 7.5, -1.5 }, luz, { 0, 0, 0.5 }, "caja", "neon")
	for _, z in { -0.7, 1.7 } do
		par({ 0.6, 2.2, 0.6 }, { 0.7, 1.2, z }, c)
		par({ 0.65, 0.5, 0.7 }, { 0.7, 0.25, z }, luz, nil, nil, "neon")
	end
	for i, x in { -0.5, 0, 0.5 } do
		p({ 0.4, 0.2, 0.4 }, { x, 3.68, 0.2 + i * 0.5 }, BLANCO)
	end
	p({ 0.8, 1, 0.7 }, { 0, 3.3, 2.4 }, BLANCO)
end

-- Seta con sombrero de lunares y pies
function dibujos.setin(p, par, c)
	p({ 2.5, 3.4, 2.3 }, { 0, 2.6, 0 }, c)
	p({ 4.8, 2.4, 4.8 }, { 0, 4.7, 0.1 }, { 190, 65, 130 })
	p({ 4, 0.7, 4 }, { 0, 3.95, 0.1 }, CREMA)
	for i = 1, 6 do
		local a = i / 6 * 2 * math.pi
		p({ 0.9, 0.6, 0.9 }, { math.cos(a) * 1.65, 5.3, math.sin(a) * 1.65 }, { 160, 255, 190 }, { math.sin(a) * 0.6, 0, -math.cos(a) * 0.6 }, nil, "neon")
	end
	cara(p, par, 2.9, -1.05, 0.5, 0.85)
	p({ 0.5, 0.35, 0.2 }, { 0, 2.1, -1.1 }, NEGRO)
	par({ 0.45, 0.3, 0.2 }, { 0.8, 2.35, -0.95 }, ROSA)
	par({ 0.6, 1.2, 0.6 }, { 1.3, 2.3, -0.2 }, c, { 0, 0, 0.6 })
	par({ 1, 0.7, 1.4 }, { 0.65, 0.5, -0.2 }, { 150, 100, 70 })
end

-- Cocodrilo con flotador
function dibujos.cocodron(p, par, c)
	p({ 3, 2.4, 5 }, { 0, 2.6, 0.8 }, c)
	p({ 2.4, 1.6, 4.4 }, { 0, 2, 0.7 }, { 225, 225, 160 })
	p({ 2.3, 1.6, 2 }, { 0, 3.4, -2 }, c)
	p({ 1.7, 0.7, 3 }, { 0, 3.3, -3.6 }, c)
	p({ 1.5, 0.5, 2.6 }, { 0, 2.65, -3.4 }, { 225, 225, 160 }, { 0.15, 0, 0 })
	for i = 0, 3 do
		par({ 0.18, 0.4, 0.2 }, { 0.62 - i * 0.03, 2.98, -4.5 + i * 0.6 }, BLANCO, nil, "caja")
	end
	par({ 0.25, 0.2, 0.25 }, { 0.3, 3.65, -4.8 }, NEGRO)
	par({ 0.9, 0.9, 0.9 }, { 0.65, 4.15, -2.1 }, c)
	cara(p, par, 4.25, -2.5, 0.65, 0.75)
	for i = 0, 4 do
		p({ 0.4, 0.8, 0.7 }, { 0, 3.8 - i * 0.25, -0.6 + i * 1.05 }, { 60, 100, 55 }, { 0.78, 0, 0 }, "caja")
	end
	p({ 1.2, 1, 3 }, { 0, 2.1, 3.9 }, c, { 0.15, 0, 0 })
	for i = 1, 12 do
		local a = i / 12 * 2 * math.pi
		p({ 1.1, 1.1, 0.9 }, { math.cos(a) * 1.75, 2.55 + math.sin(a) * 1.5, 0.6 }, if i % 2 == 0 then { 250, 110, 120 } else BLANCO)
	end
	for _, z in { -0.8, 2.2 } do
		par({ 1, 1.7, 1.2 }, { 1.4, 0.85, z }, c)
	end
end

-- Pulpo de sombra con corona
function dibujos.pulpombra(p, par, c)
	local oro = { 255, 210, 70 }
	p({ 4, 3.4, 3.8 }, { 0, 2.6, 0 }, c)
	p({ 3.6, 3.4, 3.5 }, { 0, 4.1, 0.3 }, c)
	par({ 1, 0.7, 0.35 }, { 0.8, 4, -1.4 }, { 120, 255, 230 }, { 0, 0, -0.35 }, nil, "neon")
	par({ 0.3, 0.6, 0.3 }, { 0.75, 4, -1.55 }, NEGRO)
	p({ 1.3, 0.3, 0.3 }, { 0, 2.9, -1.85 }, NEGRO)
	for i = 1, 8 do
		local a = (i + 0.5) / 8 * 2 * math.pi
		local x, z = math.cos(a), math.sin(a)
		p({ 1.1, 1.1, 1.1 }, { x * 1.9, 1.3, z * 1.8 }, c)
		p({ 0.9, 0.8, 0.9 }, { x * 2.6, 0.7, z * 2.5 }, c)
		p({ 0.7, 0.9, 0.7 }, { x * 3.2, 0.8, z * 3.1 }, { 170, 120, 220 })
	end
	p({ 2, 0.4, 2 }, { 0, 5.9, 0.3 }, oro, nil, "caja")
	for _, x in { -0.8, 0, 0.8 } do
		p({ 0.4, 1, 0.3 }, { x, 6.4, -0.55 }, oro, nil, "caja")
		p({ 0.35, 0.35, 0.35 }, { x, 7, -0.55 }, { 255, 80, 120 }, nil, nil, "neon")
	end
end

-- Pájaro de fuego con cola de llamas
function dibujos.fenixardo(p, par, c)
	local llama, sol = { 255, 140, 40 }, { 255, 225, 90 }
	p({ 2.5, 3.2, 2.6 }, { 0, 2.6, 0 }, c)
	p({ 1.8, 2.3, 1 }, { 0, 2.5, -0.95 }, sol)
	p({ 2.1, 2, 2 }, { 0, 4.8, -0.4 }, c)
	p({ 0.8, 0.6, 1.2 }, { 0, 4.6, -1.7 }, { 250, 180, 50 })
	cara(p, par, 5.1, -1.15, 0.6, 0.8)
	for i = 0, 2 do
		p({ 0.35, 1.5 - i * 0.2, 0.6 }, { 0, 6.1 - i * 0.2, -0.3 + i * 0.55 }, if i == 1 then sol else llama, { 0.4 + i * 0.35, 0, 0 }, nil, "neon")
	end
	for i = 0, 3 do
		par({ 0.9, 2.7 - i * 0.3, 0.4 }, { 1.6 + i * 0.7, 3.3 + i * 0.45, 0.3 }, if i % 2 == 0 then c else llama, { 0, 0, -0.7 - i * 0.12 })
	end
	for _, x in { -0.9, 0, 0.9 } do
		p({ 0.7, 0.6, 2.8 }, { x, 1.9, 2.3 }, llama, { -0.35, x * 0.35, 0 }, nil, "neon")
		p({ 0.4, 0.4, 1.2 }, { x * 1.5, 2.6, 3.7 }, sol, { -0.35, 0, 0 }, nil, "neon")
	end
	par({ 0.3, 1.1, 0.3 }, { 0.6, 0.8, 0 }, { 250, 180, 50 }, nil, "caja")
	par({ 0.8, 0.3, 1.1 }, { 0.6, 0.2, -0.3 }, { 250, 180, 50 })
end

-- Pingüino con gorro y bufanda
function dibujos.pinguinieve(p, par, c)
	local lana = { 235, 80, 90 }
	p({ 3.2, 4, 2.9 }, { 0, 2.6, 0 }, c)
	p({ 2.4, 3, 1 }, { 0, 2.3, -1.05 }, BLANCO)
	par({ 1.3, 1.4, 0.6 }, { 0.5, 3.8, -0.95 }, BLANCO)
	cara(p, par, 3.9, -1.2, 0.5, 0.75)
	p({ 0.8, 0.45, 0.9 }, { 0, 3.4, -1.5 }, { 255, 170, 50 })
	p({ 2.9, 0.7, 2.7 }, { 0, 2.95, 0 }, lana)
	p({ 0.6, 1.5, 0.3 }, { 0.8, 2.2, -1.45 }, lana, { 0, 0, 0.1 }, "caja")
	p({ 2.6, 1.5, 2.4 }, { 0, 4.9, 0.1 }, lana)
	p({ 2.7, 0.6, 2.5 }, { 0, 4.55, 0.05 }, BLANCO)
	p({ 0.9, 0.9, 0.9 }, { 0, 5.8, 0.1 }, BLANCO)
	par({ 0.5, 2.1, 1.1 }, { 1.7, 2.4, 0 }, c, { 0, 0, 0.35 })
	par({ 1.2, 0.4, 1.6 }, { 0.75, 0.25, -0.5 }, { 255, 170, 50 })
end

-- Lobo con melena de hielo
function dibujos.lobelido(p, par, c)
	local hielo = { 140, 235, 255 }
	p({ 2.2, 2.2, 3.6 }, { 0, 2.6, 0.7 }, c)
	p({ 2.6, 2.6, 1.8 }, { 0, 3.2, -0.8 }, BLANCO)
	p({ 2.3, 2, 2 }, { 0, 4.2, -1.7 }, c)
	p({ 1, 0.8, 1.4 }, { 0, 3.8, -2.8 }, BLANCO)
	p({ 0.45, 0.35, 0.3 }, { 0, 4.05, -3.45 }, NEGRO)
	cara(p, par, 4.5, -2.5, 0.6, 0.75)
	par({ 0.8, 1.3, 0.4 }, { 0.75, 5.3, -1.6 }, c, { 0, 0, -0.2 })
	par({ 0.4, 0.8, 0.3 }, { 0.75, 5.25, -1.75 }, hielo, { 0, 0, -0.2 })
	for i = 0, 6 do
		local a = (i / 6 - 0.5) * 3.6
		p({ 0.5, 1.6, 0.5 }, { math.sin(a) * 1.5, 3.5 + math.cos(a) * 1.5, -0.6 }, hielo, { 0.3, 0, -a }, "caja", "neon")
	end
	for _, z in { -0.4, 1.9 } do
		par({ 0.8, 2, 0.9 }, { 0.75, 1, z }, c)
		par({ 0.9, 0.5, 1.1 }, { 0.75, 0.25, z - 0.1 }, BLANCO)
	end
	p({ 1.1, 1.1, 2.6 }, { 0, 3.4, 3 }, c, { -0.6, 0, 0 })
	p({ 0.8, 0.8, 1.2 }, { 0, 4.3, 4 }, hielo, { -0.6, 0, 0 }, nil, "neon")
end

-- Búho mago
function dibujos.buhoscuro(p, par, c)
	local tela = { 45, 40, 90 }
	p({ 3.2, 3.8, 2.8 }, { 0, 2.6, 0 }, c)
	p({ 2.2, 2.4, 0.9 }, { 0, 2.1, -1.1 }, { 190, 170, 200 })
	for i = 0, 2 do
		par({ 0.5, 0.35, 0.2 }, { 0.4, 1.6 + i * 0.5, -1.5 }, c)
	end
	par({ 1.6, 1.6, 0.6 }, { 0.72, 4, -1.05 }, { 230, 215, 190 })
	par({ 1.1, 1.1, 0.3 }, { 0.68, 4, -1.32 }, { 255, 190, 40 }, nil, nil, "neon")
	par({ 0.5, 0.6, 0.25 }, { 0.65, 4, -1.45 }, NEGRO)
	p({ 0.45, 0.8, 0.6 }, { 0, 3.45, -1.5 }, { 240, 160, 50 })
	par({ 0.8, 2.7, 1.8 }, { 1.65, 2.6, 0.1 }, tela, { 0, 0, 0.2 })
	p({ 3.8, 0.35, 3.8 }, { 0, 4.95, 0.1 }, tela)
	for i = 0, 4 do
		local t = 2 - i * 0.38
		p({ t, 1, t }, { i * i * 0.05, 5.4 + i * 0.6, 0.1 }, tela)
	end
	p({ 2.1, 0.4, 2.1 }, { 0, 5.3, 0.1 }, { 255, 210, 70 })
	p({ 0.5, 0.5, 0.5 }, { 0.9, 8.1, 0.1 }, { 255, 240, 130 }, nil, nil, "neon")
	par({ 0.9, 0.4, 1.1 }, { 0.65, 0.4, -0.7 }, { 240, 160, 50 })
end

local Figuras = {}
local PLANO = 0.22
Figuras.ALTO_PLANO = 2.6 * PLANO + 0.8 -- altura del cuerpo sobre la Tierra plana

local function nueva()
	local lista = {}
	local function p(tam, pos, color, rot, forma, material)
		table.insert(lista, { tam = tam, pos = pos, color = color, rot = rot or { 0, 0, 0 }, forma = forma or "bola", material = material })
	end
	local function par(tam, pos, color, rot, forma, material)
		local r = rot or { 0, 0, 0 }
		p(tam, pos, color, r, forma, material)
		p(tam, { -pos[1], pos[2], pos[3] }, color, { r[1], -r[2], -r[3] }, forma, material)
	end
	return lista, p, par
end

-- plano: aplastado como una tortita, encima de una Tierra plana
function Figuras.bicho(especie, plano)
	local lista, p, par = nueva()
	dibujos[especie](p, par, Criaturas[especie].color)
	if plano then
		for _, f in lista do
			f.tam = { f.tam[1] * 1.15, math.max(0.12, f.tam[2] * PLANO), f.tam[3] * 1.15 }
			f.pos = { f.pos[1] * 1.15, f.pos[2] * PLANO + 0.8, f.pos[3] * 1.15 }
			f.rot = { 0, f.rot[2], 0 }
		end
		p({ 9, 0.7, 9 }, { 0, 0.45, 0 }, { 60, 130, 230 })
		for _, t in { { 3.4, -2.2, -1.8 }, { 2.6, 2.6, -1.4 }, { 3, 1, 2.5 }, { 1.6, -2.8, 1.8 } } do
			p({ t[1], 0.5, t[1] * 0.75 }, { t[2], 0.63, t[3] }, { 90, 190, 90 })
		end
		for i = 1, 14 do -- muro de hielo
			local a = i / 14 * 2 * math.pi
			p({ 1.5, 0.8, 0.8 }, { math.cos(a) * 4.3, 0.6, math.sin(a) * 4.3 }, BLANCO, { 0, -a + math.pi / 2, 0 })
		end
	end
	return lista
end

function Figuras.huevo(color)
	local lista, p = nueva()
	p({ 4, 5.2, 4 }, { 0, 2.6, 0 }, { 255, 245, 225 })
	for i = 1, 9 do
		local a, y = i * 2.4, 0.9 + i * 0.38
		local r = 1.93 * math.sqrt(math.max(0, 1 - ((y - 2.6) / 2.6) ^ 2))
		p({ 1, 1, 1 }, { math.cos(a) * (r - 0.3), y, math.sin(a) * (r - 0.3) }, color)
	end
	return lista
end

return Figuras
