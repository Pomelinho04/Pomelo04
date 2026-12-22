-- Convierte las piezas de los módulos de arte en Parts.
local Shapes = {}

-- Un óvalo que choca usa un cilindro de pie como cuerpo: una caja tendría esquinas invisibles.
local function isOval(piece)
	return piece.k == "ball" and piece.solid == true and piece.s[1] == piece.s[3] and piece.s[1] ~= piece.s[2]
end

function Shapes.offset(piece)
	local r = piece.r or { 0, 0, 0 }
	local cf = CFrame.new(piece.p[1], piece.p[2], piece.p[3])
		* CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
	if piece.k == "cyl" or isOval(piece) then
		-- Los cilindros de Roblox están tumbados sobre el eje X.
		cf *= CFrame.Angles(0, 0, math.rad(90))
	end
	return cf
end

function Shapes.size(piece)
	if piece.k == "cyl" or isOval(piece) then
		return Vector3.new(piece.s[2], piece.s[1], piece.s[1])
	end
	return Vector3.new(piece.s[1], piece.s[2], piece.s[3])
end

function Shapes.make(piece)
	local part = Instance.new(if piece.k == "wedge" then "WedgePart" else "Part")
	if piece.k == "cyl" then
		part.Shape = Enum.PartType.Cylinder
	elseif piece.k == "ball" and piece.solid and piece.s[1] == piece.s[2] and piece.s[1] == piece.s[3] then
		part.Shape = Enum.PartType.Ball
	elseif piece.k == "ball" then
		if isOval(piece) then
			part.Shape = Enum.PartType.Cylinder
		end
		-- Con la malla puede ser un óvalo; Shape = Ball solo permite esferas.
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	part.Name = piece.tag or "Pieza"
	part.Size = Shapes.size(piece)
	part.Color = Color3.fromHex(piece.c)
	part.Material = Enum.Material[piece.m or "SmoothPlastic"]
	part.Transparency = piece.t or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.CastShadow = piece.shadow ~= false
	part.CanCollide = piece.solid == true
	part.CanTouch = false
	part.CanQuery = piece.solid == true
	if piece.light then
		local light = Instance.new("PointLight")
		light.Range = piece.light
		light.Color = part.Color
		light.Parent = part
	end
	return part
end

-- ¿Se pinta esta pieza en los monstruos especiales? Los ojos, cejas y detalles blancos o negros no.
function Shapes.paintable(piece)
	return piece.tag ~= "eye" and piece.tag ~= "brow" and piece.c ~= "#FFFFFF" and piece.c ~= "#1B1622"
end

-- Color de una pieza de un monstruo arcoíris; con el tiempo va recorriendo todos.
function Shapes.rainbow(piece, time)
	return Color3.fromHSV((piece.p[2] * 0.22 + piece.p[1] * 0.12 + time) % 1, 0.72, 1)
end

-- Da a una pieza el aspecto de su variante: "Golden", "Rainbow" o "" (normal).
function Shapes.dress(part, piece, variant)
	if variant == "" or not Shapes.paintable(piece) then
		return
	end
	part.Color = if variant == "Rainbow" then Shapes.rainbow(piece, 0) else part.Color:Lerp(Color3.fromRGB(255, 200, 40), 0.8)
	part.Reflectance = 0.12
end

return Shapes
