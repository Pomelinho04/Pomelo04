-- Uso: luau tests/furia.luau   (desde la carpeta prototipo)
local Config = require("../src/shared/Config")
local Fury = require("../src/shared/Fury")

local function right() return 1 end

-- Recorre un robo de 16 s fallando los tirones marcados en `mask`.
local function run(rate, stolen, seconds, mask, reaction)
	local s = Fury.new(Config.Fury, rate, stolen, 0)
	local dt, now, answerAt, pending = 1 / 60, 0, nil, nil
	while now < seconds do
		now += dt
		local _, p = Fury.step(s, dt, now, right)
		if p then pending, answerAt = p, now + reaction end
		if pending and now >= answerAt then
			local fail = bit32.btest(mask, bit32.lshift(1, pending.id - 1))
			Fury.answer(s, pending.id, if fail then -1 else 1, now)
			pending = nil
		end
		if Fury.escaped(s) then return false end
	end
	return true
end

local function bitcount(mask)
	local n = 0
	for i = 0, 5 do if bit32.btest(mask, bit32.lshift(1, i)) then n += 1 end end
	return n
end

-- Máximo de fallos que siempre se aguantan, caigan donde caigan.
local function tolerance(rate)
	local worst = 99
	for mask = 0, 63 do
		if not run(rate, true, 16, mask, 0.5) then worst = math.min(worst, bitcount(mask)) end
	end
	return math.min(worst - 1, 6)
end

local expected = { Comun = 4, PocoComun = 3, Raro = 3, Epico = 2, Legendario = 2, Mitico = 1, Secreto = 0 }
for _, name in Config.RarityOrder do
	local got = tolerance(Config.Rarities[name].Fury)
	print(name, "fallos permitidos:", got)
	assert(got == expected[name], name .. ": se esperaba " .. expected[name])
end

-- Respuestas inválidas (letra 1 buena, letra -1 mala)
local s = Fury.new(Config.Fury, 0, false, 0)
local _, p = Fury.step(s, 2.5, 2.5, right)
assert(p and p.id == 1)
assert(Fury.answer(s, 99, 1, 2.6) == nil, "id falso")
assert(Fury.answer(s, 1, -1, 2.6) == false and s.value == 10, "letra mala")
assert(Fury.answer(s, 1, 1, 2.7) == nil, "no se responde dos veces")
local _, p2 = Fury.step(s, 2.5, 5, right)
assert(Fury.answer(s, p2.id, 1, 5 + 1.3) == nil, "tarde")
local missed = Fury.step(s, 0, 6.3, right)
assert(missed and s.value == 20, "caducar cuenta como fallo")
Fury.add(s, 500)
assert(Fury.escaped(s) and s.value == 100)
print("OK")
