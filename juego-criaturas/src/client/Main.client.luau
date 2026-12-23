-- Cliente: barra superior, ventanas de equipo, tienda y combate.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Config = require(Shared:WaitForChild("Config"))
local Criaturas = require(Shared:WaitForChild("Criaturas"))
local Formulas = require(Shared:WaitForChild("Formulas"))
local UI = require(script.Parent:WaitForChild("Interfaz"))
local Salvajes = require(script.Parent:WaitForChild("Salvajes"))

local jugador = Players.LocalPlayer
local rgb = Color3.fromRGB
local VERDE, AZUL, ROJO, NARANJA, GRIS = rgb(60, 170, 90), rgb(65, 120, 220), rgb(200, 70, 70), rgb(225, 140, 40), rgb(95, 100, 115)
local IZQ = Enum.TextXAlignment.Left
local TIPO = { fuego = "Fuego", agua = "Agua", planta = "Planta", electrico = "Eléctrico", roca = "Roca", sombra = "Sombra", luz = "Luz" }

local estado, ingreso = nil, 0
local ventanas, pintar = {}, {}
local abierta = nil

local function abrir(nombre)
	abierta = nombre
	for n, v in ventanas do
		v.Visible = n == nombre
	end
	Salvajes.bloqueado = nombre ~= nil
	if nombre and pintar[nombre] then
		pintar[nombre]()
	end
end
local function cerrar()
	abrir(nil)
end

local function accion(nombre, arg)
	local error = Remotes.Accion:InvokeServer(nombre, arg)
	if error then
		UI.aviso(error)
	end
end

---------------------------------------------------------------- Barra superior y botones
local barra = UI.redondo(UI.nuevo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0.6, 0, 0, 46),
	BackgroundColor3 = rgb(28, 32, 48), BackgroundTransparency = 0.2,
}, UI.pantalla))
UI.nuevo("UISizeConstraint", { MaxSize = Vector2.new(460, 46) }, barra)
local textoDinero = UI.texto(barra, { Size = UDim2.fromScale(0.5, 1), Font = Enum.Font.GothamBold, TextColor3 = rgb(140, 240, 140) })
local textoAlcance = UI.texto(barra, { Size = UDim2.fromScale(0.5, 1), Position = UDim2.fromScale(0.5, 0) })

local function pintarBarra()
	textoDinero.Text = `${Formulas.corto(jugador:GetAttribute("Dinero") or 0)}  (+{Formulas.corto(ingreso)}/s)`
	textoAlcance.Text = `Alcance: {estado and math.floor(estado.alcance) or 0}`
end
jugador:GetAttributeChangedSignal("Dinero"):Connect(pintarBarra)

for i, b in { { "Equipo", "equipo", VERDE }, { "Tienda", "tienda", AZUL }, { "Combates", "lideres", ROJO } } do
	UI.boton(UI.pantalla, b[1], b[3], {
		Position = UDim2.new(0, 8, 0.5, -84 + (i - 1) * 56), Size = UDim2.fromOffset(100, 48),
	}, function()
		if estado and #estado.criaturas > 0 and abierta ~= "combate" then
			abrir(if abierta == b[2] then nil else b[2])
		end
	end)
end

---------------------------------------------------------------- Elegir compañero inicial
do
	local v, lista = UI.ventana("Elige tu compañero", nil)
	ventanas.inicial = v
	for i, id in Config.INICIALES do
		local e = Criaturas[id]
		local c = rgb(e.color[1], e.color[2], e.color[3])
		UI.boton(lista, `{e.nombre}\nTipo {TIPO[e.tipo]}`, c:Lerp(Color3.new(0, 0, 0), 0.3), {
			Size = UDim2.new(1, -10, 0, 80), LayoutOrder = i, ZIndex = 6, TextSize = 20,
		}, function()
			accion("inicial", id)
		end)
	end
end

