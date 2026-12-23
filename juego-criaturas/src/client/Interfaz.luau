-- Piezas básicas para dibujar la interfaz.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Interfaz = {}
local OSCURO = Color3.fromRGB(28, 32, 48)

function Interfaz.nuevo(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do
		o[k] = v
	end
	o.Parent = padre
	return o
end
local nuevo = Interfaz.nuevo

function Interfaz.redondo(o, r)
	nuevo("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o)
	return o
end

function Interfaz.texto(padre, props)
	local t = nuevo("TextLabel", {
		BackgroundTransparency = 1,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamMedium,
		TextSize = 16,
		TextWrapped = true,
	}, padre)
	for k, v in props do
		t[k] = v
	end
	return t
end

function Interfaz.boton(padre, texto, color, props, alPulsar)
	local b = nuevo("TextButton", {
		Text = texto,
		BackgroundColor3 = color,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextWrapped = true,
	}, padre)
	for k, v in props do
		b[k] = v
	end
	Interfaz.redondo(b, 8)
	b.Activated:Connect(alPulsar)
	return b
end

Interfaz.pantalla = nuevo("ScreenGui", { Name = "CazaCriaturas", ResetOnSpawn = false }, Players.LocalPlayer:WaitForChild("PlayerGui"))

-- Ventana centrada que cabe también en el móvil. Devuelve marco y contenido con scroll.
function Interfaz.ventana(titulo, alCerrar)
	local f = Interfaz.redondo(nuevo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.92, 0.8),
		BackgroundColor3 = OSCURO,
		Visible = false,
		ZIndex = 5,
	}, Interfaz.pantalla))
	nuevo("UISizeConstraint", { MaxSize = Vector2.new(560, 460) }, f)
	Interfaz.texto(f, { Text = titulo, TextSize = 22, Font = Enum.Font.GothamBold, Size = UDim2.new(1, 0, 0, 44), ZIndex = 5 })
	if alCerrar then
		Interfaz.boton(f, "X", Color3.fromRGB(210, 70, 70), {
			Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, -42, 0, 6), ZIndex = 6,
		}, alCerrar)
	end
	local lista = nuevo("ScrollingFrame", {
		Position = UDim2.fromOffset(10, 48),
		Size = UDim2.new(1, -20, 1, -58),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ZIndex = 5,
	}, f)
	nuevo("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, lista)
	return f, lista
end

function Interfaz.fila(lista, orden)
	return Interfaz.redondo(nuevo("Frame", {
		Size = UDim2.new(1, -10, 0, 54),
		BackgroundColor3 = Color3.fromRGB(45, 52, 76),
		LayoutOrder = orden,
		ZIndex = 5,
	}, lista), 8)
end

function Interfaz.vaciar(lista)
	for _, h in lista:GetChildren() do
		if h:IsA("GuiObject") then
			h:Destroy()
		end
	end
end

local avisos = nuevo("Frame", {
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.new(0.8, 0, 0, 160),
}, Interfaz.pantalla)
nuevo("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center }, avisos)

function Interfaz.aviso(texto)
	local t = Interfaz.texto(avisos, {
		Text = texto, Font = Enum.Font.GothamBold, TextSize = 18,
		AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 24), TextStrokeTransparency = 0.3, ZIndex = 9,
	})
	task.delay(2.5, function()
		TweenService:Create(t, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		task.wait(0.5)
		t:Destroy()
	end)
end

return Interfaz
