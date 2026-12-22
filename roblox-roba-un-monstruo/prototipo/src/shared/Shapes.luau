-- Convierte las piezas de MonsterArt y PropArt en Parts.
local Shapes = {}

function Shapes.offset(piece)
	local r = piece.r or { 0, 0, 0 }
	local cf = CFrame.new(piece.p[1], piece.p[2], piece.p[3])
		* CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
	if piece.k == "cyl" then
		-- Los cilindros de Roblox están tumbados sobre el eje X.
		cf *= CFrame.Angles(0, 0, math.rad(90))
	end
	return cf
end

function Shapes.size(piece)
	if piece.k == "cyl" then
		return Vector3.new(piece.s[2], piece.s[1], piece.s[1])
	end
	return Vector3.new(piece.s[1], piece.s[2], piece.s[3])
end

function Shapes.make(piece)
	local part = Instance.new(if piece.k == "wedge" then "WedgePart" else "Part")
	if piece.k == "cyl" then
		part.Shape = Enum.PartType.Cylinder
	elseif piece.k == "ball" then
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

return Shapes
