-- Dibuja las criaturas del carril y maneja la mira del francotirador.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Criaturas = require(Shared.Criaturas)
local Formulas = require(Shared.Formulas)
local Modelo = require(Shared.Modelo)
local Rifle = require(Shared.Rifle)
local Interfaz = require(script.Parent.Interfaz)
local Huevo = require(script.Parent.Huevo)
local Remotes = ReplicatedStorage.Remotes

local Salvajes = {}
Salvajes.nivelRifle = 0
local jugador = Players.LocalPlayer
local bloqueado = false -- hay una ventana abierta
local apuntando = false

Salvajes.COLOR_RAREZA = {
	["Común"] = Color3.fromRGB(235, 235, 235),
	["Poco común"] = Color3.fromRGB(120, 230, 120),
	["Raro"] = Color3.fromRGB(100, 170, 255),
	["Épico"] = Color3.fromRGB(200, 110, 255),
	["Legendario"] = Color3.fromRGB(255, 200, 60),
}

local vistas = {} -- [id] = { datos, modelo }
local carpeta = Instance.new("Folder")
carpeta.Name = "Salvajes"
carpeta.Parent = workspace

local function quitar(id)
	local v = vistas[id]
	if v then
		vistas[id] = nil
		v.modelo:Destroy()
	end
end

local function ponerVida(v, vida)
	local e = Criaturas[v.datos.e]
	v.etiqueta.Text = `{e.nombre} Nv.{v.datos.n} · a {v.datos.z}\n{e.rareza} · Vida {vida}`
end

local function poner(c)
	quitar(c.id)
	local e = Criaturas[c.e]
	local m = Modelo.construir(c.e)
	local etiqueta = Modelo.etiqueta(m, "", Salvajes.COLOR_RAREZA[e.rareza])
	m.Parent = carpeta
	vistas[c.id] = { datos = c, modelo = m, etiqueta = etiqueta }
	ponerVida(vistas[c.id], Formulas.vidaSalvaje(c.e))
end

Remotes.Carril.OnClientEvent:Connect(function(que, dato)
	if que == "aparece" then
		poner(dato)
	elseif que == "todo" then
		for _, c in dato do
			poner(c)
		end
	else
		quitar(dato)
	end
end)

---------------------------------------------------------------- La mira
local NEGRO = Color3.new(0, 0, 0)
local mira = Interfaz.nuevo("ScreenGui", { Name = "Mira", IgnoreGuiInset = true, ResetOnSpawn = false, Enabled = false, DisplayOrder = -1 }, jugador:WaitForChild("PlayerGui"))
do
	-- Círculo transparente con un borde negro enorme que tapa el resto de la pantalla
	local circulo = Interfaz.nuevo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.88, 0.88),
		BackgroundTransparency = 1,
	}, mira)
	Interfaz.nuevo("UIAspectRatioConstraint", { AspectRatio = 1 }, circulo)
	Interfaz.nuevo("UICorner", { CornerRadius = UDim.new(1, 0) }, circulo)
	Interfaz.nuevo("UIStroke", { Thickness = 400, Color = NEGRO }, circulo)
	for _, lado in { { 0.5, -1.45 }, { 0.5, 2.45 }, { -1.45, 0.5 }, { 2.45, 0.5 } } do
		Interfaz.nuevo("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(lado[1], lado[2]),
			Size = if lado[1] == 0.5 then UDim2.fromScale(7, 2.9) else UDim2.fromScale(2.9, 7), BackgroundColor3 = NEGRO, BorderSizePixel = 0,
		}, circulo)
	end
	for _, tam in { UDim2.new(1, 0, 0, 2), UDim2.new(0, 2, 1, 0) } do
		Interfaz.nuevo("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = tam, BackgroundColor3 = NEGRO, BorderSizePixel = 0 }, circulo)
	end
	Interfaz.redondo(Interfaz.nuevo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromRGB(255, 40, 40),
	}, circulo), 3)
end

local function enLaLinea()
	local personaje = jugador.Character
	return personaje ~= nil and personaje:GetPivot().Position.Z <= Config.FONDO_LINEA
		and math.abs(personaje:GetPivot().Position.X) <= Config.MEDIO_ANCHO_LINEA
end

-- El arma que ves en primera persona mientras la levantas
local animacion = nil -- { partes, t }