---------------------------------------------------------------- Equipo
do
	local v, lista = UI.ventana("Tus criaturas", cerrar)
	ventanas.equipo = v
	function pintar.equipo()
		UI.vaciar(lista)
		local orden = table.clone(estado.criaturas)
		table.sort(orden, function(a, b)
			local ea, eb = table.find(estado.equipo, a.uid) ~= nil, table.find(estado.equipo, b.uid) ~= nil
			if ea ~= eb then
				return ea
			end
			local ia, ib = Formulas.ingreso(a), Formulas.ingreso(b)
			if ia ~= ib then
				return ia > ib
			end
			return a.uid < b.uid
		end)
		for i, c in orden do
			local e = Criaturas[c.e]
			local enEquipo = table.find(estado.equipo, c.uid) ~= nil
			local f = UI.fila(lista, i)
			UI.texto(f, {
				Text = `{e.nombre}{if c.d then " (dorada)" else ""} Nv.{c.n} · {TIPO[e.tipo]}\n+{Formulas.corto(Formulas.ingreso(c))}/s · Exp {c.xp}/{Formulas.xpNecesaria(c.n)}`,
				Size = UDim2.new(1, -190, 1, 0), Position = UDim2.fromOffset(10, 0), TextXAlignment = IZQ, TextSize = 14, ZIndex = 5,
				TextColor3 = if c.d then rgb(255, 215, 80) else Color3.new(1, 1, 1),
			})
			UI.boton(f, if enEquipo then "En equipo" else "Al equipo", if enEquipo then VERDE else GRIS, {
				Size = UDim2.fromOffset(84, 40), Position = UDim2.new(1, -178, 0, 7), TextSize = 13, ZIndex = 6,
			}, function()
				accion("equipo", c.uid)
			end)
			local seguro = false
			local soltar
			soltar = UI.boton(f, `Soltar\n+${Formulas.corto(Formulas.valorVenta(c))}`, ROJO, {
				Size = UDim2.fromOffset(84, 40), Position = UDim2.new(1, -90, 0, 7), TextSize = 13, ZIndex = 6,
			}, function()
				if seguro then
					accion("soltar", c.uid)
				else
					seguro = true
					soltar.Text = "¿Seguro?"
				end
			end)
		end
	end
end

---------------------------------------------------------------- Tienda
do
	local v, lista = UI.ventana("Tienda", cerrar)
	ventanas.tienda = v
	function pintar.tienda()
		UI.vaciar(lista)
		for i, id in { "orbe", "suerte" } do
			local m, nivel = Config.MEJORAS[id], estado[id]
			local coste = Formulas.costeMejora(id, nivel)
			local f = UI.fila(lista, i)
			UI.texto(f, {
				Text = `{m.nombre}  {nivel}/{m.max}\n{m.texto}`, TextXAlignment = IZQ, ZIndex = 5, TextSize = 14,
				Size = UDim2.new(1, -140, 1, 0), Position = UDim2.fromOffset(10, 0),
			})
			UI.boton(f, if coste then "$" .. Formulas.corto(coste) else "Máximo", if coste then VERDE else GRIS, {
				Size = UDim2.fromOffset(110, 40), Position = UDim2.new(1, -118, 0, 7), ZIndex = 6,
			}, function()
				accion("mejora", id)
			end)
		end
	end
end

