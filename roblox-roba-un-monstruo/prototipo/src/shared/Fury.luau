--!strict
-- Reglas de la Furia, sin nada de Roblox dentro: así se pueden probar solas.
-- key: posición en Fury.KEYS de la letra que hay que pulsar.

export type Rules = {
	Max: number,
	PromptEvery: number,
	PromptWindow: number,
	LatencyGrace: number,
	Success: number,
	Fail: number,
	Hit: number,
	StolenExtra: number,
}
export type Prompt = { id: number, key: number, deadline: number }
export type State = {
	rules: Rules,
	rate: number,
	value: number,
	nextPromptAt: number,
	lastId: number,
	prompt: Prompt?,
}

local Fury = {}
Fury.KEYS = { "W", "A", "S", "D" }

function Fury.new(rules: Rules, baseRate: number, stolen: boolean, now: number): State
	return {
		rules = rules,
		rate = baseRate + (if stolen then rules.StolenExtra else 0),
		value = 0,
		nextPromptAt = now + rules.PromptEvery,
		lastId = 0,
		prompt = nil,
	}
end

function Fury.add(state: State, amount: number)
	state.value = math.clamp(state.value + amount, 0, state.rules.Max)
end

function Fury.escaped(state: State): boolean
	return state.value >= state.rules.Max
end

-- Avanza el tiempo. Devuelve si ha caducado una letra y la letra nueva, si toca.
function Fury.step(state: State, dt: number, now: number, randomKey: () -> number): (boolean, Prompt?)
	Fury.add(state, state.rate * dt)

	local missed = false
	local current = state.prompt
	if current and now > current.deadline then
		state.prompt = nil
		missed = true
		Fury.add(state, state.rules.Fail)
	end

	if now >= state.nextPromptAt and state.prompt == nil then
		state.nextPromptAt += state.rules.PromptEvery
		state.lastId += 1
		local prompt: Prompt = {
			id = state.lastId,
			key = randomKey(),
			deadline = now + state.rules.PromptWindow + state.rules.LatencyGrace,
		}
		state.prompt = prompt
		return missed, prompt
	end
	return missed, nil
end

-- true = acierto, false = fallo, nil = respuesta que no corresponde (se ignora).
function Fury.answer(state: State, id: number, key: number, now: number): boolean?
	local current = state.prompt
	if current == nil or current.id ~= id or now > current.deadline then
		return nil
	end
	state.prompt = nil
	local success = key == current.key
	Fury.add(state, if success then state.rules.Success else state.rules.Fail)
	return success
end

return Fury
