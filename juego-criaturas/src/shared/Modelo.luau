-- Construye el cuerpo 3D de una criatura con piezas sencillas.
-- Para usar tus propios modelos: mete en ReplicatedStorage una carpeta "Modelos" con
-- un Model por especie (mismo id, p. ej. "brasito") que tenga PrimaryPart y mire a -Z.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Criaturas = require(script.Parent.Criaturas)

local Modelo = {}

local function pieza(modelo, nombre, forma, tam, cf, color, material)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Shape = forma
	p.Size = tam
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = modelo
	return p
end

local BOLA, BLOQUE = Enum.PartType.Ball, Enum.PartType.Block

local function fabricar(especie, dorada)
	local e = Criaturas[especie]
	local color = if dorada then Color3.fromRGB(255, 200, 40) else Color3.fromRGB(e.color[1], e.color[2], e.color[3])
	local claro = color:Lerp(Color3.new(1, 1, 1), 0.45)
	local negro, blanco = Color3.new(0.05, 0.05, 0.08), Color3.new(1, 1, 1)
	local m = Instance.new("Model")

	m.PrimaryPart = pieza(m, "Cuerpo", BOLA, Vector3.new(4, 4, 4), CFrame.new(0, 2.6, 0), color, dorada and Enum.Material.Foil)
	pieza(m, "Tripa", BOLA, Vector3.new(3, 3, 3), CFrame.new(0, 2.2, -0.75), claro)
	for _, x in { -0.8, 0.8 } do
		pieza(m, "Ojo", BOLA, Vector3.new(1, 1, 1), CFrame.new(x, 3.5, -1.5), blanco)
		pieza(m, "Pupila", BOLA, Vector3.new(0.5, 0.5, 0.5), CFrame.new(x, 3.5, -1.95), negro)
		pieza(m, "Pata", BOLA, Vector3.new(1.4, 1.4, 1.4), CFrame.new(x * 1.3, 0.7, -0.2), color)
	end

	-- Un rasgo distinto por tipo
	local neon = Enum.Material.Neon
	if e.tipo == "fuego" then
		for i, y in { 4.9, 5.7, 6.3 } do
			local t = 1.7 - i * 0.4
			pieza(m, "Llama", BOLA, Vector3.new(t, t, t), CFrame.new(0, y, 0.3), Color3.fromRGB(255, 90 + i * 45, 30), neon)
		end
	elseif e.tipo == "agua" then
		for _, x in { -2.1, 2.1 } do
			pieza(m, "Aleta", BLOQUE, Vector3.new(1.6, 1.5, 0.3), CFrame.new(x, 2.8, 0) * CFrame.Angles(0, 0, x * 0.25), claro)
		end
		pieza(m, "Cresta", BLOQUE, Vector3.new(0.3, 1.4, 1.8), CFrame.new(0, 4.8, 0.3), claro)
	elseif e.tipo == "planta" then
		pieza(m, "Tallo", BLOQUE, Vector3.new(0.3, 1.4, 0.3), CFrame.new(0, 5, 0), Color3.fromRGB(80, 120, 40))
		for _, x in { -0.8, 0.8 } do
			pieza(m, "Hoja", BLOQUE, Vector3.new(1.7, 0.2, 0.9), CFrame.new(x, 5.7, 0) * CFrame.Angles(0, 0, x * 0.5), Color3.fromRGB(60, 180, 60))
		end
	elseif e.tipo == "electrico" then
		for _, x in { -1, 1 } do
			pieza(m, "Antena", BLOQUE, Vector3.new(0.3, 1.8, 0.3), CFrame.new(x, 5, 0) * CFrame.Angles(0, 0, -x * 0.3), negro)
			pieza(m, "Chispa", BOLA, Vector3.new(0.8, 0.8, 0.8), CFrame.new(x * 1.3, 5.9, 0), Color3.fromRGB(255, 255, 120), neon)
		end
	elseif e.tipo == "roca" then
		for i, x in { -1.3, 0, 1.3 } do
			pieza(m, "Roca", BLOQUE, Vector3.new(1.3, 1.3, 1.3), CFrame.new(x, 4.3 + (i % 2) * -0.3, 0.7) * CFrame.Angles(i, i * 0.7, 0), color:Lerp(negro, 0.3), Enum.Material.Slate)
		end
	elseif e.tipo == "sombra" then
		for _, x in { -1.2, 1.2 } do
			pieza(m, "Cuerno", BLOQUE, Vector3.new(0.5, 2.2, 0.5), CFrame.new(x, 5, 0.2) * CFrame.Angles(0, 0, -x * 0.35), negro)
			pieza(m, "Brillo", BOLA, Vector3.new(0.55, 0.55, 0.55), CFrame.new(x * 0.67, 3.5, -2), Color3.fromRGB(220, 60, 255), neon)
		end
	else
		for i = 1, 8 do
			local a = i / 8 * 2 * math.pi
			pieza(m, "Halo", BOLA, Vector3.new(0.6, 0.6, 0.6), CFrame.new(math.cos(a) * 1.7, 5.8, math.sin(a) * 1.7), Color3.fromRGB(255, 240, 150), neon)
		end
	end
	return m
end

function Modelo.construir(especie, dorada)
	local propios = ReplicatedStorage:FindFirstChild("Modelos")
	local propio = propios and propios:FindFirstChild(especie)
	local m = if propio then propio:Clone() else fabricar(especie, dorada)
	m.Name = especie
	m:ScaleTo(m:GetScale() * (Criaturas[especie].escala or 1))
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		end
	end
	return m
end

-- Coloca la criatura con los pies en `pies`, mirando hacia `direccion`.
function Modelo.colocar(m, pies, direccion)
	local alto = 2.6 * m:GetScale()
	local p = pies + Vector3.new(0, alto, 0)
	m:PivotTo(CFrame.lookAt(p, p + direccion))
end

function Modelo.etiqueta(m, texto, color)
	local b = Instance.new("BillboardGui")
	b.Name = "Etiqueta"
	b.Size = UDim2.fromOffset(170, 40)
	b.StudsOffsetWorldSpace = Vector3.new(0, 5 * m:GetScale(), 0)
	b.MaxDistance = 330
	b.Adornee = m.PrimaryPart
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = texto
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.3
	t.Font = Enum.Font.GothamBold
	t.TextSize = 14
	t.Parent = b
	b.Parent = m
	return t
end

return Modelo