---------------------------------------------------------------- Combate
do
	local v, lista = UI.ventana("Combate", nil)
	ventanas.combate = v
	local ocupado = false
	local dibujar

	local function pedir(orden, arg)
		if ocupado then
			return
		end
		ocupado = true
		local ok, combate, eventos = pcall(function()
			return Remotes.Combate:InvokeServer(orden, arg)
		end)
		ocupado = false
		if ok and combate then
			abrir("combate")
			dibujar(combate, eventos)
		end
	end

	local function barraVida(orden, titulo, l, color)
		local f = UI.fila(lista, orden)
		UI.texto(f, {
			Text = `{titulo}: {l.nombre} Nv.{l.nivel} · {TIPO[l.tipo]}   {l.vida}/{l.max}`,
			Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 0), TextXAlignment = IZQ, TextSize = 14, ZIndex = 5,
		})
		local fondo = UI.redondo(UI.nuevo("Frame", {
			Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 32), BackgroundColor3 = rgb(20, 22, 32), ZIndex = 5,
		}, f), 6)
		UI.redondo(UI.nuevo("Frame", { Size = UDim2.fromScale(l.vida / l.max, 1), BackgroundColor3 = color, ZIndex = 6 }, fondo), 6)
	end

	function dibujar(c, eventos)
		UI.vaciar(lista)
		local yo = c.yo.equipo[c.yo.activo]
		barraVida(1, "Rival", c.rival.equipo[c.rival.activo], ROJO)
		barraVida(2, "Tú", yo, VERDE)
		UI.texto(lista, {
			Text = table.concat(eventos, "\n"), LayoutOrder = 3, Size = UDim2.new(1, -10, 0, 90),
			AutomaticSize = Enum.AutomaticSize.Y, TextSize = 15, ZIndex = 5,
		})
		if c.fin then
			UI.boton(lista, "Continuar", AZUL, { Size = UDim2.new(1, -10, 0, 48), LayoutOrder = 4, ZIndex = 6 }, function()
				abrir("lideres")
			end)
			return
		end
		local function boton(orden, texto, color, pulsar)
			UI.boton(lista, texto, color, { Size = UDim2.new(1, -10, 0, 40), LayoutOrder = orden, ZIndex = 6 }, pulsar)
		end
		boton(4, "Golpe (nunca falla)", AZUL, function()
			pedir("turno", "golpe")
		end)
		boton(5, `Ataque de {TIPO[yo.tipo]} (más fuerte, 80%)`, NARANJA, function()
			pedir("turno", "especial")
		end)
		for i, l in c.yo.equipo do
			if i ~= c.yo.activo and l.vida > 0 then
				boton(5 + i, `Cambiar a {l.nombre} ({TIPO[l.tipo]}, {l.vida}/{l.max})`, VERDE, function()
					pedir("turno", i)
				end)
			end
		end
		boton(20, "Rendirse", GRIS, function()
			if not ocupado then
				Remotes.Combate:InvokeServer("rendirse")
				abrir("lideres")
			end
		end)
	end

	local vl, listaLideres = UI.ventana("Líderes", cerrar)
	ventanas.lideres = vl
	function pintar.lideres()
		UI.vaciar(listaLideres)
		for i, l in Config.LIDERES do
			local vencido, libre = i <= estado.lider, i <= estado.lider + 1
			local f = UI.fila(listaLideres, i)
			local equipo = {}
			for _, r in l.equipo do
				table.insert(equipo, `{Criaturas[r[1]].nombre} {r[2]}`)
			end
			UI.texto(f, {
				Text = `{l.nombre}{if vencido then " (vencido)" else ""}\n{table.concat(equipo, ", ")}`,
				Size = UDim2.new(1, -140, 1, 0), Position = UDim2.fromOffset(10, 0), TextXAlignment = IZQ, TextSize = 14, ZIndex = 5,
			})
			local premio = if vencido then math.floor(l.premio * 0.1) else l.premio
			UI.boton(f, if libre then `Luchar\n${Formulas.corto(premio)}` else "Bloqueado", if libre then ROJO else GRIS, {
				Size = UDim2.fromOffset(110, 40), Position = UDim2.new(1, -118, 0, 7), TextSize = 14, ZIndex = 6,
			}, function()
				if libre then
					pedir("iniciar", i)
				end
			end)
		end
	end
end

---------------------------------------------------------------- Datos del servidor
Remotes.Aviso.OnClientEvent:Connect(UI.aviso)
Remotes.Estado.OnClientEvent:Connect(function(d, ing)
	estado, ingreso = d, ing
	pintarBarra()
	if #d.criaturas == 0 then
		abrir("inicial")
	elseif abierta == "inicial" then
		cerrar()
		UI.aviso("Toca una criatura del carril para lanzarle un orbe")
	elseif abierta and pintar[abierta] then
		pintar[abierta]()
	end
end)
