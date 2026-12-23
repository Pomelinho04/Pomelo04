-- La tarjeta del huevo: tiembla, se abre y enseña qué variante te ha tocado.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Criaturas = require(Shared.Criaturas)
local Formulas = require(Shared.Formulas)
local Modelo = require(Shared.Modelo)
local Interfaz = require(script.Parent.Interfaz)

local Huevo = {}

-- Mete un modelo en un recuadro 3D de la interfaz. dist: distancia de la cámara.
function Huevo.vitrina(padre, modelo, dist, props)
	local v = Interfaz.nuevo("ViewportFrame", {
		BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 190, 200), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(0.5, -1, 1),
	}, padre)
	for k, val in props do
		v[k] = val
	end
	Modelo.colocar(modelo, Vector3.new(0, 0, 0), Vector3.new(0, 0, -1))
	modelo.Parent = v
	local centro = Vector3.new(0, dist * 0.22, 0)
	local camara = Interfaz.nuevo("Camera", { FieldOfView = 35, CFrame = CFrame.lookAt(centro + Vector3.new(-0.45, 0.35, -0.85) * dist, centro) }, v)
	v.CurrentCamera = camara
	return v
end

local cola = {}
local abriendo = false

local function abrir(h)
	local prisa = if #cola > 0 then 0.5 else 1 -- si hay más esperando, va más rápido
	local variante = Config.VARIANTES[h.v]
	local color = Color3.fromRGB(variante.color[1], variante.color[2], variante.color[3])
	local tarjeta = Interfaz.redondo(Interfaz.nuevo("Frame", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(210, 190),
		BackgroundColor3 = Color3.fromRGB(28, 32, 48), BackgroundTransparency = 0.15, ZIndex = 4,
	}, Interfaz.pantalla))
	local borde = Interfaz.nuevo("UIStroke", { Thickness = 3, Color = Color3.fromRGB(255, 245, 225) }, tarjeta)
	local texto = Interfaz.texto(tarjeta, {
		Size = UDim2.new(1, -8, 0, 62), Position = UDim2.new(0, 4, 1, -64), Text = "¡Un huevo!", Font = Enum.Font.GothamBold, TextSize = 15, ZIndex = 5,
	})
	local hueco = { Size = UDim2.new(1, 0, 1, -58), ZIndex = 5 }

	local huevo = Modelo.huevo(h.e)
	local vista = Huevo.vitrina(tarjeta, huevo, 14, hueco)
	local t, dur = 0, 1.1 * prisa
	while t < dur do
		t += RunService.RenderStepped:Wait()
		vista.Rotation = math.sin(t * 40) * 14 * (t / dur) -- tiembla cada vez más
	end
	vista:Destroy()

	local escala = Criaturas[h.e].escala * variante.escala
	Huevo.vitrina(tarjeta, Modelo.construir(h.e, h.v), 17 * math.sqrt(escala) * (if variante.plano then 1.3 else 1), hueco)
	borde.Color = color
	texto.TextColor3 = color
	texto.Text = `{Criaturas[h.e].nombre} {string.upper(variante.nombre)}\nDinero x{variante.mult}`
		.. (if h.premio then `\n¡Nuevo en el índice! +${Formulas.corto(h.premio)}` else "")
	task.wait((if h.v >= 4 then 3 else 1.8) * prisa)
	tarjeta:Destroy()
end

function Huevo.poner(h)
	table.insert(cola, h)
	if abriendo then
		return
	end
	abriendo = true
	while #cola > 0 do
		abrir(table.remove(cola, 1))
	end
	abriendo = false
end

return Huevo
