-- Ayudas para crear la interfaz.
local Ui = {}

function Ui.make(className, properties, parent)
	local object = Instance.new(className)
	for key, value in properties do
		object[key] = value
	end
	object.Parent = parent
	return object
end

function Ui.round(parent, radius)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

return Ui
