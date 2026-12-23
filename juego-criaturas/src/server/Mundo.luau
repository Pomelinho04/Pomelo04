-- Construye el mapa: carril con zonas, muñecos de entrenamiento y terrenos.
-- La línea de tiro está en Z = 0; el carril va hacia -Z y los terrenos hacia +Z.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Criaturas = require(Shared.Criaturas)
local Formulas = require(Shared.Formulas)
local Modelo = require(Shared.Modelo)

local Mundo = {}
Mundo.munecos = {}
Mundo.terrenos = {}

local mapa = Instance.new("Folder")
mapa.Name = "Mapa"

local function bloque(nombre, tam, pos, color, material)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Anchored = true
	p.Size = tam
	p.Position = pos
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = mapa
	return p
end

local function cartel(parte, texto, alto)
	local b = Instance.new("BillboardGui")
	b.Size = UDim2.fromOffset(240, 50)
	b.StudsOffsetWorldSpace = Vector3.new(0, alto, 0)
	b.MaxDistance = 350
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.2
	t.Font = Enum.Font.GothamBold
	t.TextSize = 18
	t.Text = texto
	t.Parent = b
	b.Parent = parte
	return t
end

-- El rifle: una Tool que cada jugador recibe al aparecer
local function crearRifle()
	local tool = Instance.new("Tool")
	tool.Name = "Francotirador"
	tool.CanBeDropped = false
	tool.GripPos = Vector3.new(0, -0.3, 0.4)
	local mango
	for i, d in {
		{ "Handle", Vector3.new(0.35, 0.6, 1.8), Vector3.new(0, 0, 0), Color3.fromRGB(95, 65, 40) },
		{ "Culata", Vector3.new(0.35, 0.9, 1.2), Vector3.new(0, -0.15, 1.5), Color3.fromRGB(95, 65, 40) },
		{ "Canon", Vector3.new(0.22, 0.22, 4), Vector3.new(0, 0.15, -2.8), Color3.fromRGB(40, 42, 50) },
		{ "Mira", Vector3.new(0.35, 0.35, 1.3), Vector3.new(0, 0.65, 0), Color3.fromRGB(25, 25, 32) },
		{ "Cargador", Vector3.new(0.25, 0.7, 0.4), Vector3.new(0, -0.6, -0.4), Color3.fromRGB(40, 42, 50) },
	} do
		local p = Instance.new("Part")
		p.Name = d[1]
		p.Size = d[2]
		p.Position = d[3]
		p.Color = d[4]
		p.CanCollide = false
		p.Massless = true
		p.Parent = tool
		if i == 1 then
			mango = p
		else
			local w = Instance.new("WeldConstraint")
			w.Part0 = mango
			w.Part1 = p
			w.Parent = p
		end
	end
	return tool
end

