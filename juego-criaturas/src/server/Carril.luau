-- Aparición de criaturas salvajes. El servidor solo guarda datos;
-- cada cliente dibuja y anima los modelos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local remoto = ReplicatedStorage.Remotes.Carril

local Carril = {}
Carril.vivas = {} -- [id] = { id, e, n, z, zona, fase, vel, t0 }

local heridas = {} -- [id] = { [Player] = daño hecho }
local sigId = 1

local function crear(numZona)
	local zona = Config.ZONAS[numZona]
	local c = {
		id = sigId,
		e = Formulas.elegirEspecie(zona, math.random),
		n = math.random(zona.nivelMin, zona.nivelMax),
		z = math.random(zona.desde, zona.hasta),
		zona = numZona,
		fase = math.random() * 2 * Config.ANCHO_CARRIL,
		vel = 5 + math.random() * 6,
		t0 = workspace:GetServerTimeNow(),
	}
	sigId += 1
	Carril.vivas[c.id] = c
	heridas[c.id] = {}
	remoto:FireAllClients("aparece", c)
end

function Carril.quitar(id)
	Carril.vivas[id] = nil
	heridas[id] = nil
	remoto:FireAllClients("quita", id)
end

-- Suma el daño del jugador y devuelve el total que lleva hecho.
function Carril.herir(id, jugador, dano)
	local total = (heridas[id][jugador] or 0) + dano
	heridas[id][jugador] = total
	return total
end

function Carril.paso()
	local ahora = workspace:GetServerTimeNow()
	local cuenta = {}
	for id, c in Carril.vivas do
		if ahora - c.t0 > Config.VIDA_CRIATURA then
			Carril.quitar(id)
		else
			cuenta[c.zona] = (cuenta[c.zona] or 0) + 1
		end
	end
	for i in Config.ZONAS do
		if (cuenta[i] or 0) < Config.MAX_POR_ZONA then
			crear(i)
		end
	end
end

function Carril.enviarTodo(jugador)
	local lista = {}
	for _, c in Carril.vivas do
		table.insert(lista, c)
	end
	remoto:FireClient(jugador, "todo", lista)
end

return Carril