local function quitarArma()
	if animacion then
		for _, p in animacion.partes do
			p:Destroy()
		end
		animacion = nil
	end
end

local function rifleEnMano()
	local personaje = jugador.Character
	local mochila = jugador:FindFirstChild("Backpack")
	return (personaje and personaje:FindFirstChild("Francotirador")) or (mochila and mochila:FindFirstChild("Francotirador"))
end

local function ocultarRifle(si) -- que el de la mano no tape la vista
	local rifle = rifleEnMano()
	if rifle then
		for _, p in rifle:GetDescendants() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if si then 1 else 0
			end
		end
	end
end

local function bajarArma()
	quitarArma()
	apuntando = false
	mira.Enabled = false
	jugador.CameraMode = Enum.CameraMode.Classic
	workspace.CurrentCamera.FieldOfView = 70
	UserInputService.MouseDeltaSensitivity = 1
	UserInputService.MouseIconEnabled = true
	ocultarRifle(false)
end

-- Saca el arma: primera persona mirando al carril, animación y, al acabar, la mira
local function sacarArma()
	if animacion or apuntando then
		return
	end
	local personaje = jugador.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	local rifle = rifleEnMano()
	if humanoide and rifle then
		humanoide:EquipTool(rifle)
	end
	ocultarRifle(true)
	jugador.CameraMode = Enum.CameraMode.LockFirstPerson
	UserInputService.MouseIconEnabled = false
	local camara = workspace.CurrentCamera
	local ojo = camara.CFrame.Position
	camara.CFrame = CFrame.lookAt(ojo, ojo + Vector3.new(0, -0.05, -1))
	local partes = Rifle.crear(camara)
	Rifle.pintar(partes, Salvajes.nivelRifle)
	for _, p in partes do
		p.Anchored = true
	end
	animacion = { partes = partes, t = 0 }
end

local function suave(a)
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

local function animarArma(dt)
	animacion.t += dt
	local a = animacion.t / Config.TIEMPO_ANIMACION
	local camara = workspace.CurrentCamera
	if a >= 1 then
		quitarArma()
		apuntando = true
		mira.Enabled = true
		camara.FieldOfView = Config.ZOOM
		UserInputService.MouseDeltaSensitivity = 0.3
		return
	end
	-- 0 a 0,45: sube desde abajo · 0,45 a 0,7: carga el cerrojo · 0,7 a 1: se lo lleva al ojo
	local sube, ojo = suave(a / 0.45), suave((a - 0.7) / 0.3)
	local cerrojo = math.sin(math.clamp((a - 0.45) / 0.25, 0, 1) * math.pi)
	local base = camara.CFrame
		* CFrame.new(0.9 * (1 - ojo), -2.6 + 1.9 * sube + 0.05 * ojo, -2.2 + 0.5 * ojo)
		* CFrame.Angles(-0.9 * (1 - sube) + cerrojo * 0.08, 0.5 * (1 - sube), -0.5 * (1 - sube) + cerrojo * 0.15)
	for i, p in animacion.partes do
		local pos = Rifle.PIEZAS[i][3]
		if p.Name == "Cerrojo" then
			pos += Vector3.new(0, 0, cerrojo * 0.6)
		end
		p.CFrame = base * CFrame.new(pos.X, pos.Y, pos.Z)
	end
	camara.FieldOfView = 70 - 30 * ojo
end

function Salvajes.bloquear(si)
	bloqueado = si
	if si and (apuntando or animacion) then
		bajarArma()
	end
end

local botonApuntar, botonDisparar
local estabaDentro = false
RunService.RenderStepped:Connect(function(dt)
	local ahora = workspace:GetServerTimeNow()
	for id, v in vistas do
		local x, sentido = Formulas.posicion(v.datos, ahora)
		local salto = math.abs(math.sin(ahora * 5 + id)) * 0.6
		Modelo.colocar(v.modelo, Vector3.new(x, salto, -v.datos.z), Vector3.new(sentido, 0, 0.6))
	end

	local dentro = enLaLinea()
	if dentro and not estabaDentro and not bloqueado then
		sacarArma() -- al subir a la plataforma
	elseif (not dentro or bloqueado) and (apuntando or animacion) then
		bajarArma()
	end
	estabaDentro = dentro
	if animacion then
		animarArma(dt)
	end
	botonApuntar.Visible = dentro and not bloqueado and not animacion
	botonApuntar.Text = if apuntando then "Salir de\nla mira" else "Apuntar"
	botonDisparar.Visible = apuntando
end)

