-- Las piezas del francotirador: { nombre, tamaño, posición }. Apunta hacia -Z.
-- Lo usan el rifle que llevas en la mano y la animación de apuntar.
local Rifle = {}

Rifle.PIEZAS = {
	{ "Handle", Vector3.new(0.35, 0.6, 1.8), Vector3.new(0, 0, 0) },
	{ "Culata", Vector3.new(0.35, 0.9, 1.2), Vector3.new(0, -0.15, 1.5) },
	{ "Canon", Vector3.new(0.22, 0.22, 4), Vector3.new(0, 0.15, -2.8) },
	{ "Boca", Vector3.new(0.36, 0.36, 0.6), Vector3.new(0, 0.15, -4.9) },
	{ "Mira", Vector3.new(0.35, 0.35, 1.3), Vector3.new(0, 0.65, 0) },
	{ "Soporte", Vector3.new(0.12, 0.3, 0.6), Vector3.new(0, 0.4, 0) },
	{ "Cargador", Vector3.new(0.25, 0.7, 0.4), Vector3.new(0, -0.6, -0.4) },
	{ "Cerrojo", Vector3.new(0.5, 0.14, 0.14), Vector3.new(0.35, 0.2, 0.5) },
}

-- Color del arma según lo mejorada que esté (niveles 0, 2, 4, 6 y 8)
local COLORES = {
	Color3.fromRGB(95, 65, 40), Color3.fromRGB(60, 110, 70), Color3.fromRGB(50, 95, 190), Color3.fromRGB(140, 60, 190), Color3.fromRGB(240, 180, 40),
}
local METAL = Color3.fromRGB(40, 42, 50)

function Rifle.pintar(partes, nivel)
	for _, p in partes do
		if p:IsA("BasePart") then
			p.Color = if p.Name == "Handle" or p.Name == "Culata" then COLORES[nivel // 2 + 1] else METAL
		end
	end
end

function Rifle.crear(padre)
	local partes = {}
	for i, d in Rifle.PIEZAS do
		local p = Instance.new("Part")
		p.Name = d[1]
		p.Size = d[2]
		p.Position = d[3]
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.Parent = padre
		partes[i] = p
	end
	Rifle.pintar(partes, 0)
	return partes
end

return Rifle