function Mundo.construir()
	crearRifle().Parent = game:GetService("StarterPack")
	local rgb = Color3.fromRGB
	bloque("Plaza", Vector3.new(220, 2, 130), Vector3.new(0, -1, 65), rgb(120, 200, 110), Enum.Material.Grass)
	bloque("Linea", Vector3.new(100, 0.4, 1), Vector3.new(0, 0.1, 0.5), rgb(255, 60, 60), Enum.Material.Neon)
	local zona = bloque("ZonaDeTiro", Vector3.new(100, 0.2, Config.FONDO_LINEA - 1), Vector3.new(0, 0.05, Config.FONDO_LINEA / 2 + 0.5), rgb(70, 75, 90), Enum.Material.Concrete)
	cartel(zona, "LÍNEA DE TIRO", 14)

	local anterior = 0
	for i, z in Config.ZONAS do
		local sig = Config.ZONAS[i + 1]
		local fin = if sig then (z.hasta + sig.desde) / 2 else z.hasta + 8
		local suelo = bloque(
			z.nombre,
			Vector3.new(Config.ANCHO_CARRIL + 20, 2, fin - anterior),
			Vector3.new(0, -1, -(anterior + fin) / 2),
			rgb(z.color[1], z.color[2], z.color[3]),
			Enum.Material.Ground
		)
		suelo.CanQuery = false
		local poste = bloque("Poste", Vector3.new(1, 12, 1), Vector3.new(-(Config.ANCHO_CARRIL / 2 + 8), 6, -z.desde), rgb(90, 60, 40), Enum.Material.Wood)
		cartel(poste, `{z.nombre}\nAlcance {z.desde}+`, 8)
		anterior = fin
	end

	-- Muros invisibles: nadie entra al carril ni se cae
	for _, m in {
		{ Vector3.new(220, 60, 1), Vector3.new(0, 30, -0.5) },
		{ Vector3.new(220, 60, 1), Vector3.new(0, 30, 130) },
		{ Vector3.new(1, 60, 130), Vector3.new(-110, 30, 65) },
		{ Vector3.new(1, 60, 130), Vector3.new(110, 30, 65) },
	} do
		local muro = bloque("Muro", m[1], m[2], rgb(255, 255, 255))
		muro.Transparency = 1
		muro.CanQuery = false
	end

	for _, x in { -80, -70, -60, 60, 70, 80 } do
		local cuerpo = bloque("Muneco", Vector3.new(3, 6, 2), Vector3.new(x, 3, 14), rgb(200, 150, 90), Enum.Material.Wood)
		cartel(cuerpo, "¡Tócame para\nentrenar alcance!", 5)
		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 25
		click.Parent = cuerpo
		table.insert(Mundo.munecos, click)
	end

	for i = 1, 8 do
		local col, fila = (i - 1) % 4, (i - 1) // 4
		local centro = Vector3.new(-78 + col * 52, 0, 62 + fila * 42)
		local base = bloque("Terreno" .. i, Vector3.new(44, 0.6, 32), centro + Vector3.new(0, 0.1, 0), rgb(205, 180, 140), Enum.Material.WoodPlanks)
		Mundo.terrenos[i] = { centro = centro, texto = cartel(base, "Terreno libre", 11), dueno = nil, modelos = {} }
	end

	local inicio = Instance.new("SpawnLocation")
	inicio.Size = Vector3.new(14, 0.4, 8)
	inicio.Position = Vector3.new(0, 0.2, 24)
	inicio.Anchored = true
	inicio.Neutral = true
	inicio.Color = rgb(90, 140, 240)
	inicio.Parent = mapa
	mapa.Parent = workspace
end

function Mundo.asignar(jugador)
	for _, t in Mundo.terrenos do
		if not t.dueno then
			t.dueno = jugador
			t.texto.Text = "Terreno de " .. jugador.DisplayName
			return
		end
	end
end

local function limpiar(t)
	for _, m in t.modelos do
		m:Destroy()
	end
	t.modelos = {}
end

function Mundo.liberar(jugador)
	for _, t in Mundo.terrenos do
		if t.dueno == jugador then
			limpiar(t)
			t.dueno = nil
			t.texto.Text = "Terreno libre"
		end
	end
end

function Mundo.mostrar(jugador, criaturas)
	for _, t in Mundo.terrenos do
		if t.dueno == jugador then
			limpiar(t)
			for i, c in criaturas do
				local m = Modelo.construir(c.e, c.d)
				local x, z = -15 + ((i - 1) % 4) * 10, if i <= 4 then -7 else 7
				Modelo.colocar(m, t.centro + Vector3.new(x, 0.4, z), Vector3.new(0, 0, -1))
				local nombre = `{Criaturas[c.e].nombre} Nv.{c.n}\n+{Formulas.corto(Formulas.ingreso(c))}/s`
				Modelo.etiqueta(m, nombre, Color3.new(1, 1, 1))
				m.Parent = workspace
				table.insert(t.modelos, m)
			end
		end
	end
end

return Mundo