---------------------------------------------------------------- Disparar
-- Primer bicho que cruza la línea recta de la mira
local function apuntado(origen, dir)
	local mejor, menor = nil, math.huge
	for id, v in vistas do
		-- Esfera que cubre cuerpo y cabeza
		local escala = v.modelo:GetScale()
		local hacia = v.modelo:GetPivot().Position + Vector3.new(0, 0.8 * escala, 0) - origen
		local avance = hacia:Dot(dir)
		local radio = 3.1 * escala
		if avance > 0 and avance < menor and (hacia - dir * avance).Magnitude <= radio then
			mejor, menor = id, avance
		end
	end
	return mejor, menor
end

local function trazo(origen, dir, largo)
	local fin = origen + dir * largo
	local chispa = Interfaz.nuevo("Part", {
		Shape = Enum.PartType.Ball, Size = Vector3.new(1.5, 1.5, 1.5), Position = fin, Color = Color3.fromRGB(255, 230, 120),
		Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanQuery = false,
	}, carpeta)
	task.delay(0.15, function()
		chispa:Destroy()
	end)
end

local function retroceso()
	local camara = workspace.CurrentCamera
	camara.FieldOfView = Config.ZOOM + 5
	task.delay(0.12, function()
		if apuntando then
			camara.FieldOfView = Config.ZOOM
		end
	end)
end

-- El huevo cae donde estaba el bicho
local function soltarHuevo(c)
	local huevo = Modelo.huevo(c.e)
	huevo.Parent = carpeta
	local x = Formulas.posicion(c, workspace:GetServerTimeNow())
	local t = 0
	while t < 1.4 do
		t += RunService.RenderStepped:Wait()
		local alto = math.abs(math.cos(t * 5)) * 5 * math.max(0, 1 - t)
		Modelo.colocar(huevo, Vector3.new(x, alto, -c.z), Vector3.new(math.sin(t * 6), 0, 1))
	end
	huevo:Destroy()
end

local ultimo = -math.huge
local function disparar()
	if not apuntando or os.clock() - ultimo < Formulas.recarga(Salvajes.nivelRifle) then
		return
	end
	ultimo = os.clock()
	local cf = workspace.CurrentCamera.CFrame
	local id, dist = apuntado(cf.Position, cf.LookVector)
	retroceso()
	if not id then
		Interfaz.aviso("¡Fallaste!")
		return
	end
	trazo(cf.Position, cf.LookVector, dist)
	local v = vistas[id]
	local ok, r = pcall(function()
		return Remotes.Disparar:InvokeServer(id)
	end)
	if not ok or not r then
		return
	elseif r.motivo then
		Interfaz.aviso(r.motivo)
	elseif r.vida > 0 then
		Interfaz.aviso(`¡Le diste! Le queda {r.vida} de vida`)
		if vistas[id] then
			ponerVida(v, r.vida)
		end
	else
		task.spawn(soltarHuevo, v.datos)
		Huevo.poner(r.huevo)
	end
end

local ROJO, AZUL = Color3.fromRGB(210, 60, 60), Color3.fromRGB(65, 120, 220)
botonApuntar = Interfaz.boton(Interfaz.pantalla, "Apuntar", AZUL, {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, -70), Size = UDim2.fromOffset(100, 56), Visible = false,
}, function()
	if apuntando then
		bajarArma()
	else
		sacarArma()
	end
end)
botonDisparar = Interfaz.boton(Interfaz.pantalla, "DISPARAR", ROJO, {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 10), Size = UDim2.fromOffset(100, 90), Visible = false,
}, disparar)

-- Ratón: clic para sacar el arma y para disparar; clic derecho o Q para salir de la mira
UserInputService.InputBegan:Connect(function(input, enInterfaz)
	if enInterfaz or bloqueado then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if apuntando then
			disparar()
		elseif enLaLinea() then
			sacarArma()
		end
	elseif apuntando and (input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.Q) then
		bajarArma()
	end
end)
-- Móvil: toca para apuntar, arrastra para mover la mira y usa el botón DISPARAR
UserInputService.TouchTapInWorld:Connect(function(_, enInterfaz)
	if not enInterfaz and not bloqueado and not apuntando and enLaLinea() then
		sacarArma()
	end
end)

return Salvajes
