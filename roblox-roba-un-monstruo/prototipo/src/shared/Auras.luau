--!strict
-- Auras: partículas y luz alrededor del jugador. Solo son decoración.
export type Aura = {
	Name: string, Source: string, Icon: string, Color: string, Color2: string,
	Texture: string, Rate: number, Size: number, Speed: number, Rise: number, Light: number,
}

local Auras = {}
Auras.Order = {} :: { string }
Auras.Items = {} :: { [string]: Aura }

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local function aura(id: string, item: Aura)
	table.insert(Auras.Order, id)
	Auras.Items[id] = item
end

aura("Chispas", { Name = "Aura de chispas", Source = "Renacer 2", Icon = "✨", Color = "#FFE066", Color2 = "#FFFFFF", Texture = SPARK, Rate = 14, Size = 0.5, Speed = 3, Rise = 2, Light = 0 })
aura("Fuego", { Name = "Aura de fuego", Source = "Renacer 4", Icon = "🔥", Color = "#FF6A13", Color2 = "#FFD21F", Texture = FIRE, Rate = 22, Size = 1.4, Speed = 3, Rise = 5, Light = 10 })
aura("Sombra", { Name = "Aura de sombra", Source = "Renacer 6", Icon = "🌑", Color = "#5B2AA8", Color2 = "#1C1240", Texture = SMOKE, Rate = 16, Size = 2, Speed = 2, Rise = 2, Light = 0 })
aura("Arcoiris", { Name = "Aura arcoíris", Source = "Renacer 8", Icon = "🌈", Color = "#FF4BD8", Color2 = "#5CFFE4", Texture = SPARK, Rate = 32, Size = 0.8, Speed = 5, Rise = 2, Light = 12 })
aura("Suprema", { Name = "Aura suprema", Source = "Renacer 10", Icon = "👑", Color = "#FFD21F", Color2 = "#FF8A5C", Texture = SPARK, Rate = 45, Size = 1.1, Speed = 6, Rise = 4, Light = 18 })
aura("Hojas", { Name = "Aura del bosque", Source = "Pase 6", Icon = "🍃", Color = "#74CB62", Color2 = "#D6F5A0", Texture = SPARK, Rate = 14, Size = 0.6, Speed = 3, Rise = 1, Light = 0 })
aura("Burbujas", { Name = "Aura de burbujas", Source = "Pase 2 premium", Icon = "🫧", Color = "#8EE3FF", Color2 = "#FFFFFF", Texture = SMOKE, Rate = 14, Size = 0.8, Speed = 2, Rise = 4, Light = 0 })
aura("Nieve", { Name = "Aura de nieve", Source = "Pase 4 premium", Icon = "❄️", Color = "#FFFFFF", Color2 = "#9BE8FF", Texture = SPARK, Rate = 26, Size = 0.5, Speed = 5, Rise = -2, Light = 8 })
aura("Rayos", { Name = "Aura eléctrica", Source = "Pase 6 premium", Icon = "⚡", Color = "#FFE53B", Color2 = "#8B4FE0", Texture = SPARK, Rate = 34, Size = 0.7, Speed = 10, Rise = 0, Light = 14 })
aura("Cosmos", { Name = "Aura del cosmos", Source = "Pase 7 premium", Icon = "🪐", Color = "#7A5CFF", Color2 = "#FF4BD8", Texture = SMOKE, Rate = 26, Size = 1.8, Speed = 3, Rise = 3, Light = 16 })
aura("Dorada", { Name = "Aura dorada", Source = "Índice dorado", Icon = "🐲", Color = "#FFD21F", Color2 = "#FFF3B0", Texture = SPARK, Rate = 55, Size = 1.2, Speed = 5, Rise = 5, Light = 22 })

return Auras
