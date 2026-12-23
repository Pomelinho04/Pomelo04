-- Dibuja las criaturas del carril y lanza los orbes al tocarlas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Criaturas = require(Shared.Criaturas)
local Formulas = require(Shared.Formulas)
local Modelo = require(Shared.Modelo)
local Interfaz = require(script.Parent.Interfaz)
local Remotes = ReplicatedStorage.Remotes

local Salvajes = {}
Salvajes.bloqueado = false -- true mientras hay una ventana abierta

local COLOR_RAREZA = {
	["Común"] = Color3.fromRGB(235, 235, 235),
	["Poco común"] = Color3.fromRGB(120, 230, 120),
	["Rara"] = Color3.fromRGB(100, 170, 255),
	["Épica"] = Color3.fromRGB(200, 110, 255),
	["Legendaria"] = Color3.fromRGB(255, 200, 60),
}

local vistas = {} -- [id] = { datos, modelo }
local capturando = {} -- el modelo espera a que llegue el orbe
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

local function poner(c)
	quitar(c.id)
	local e = Criaturas[c.e]
	local m = Modelo.construir(c.e, false)
	Modelo.etiqueta(m, `{e.nombre} Nv.{c.n}\n{e.rareza} · {c.z}`, COLOR_RAREZA[e.rareza])
	m.Parent = carpeta
	vistas[c.id] = { datos = c, modelo = m }
end

Remotes.Carril.OnClientEvent:Connect(function(que, dato)
	if que == "aparece" then
		poner(dato)
	elseif que == "todo" then
		for _, c in dato do
			poner(c)
		end
	elseif not capturando[dato] then
		quitar(dato)
	end
end)

RunService.RenderStepped:Connect(function()
	local ahora = workspace:GetServerTimeNow()
	for id, v in vistas do
		if not capturando[id] then
			local x, sentido = Formulas.posicion(v.datos, ahora)
			local salto = math.abs(math.sin(ahora * 5 + id)) * 0.6
			Modelo.colocar(v.modelo, Vector3.new(x, salto, -v.datos.z), Vector3.new(sentido, 0, 0.6))
		end
	end
end)

local function volarOrbe(destino)
	local personaje = Players.LocalPlayer.Character
	local origen = if personaje then personaje:GetPivot().Position + Vector3.new(0, 2, 0) else Vector3.new(0, 5, 5)
	local orbe = Instance.new("Part")
	orbe.Shape = Enum.PartType.Ball
	orbe.Size = Vector3.new(1.6, 1.6, 1.6)
	orbe.Color = Color3.fromRGB(80, 220, 255)
	orbe.Material = Enum.Material.Neon
	orbe.Anchored = true
	orbe.CanCollide = false
	orbe.CanQuery = false
	orbe.Parent = carpeta
	local dist = (destino - origen).Magnitude
	local dur = math.clamp(dist / 220, 0.25, 0.9)
	local t = 0
	while t < dur do
		t += RunService.RenderStepped:Wait()
		local a = math.min(t / dur, 1)
		orbe.Position = origen:Lerp(destino, a) + Vector3.new(0, math.sin(a * math.pi) * dist * 0.15, 0)
	end
	orbe:Destroy()
end

-- La criatura más cercana al dedo o al ratón (con margen, para que sea fácil en móvil)
local function elegir(pos)
	local mejor, menor = nil, 70
	for id, v in vistas do
		local p, visible = workspace.CurrentCamera:WorldToViewportPoint(v.modelo:GetPivot().Position)
		if visible and not capturando[id] then
			local dist = (Vector2.new(p.X, p.Y) - pos).Magnitude
			if dist < menor then
				mejor, menor = id, dist
			end
		end
	end
	return mejor
end

local ultimo = -math.huge
local function lanzar(pos)
	if Salvajes.bloqueado or os.clock() - ultimo < Config.ESPERA_LANZAR then
		return
	end
	local id = elegir(pos)
	if not id then
		return
	end
	ultimo = os.clock()
	local v = vistas[id]
	capturando[id] = true
	local ok, r = pcall(function()
		return Remotes.Lanzar:InvokeServer(id)
	end)
	r = ok and r or nil
	if r and r.lanzado then
		volarOrbe(v.modelo:GetPivot().Position)
		if r.atrapada then
			quitar(id)
			Interfaz.aviso(`¡Has atrapado a {Criaturas[v.datos.e].nombre}!` .. (if r.dorada then " ¡Es DORADA!" else ""))
		else
			Interfaz.aviso("¡Se ha soltado! Está más cansada, prueba otra vez")
		end
	elseif r then
		Interfaz.aviso(r.motivo)
		if r.motivo == "Se ha escapado" then
			quitar(id)
		end
	end
	capturando[id] = nil
	-- Pudo marcharse (o la atrapó otro) mientras volaba el orbe
	if vistas[id] and workspace:GetServerTimeNow() - v.datos.t0 > Config.VIDA_CRIATURA then
		quitar(id)
	end
end

UserInputService.InputBegan:Connect(function(input, enInterfaz)
	if not enInterfaz and input.UserInputType == Enum.UserInputType.MouseButton1 then
		lanzar(UserInputService:GetMouseLocation())
	end
end)
UserInputService.TouchTapInWorld:Connect(function(pos, enInterfaz)
	if not enInterfaz then
		lanzar(pos)
	end
end)

return Salvajes
