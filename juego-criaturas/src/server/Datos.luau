-- Carga y guarda la partida de cada jugador.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Criaturas = require(ReplicatedStorage.Shared.Criaturas)

local Datos = {}
Datos.de = {} -- [Player] = datos

local noGuardar = {} -- jugadores cuya carga falló: no pisamos su partida buena
local almacen
pcall(function()
	-- Falla si el juego aún no está publicado; entonces se juega sin guardar
	almacen = DataStoreService:GetDataStore("SnipeaBichos_v2")
end)

local function nuevos()
	return {
		dinero = Config.DINERO_INICIAL,
		alcance = Config.ALCANCE_INICIAL,
		rifle = 0,
		mira = 0, -- mejora de alcance
		indice = {}, -- [especie] = variantes conseguidas (ver Formulas.apuntarIndice)
		suerte = 0,
		lider = 0, -- líderes vencidos
		sigUid = 1,
		criaturas = {}, -- { uid, e = especie, n = nivel, xp, v = variante }
		equipo = {}, -- uids
	}
end

local function intentar(f)
	local ok, r
	for i = 1, 3 do
		ok, r = pcall(f)
		if ok then
			return true, r
		end
		if i < 3 then
			task.wait(i)
		end
	end
	warn("[Datos] " .. tostring(r))
	return false, nil
end

-- Devuelve los datos y si la partida se podrá guardar.
function Datos.cargar(jugador)
	local d = nuevos()
	local ok, guardado = false, nil
	if almacen then
		ok, guardado = intentar(function()
			return almacen:GetAsync("j_" .. jugador.UserId)
		end)
	end
	if ok and guardado then
		for k, v in guardado do
			d[k] = v
		end
		-- Por si quitas una especie del juego más adelante
		for i = #d.criaturas, 1, -1 do
			if not Criaturas[d.criaturas[i].e] then
				table.remove(d.criaturas, i)
			end
		end
		for i = #d.equipo, 1, -1 do
			if not Datos.buscar(d, d.equipo[i]) then
				table.remove(d.equipo, i)
			end
		end
	end
	if not jugador.Parent then
		return nil, false -- se fue mientras cargaba
	end
	noGuardar[jugador] = not ok or nil
	Datos.de[jugador] = d
	return d, ok
end

function Datos.guardar(jugador)
	local d = Datos.de[jugador]
	if not d or noGuardar[jugador] or not almacen then
		return
	end
	intentar(function()
		almacen:UpdateAsync("j_" .. jugador.UserId, function()
			return d
		end)
	end)
end

function Datos.soltar(jugador)
	Datos.guardar(jugador)
	Datos.de[jugador] = nil
	noGuardar[jugador] = nil
end

function Datos.buscar(d, uid)
	for i, c in d.criaturas do
		if c.uid == uid then
			return c, i
		end
	end
	return nil
end

function Datos.anadir(d, especie, nivel, variante)
	local c = { uid = d.sigUid, e = especie, n = nivel, xp = 0, v = variante }
	d.sigUid += 1
	table.insert(d.criaturas, c)
	if #d.equipo < Config.TAM_EQUIPO then
		table.insert(d.equipo, c.uid)
	end
	return c
end

return Datos
