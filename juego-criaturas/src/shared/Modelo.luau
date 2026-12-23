-- Construye el cuerpo 3D de una criatura con piezas sencillas.
-- Para usar tus propios modelos: mete en ReplicatedStorage una carpeta "Modelos" con
-- un Model por especie (mismo id, p. ej. "chispacho") que tenga PrimaryPart y mire a -Z.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config)
local Criaturas = require(script.Parent.Criaturas)
local Figuras = require(script.Parent.Figuras)

local Modelo = {}

local MATERIAL = { neon = Enum.Material.Neon, roca = Enum.Material.Slate }

local function fabricar(figura)
	local m = Instance.new("Model")
	for i, f in figura do
		local p = Instance.new("Part")
		p.Name = "Pieza" .. i
		p.Size = Vector3.new(f.tam[1], f.tam[2], f.tam[3])
		p.CFrame = CFrame.new(f.pos[1], f.pos[2], f.pos[3]) * CFrame.Angles(f.rot[1], f.rot[2], f.rot[3])
		p.Color = Color3.fromRGB(f.color[1], f.color[2], f.color[3])
		p.Material = MATERIAL[f.material] or Enum.Material.SmoothPlastic
		if f.forma == "bola" then
			-- Con esta malla la pieza se ve como un óvalo de su mismo tamaño
			local malla = Instance.new("SpecialMesh")
			malla.MeshType = Enum.MeshType.Sphere
			malla.Parent = p
		end
		p.Parent = m
		if i == 1 then
			m.PrimaryPart = p
		end
	end
	return m
end

local function congelar(m)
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

-- v: número de variante (Config.VARIANTES); sin ella, Normal
function Modelo.construir(especie, v)
	local variante = Config.VARIANTES[v or 1]
	local propios = ReplicatedStorage:FindFirstChild("Modelos")
	local propio = propios and propios:FindFirstChild(especie)
	local m = if propio then propio:Clone() else fabricar(Figuras.bicho(especie, variante.plano))
	m.Name = especie
	m:SetAttribute("Alto", if variante.plano and not propio then Figuras.ALTO_PLANO else 2.6)
	m:ScaleTo(m:GetScale() * Criaturas[especie].escala * variante.escala)
	return congelar(m)
end

function Modelo.huevo(especie)
	local m = fabricar(Figuras.huevo(Criaturas[especie].color))
	m.Name = "Huevo"
	m:SetAttribute("Alto", 2.6)
	return congelar(m)
end

-- Coloca el modelo con los pies en `pies`, mirando hacia `direccion`.
function Modelo.colocar(m, pies, direccion)
	local p = pies + Vector3.new(0, m:GetAttribute("Alto") * m:GetScale(), 0)
	m:PivotTo(CFrame.lookAt(p, p + direccion))
end

function Modelo.etiqueta(m, texto, color)
	local b = Instance.new("BillboardGui")
	b.Name = "Etiqueta"
	b.Size = UDim2.fromOffset(170, 40)
	b.StudsOffsetWorldSpace = Vector3.new(0, 6.5 * m:GetScale(), 0)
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
