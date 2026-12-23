-- Servidor: aquí se decide todo (disparos, dinero, combates). El cliente solo pide.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Criaturas = require(Shared.Criaturas)
local Formulas = require(Shared.Formulas)
local Combate = require(Shared.Combate)
local Rifle = require(Shared.Rifle)
local Datos = require(script.Parent.Datos)
local Mundo = require(script.Parent.Mundo)
local Carril = require(script.Parent.Carril)
local Remotes = ReplicatedStorage.Remotes

local sesiones = {} -- [Player] = { ingreso, ultimo = {}, combate, numLider }

local function mejores(d)
	local lista = table.clone(d.criaturas)
	table.sort(lista, function(a, b)
		local ia, ib = Formulas.ingreso(a), Formulas.ingreso(b)
		if ia == ib then
			return a.uid < b.uid
		end
		return ia > ib
	end)
	local r = {}
	for i = 1, math.min(#lista, Config.HUECOS_TERRENO) do
		r[i] = lista[i]
	end
	return r
end

local function verDinero(jugador, d)
	jugador:SetAttribute("Dinero", d.dinero)
	jugador.leaderstats.Dinero.Value = math.floor(d.dinero)
	jugador.leaderstats["Líderes"].Value = d.lider
end

-- Llamar siempre que cambien los datos del jugador
local function actualizar(jugador, cambianCriaturas)
	local d, s = Datos.de[jugador], sesiones[jugador]
	if not d or not s then
		return
	end
	if cambianCriaturas then
		local lista = mejores(d)
		s.ingreso = 0
		for _, c in lista do
			s.ingreso += Formulas.ingreso(c)
		end
		Mundo.mostrar(jugador, lista)
	end
	verDinero(jugador, d)
	for _, sitio in { jugador.Character or false, jugador:FindFirstChild("Backpack") or false } do
		local rifle = sitio and sitio:FindFirstChild("Francotirador")
		if rifle then
			Rifle.pintar(rifle:GetChildren(), d.rifle)
		end
	end
	Remotes.Estado:FireClient(jugador, d, s.ingreso)
end

local function espera(s, clave, segundos)
	local ahora = os.clock()
	if ahora - (s.ultimo[clave] or -math.huge) < segundos then
		return false
	end
	s.ultimo[clave] = ahora
	return true
end

local function darXpEquipo(jugador, d, xp)
	for _, uid in d.equipo do
		local c = Datos.buscar(d, uid)
		if c then
			local subidos, antes = Formulas.darXp(c, xp)
			if antes then
				Formulas.apuntarIndice(d, c)
				Remotes.Aviso:FireClient(jugador, `¡{Criaturas[antes].nombre} evoluciona a {Criaturas[c.e].nombre}!`)
			elseif subidos > 0 then
				Remotes.Aviso:FireClient(jugador, `{Criaturas[c.e].nombre} sube al nivel {c.n}`)
			end
		end
	end
end

---------------------------------------------------------------- Disparos
local function enLaLinea(jugador)
	local personaje = jugador.Character
	return personaje ~= nil and personaje:GetPivot().Position.Z <= Config.FONDO_LINEA + 3 -- margen por el lag
		and math.abs(personaje:GetPivot().Position.X) <= Config.MEDIO_ANCHO_LINEA + 3
end

-- Con el inventario lleno se vende solo el que menos dinero da (nunca uno del equipo)
local function venderPeor(jugador, d)
	local peor
	for i, c in d.criaturas do
		if not table.find(d.equipo, c.uid) and (not peor or Formulas.ingreso(c) < Formulas.ingreso(d.criaturas[peor])) then
			peor = i
		end
	end
	local c = table.remove(d.criaturas, peor)
	d.dinero += Formulas.valorVenta(c)
	Remotes.Aviso:FireClient(jugador, `Inventario lleno: vendes a {Criaturas[c.e].nombre} por ${Formulas.corto(Formulas.valorVenta(c))}`)
end

-- El cliente dice a qué bicho ha acertado; aquí se comprueba que sea posible.
Remotes.Disparar.OnServerInvoke = function(jugador, id)
	local d, s = Datos.de[jugador], sesiones[jugador]
	if not d or not s or type(id) ~= "number" then
		return nil
	end
	local c = Carril.vivas[id]
	if not c then
		return { motivo = "Se ha escapado" }
	elseif #d.criaturas == 0 then
		return { motivo = "Elige primero tu compañero" }
	elseif not enLaLinea(jugador) then
		return { motivo = "Sube a la plataforma de tiro" }
	elseif c.z > Formulas.alcance(d) then
		return { motivo = `Está a {c.z} y tu bala llega a {math.floor(Formulas.alcance(d))}. Entrena o mejora el alcance` }
	elseif not espera(s, "disparo", Formulas.recarga(d.rifle) * 0.85) then
		return nil
	end

	local resta = Formulas.vidaSalvaje(c.e) - Carril.herir(id, jugador, Formulas.dano(d.rifle))
	if resta > 0 then
		return { vida = resta }
	end
	Carril.quitar(id)
	-- Suelta un huevo: aquí se decide la variante; el cliente solo enseña cómo se abre
	local nuevo = Datos.anadir(d, c.e, c.n, Formulas.elegirVariante(d.suerte, math.random))
	local primera, premio = Formulas.apuntarIndice(d, nuevo), nil
	if primera then
		premio = math.floor(Formulas.ingreso(nuevo) * 20)
		d.dinero += premio
	end
	if #d.criaturas > Config.MAX_CRIATURAS then
		venderPeor(jugador, d)
	end
	darXpEquipo(jugador, d, 4 + c.n * 2)
	actualizar(jugador, true)
	return { vida = 0, huevo = { e = c.e, n = c.n, v = nuevo.v, premio = premio } }
end

---------------------------------------------------------------- Equipo y tienda
local acciones = {}

function acciones.inicial(jugador, d, especie)
	if #d.criaturas == 0 and table.find(Config.INICIALES, especie) then
		Formulas.apuntarIndice(d, Datos.anadir(d, especie, 5, 1))
		actualizar(jugador, true)
	end
end

function acciones.equipo(jugador, d, uid)
	local i = table.find(d.equipo, uid)
	if i then
		if #d.equipo == 1 then
			return "Tu equipo no puede quedarse vacío"
		end
		table.remove(d.equipo, i)
	elseif not Datos.buscar(d, uid) then
		return nil
	elseif #d.equipo >= Config.TAM_EQUIPO then
		return `Máximo {Config.TAM_EQUIPO} en el equipo`
	else
		table.insert(d.equipo, uid)
	end
	actualizar(jugador, false)
	return nil
end

function acciones.soltar(jugador, d, uid)
	local c, i = Datos.buscar(d, uid)
	if not c then
		return nil
	elseif table.find(d.equipo, uid) then
		return "Sácala antes del equipo"
	end
	table.remove(d.criaturas, i)
	d.dinero += Formulas.valorVenta(c)
	actualizar(jugador, true)
	return nil
end

function acciones.mejora(jugador, d, id)
	if type(id) ~= "string" or not Config.MEJORAS[id] then
		return nil
	end
	local coste = Formulas.costeMejora(id, d[id])
	if not coste then
		return "Ya está al máximo"
	elseif d.dinero < coste then
		return "Te falta dinero"
	end
	d.dinero -= coste
	d[id] += 1
	actualizar(jugador, false)
	return nil
end

Remotes.Accion.OnServerInvoke = function(jugador, nombre, arg)
	local d = Datos.de[jugador]
	if not d or not sesiones[jugador] or type(nombre) ~= "string" or arg == nil then
		return nil
	end
	local f = acciones[nombre]
	return f and f(jugador, d, arg)
end

---------------------------------------------------------------- Combates
Remotes.Combate.OnServerInvoke = function(jugador, orden, arg)
	local d, s = Datos.de[jugador], sesiones[jugador]
	if not d or not s then
		return nil
	end

	if orden == "iniciar" then
		local lider = type(arg) == "number" and Config.LIDERES[arg]
		if not lider or arg > d.lider + 1 or #d.equipo == 0 then
			return nil
		end
		local mios = {}
		for _, uid in d.equipo do
			table.insert(mios, (Datos.buscar(d, uid)))
		end
		s.combate = Combate.nuevo(mios, lider.equipo)
		s.numLider = arg
		return s.combate, { `¡{lider.nombre} te desafía!` }
	elseif orden == "rendirse" then
		s.combate = nil
		return nil
	elseif orden ~= "turno" or not s.combate or not espera(s, "turno", Config.ESPERA_TURNO) then
		return nil
	end

	local combate = s.combate
	local eventos = Combate.turno(combate, arg, math.random)
	if not eventos then
		return nil
	end
	if combate.fin then
		s.combate = nil
		local lider = Config.LIDERES[s.numLider]
		local xp = 0
		for _, r in lider.equipo do
			xp += r[2] * 8
		end
		if combate.fin == "victoria" then
			local primera = s.numLider > d.lider
			local premio = if primera then lider.premio else math.floor(lider.premio * 0.1)
			d.dinero += premio
			d.lider = math.max(d.lider, s.numLider)
			table.insert(eventos, `¡Has ganado! +${Formulas.corto(premio)}`)
			darXpEquipo(jugador, d, xp)
		else
			table.insert(eventos, "Has perdido, pero tu equipo aprende algo.")
			darXpEquipo(jugador, d, xp * 0.25)
		end
		actualizar(jugador, true)
	end
	return combate, eventos
end

---------------------------------------------------------------- Jugadores
local function entrar(jugador)
	if sesiones[jugador] then
		return
	end
	local s = { ingreso = 0, ultimo = {} }
	sesiones[jugador] = s

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, nombre in { "Dinero", "Líderes" } do
		local v = Instance.new("NumberValue")
		v.Name = nombre
		v.Parent = stats
	end
	stats.Parent = jugador

	local d, guarda = Datos.cargar(jugador)
	if not d then
		sesiones[jugador] = nil
		return
	end
	Mundo.asignar(jugador)
	Carril.enviarTodo(jugador)
	actualizar(jugador, true)
	if not guarda then
		Remotes.Aviso:FireClient(jugador, "Aviso: esta partida no se guardará")
	end
end

local function salir(jugador)
	Mundo.liberar(jugador)
	sesiones[jugador] = nil
	Datos.soltar(jugador)
end

Mundo.construir()

for _, click in Mundo.munecos do
	click.MouseClick:Connect(function(jugador)
		local d, s = Datos.de[jugador], sesiones[jugador]
		if d and s and d.alcance < Config.ALCANCE_MAX and espera(s, "entrenar", Config.ESPERA_ENTRENAR) then
			d.alcance = math.min(Config.ALCANCE_MAX, d.alcance + Formulas.gananciaAlcance(d.alcance))
			actualizar(jugador, false)
		end
	end)
end

Players.PlayerAdded:Connect(entrar)
Players.PlayerRemoving:Connect(salir)
for _, jugador in Players:GetPlayers() do
	task.spawn(entrar, jugador)
end

game:BindToClose(function()
	local pendientes = 0
	for jugador in Datos.de do
		pendientes += 1
		task.spawn(function()
			Datos.guardar(jugador)
			pendientes -= 1
		end)
	end
	while pendientes > 0 do
		task.wait()
	end
end)

task.spawn(function()
	while true do
		task.wait(120)
		for _, jugador in Players:GetPlayers() do
			task.spawn(Datos.guardar, jugador)
		end
	end
end)

while true do
	Carril.paso()
	for jugador, s in sesiones do
		local d = Datos.de[jugador]
		if d then
			d.dinero += s.ingreso
			verDinero(jugador, d)
		end
	end
	task.wait(1)
end
