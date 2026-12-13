local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local MapBuilder = {}

local function label(parent, text, size, color)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(size or 260, 50)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.AlwaysOnTop = false
	gui.MaxDistance = 200
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = color or Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0
	t.Parent = gui
	gui.Parent = parent
end

function MapBuilder.build()
	local W, ZL, SAFE = Config.WIDTH, Config.ZONE_LENGTH, Config.SAFE_LENGTH
	local zonesEnd = ZL * #Config.Zones
	local folder = Instance.new("Folder")
	folder.Name = "Map"
	folder.Parent = Workspace

	local function part(size, cf, color, material)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = folder
		return p
	end

	local function ground(a, b, color, material)
		if b - a <= 0 then return end
		part(Vector3.new(W, 4, b - a), CFrame.new(0, -2, (a + b) / 2), color, material)
	end

	local function ramp(p0, p1, color) -- descend de (p0, y=0) à (p1, y=-depth)
		local D = Config.PIT_DEPTH
		local a, b = Vector3.new(0, 0, p0), Vector3.new(0, -D, p1)
		local len = (b - a).Magnitude
		local cf = CFrame.lookAt((a + b) / 2, b)
		cf = cf - cf.UpVector * 0.5
		part(Vector3.new(W, 1, len), cf, color)
	end

	-- Zone de sécurité
	ground(-SAFE, 0, Color3.fromRGB(90, 190, 90), Enum.Material.Grass)
	part(Vector3.new(W, 0.2, 2), CFrame.new(0, 0.1, 0), Color3.fromRGB(255, 0, 0), Enum.Material.Neon).CanCollide = false
	local safeSign = part(Vector3.new(1, 1, 1), CFrame.new(0, 12, -6), Color3.new(), nil)
	safeSign.Transparency = 1
	safeSign.CanCollide = false
	label(safeSign, "ZONE DE SÉCURITÉ", 420, Color3.fromRGB(120, 255, 120))

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.Position = Vector3.new(0, 0.5, -SAFE + 12)
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Parent = folder

	-- Zones + fosses
	local pits = {}
	local zoneRanges = {}
	local pitColor = Color3.fromRGB(25, 25, 30)
	for i, zone in ipairs(Config.Zones) do
		local z0 = (i - 1) * ZL
		zoneRanges[i] = { z0 + 4, z0 + ZL - 4 }
		local cursor = z0
		for _, off in ipairs(Config.PIT_OFFSETS) do
			local p0, p1 = z0 + off, z0 + off + Config.PIT_LENGTH
			ground(cursor, p0, zone.color, Enum.Material.SmoothPlastic)
			part(Vector3.new(W, 4, p1 - p0), CFrame.new(0, -Config.PIT_DEPTH - 2, (p0 + p1) / 2), pitColor)
			ramp(p0, p0 + Config.PIT_RAMP, pitColor)
			-- rampe de sortie (symétrique)
			local D = Config.PIT_DEPTH
			local a, b = Vector3.new(0, -D, p1 - Config.PIT_RAMP), Vector3.new(0, 0, p1)
			local cf = CFrame.lookAt((a + b) / 2, b)
			part(Vector3.new(W, 1, (b - a).Magnitude), cf - cf.UpVector * 0.5, pitColor)
			-- bandes d'avertissement
			for _, z in ipairs({ p0, p1 }) do
				part(Vector3.new(W, 0.1, 1), CFrame.new(0, 0.05, z), Color3.fromRGB(255, 220, 0), Enum.Material.Neon).CanCollide = false
			end
			table.insert(pits, { p0, p1 })
			cursor = p1
		end
		ground(cursor, z0 + ZL, zone.color, Enum.Material.SmoothPlastic)

		local sign = part(Vector3.new(1, 1, 1), CFrame.new(0, 14, z0 + 3), Color3.new(), nil)
		sign.Transparency = 1
		sign.CanCollide = false
		label(sign, zone.name, 420, zone.color)
	end

	-- Murs
	local total = SAFE + zonesEnd
	for _, x in ipairs({ -W / 2 - 1, W / 2 + 1 }) do
		part(Vector3.new(2, 60, total), CFrame.new(x, 26, (zonesEnd - SAFE) / 2), Color3.fromRGB(40, 40, 55))
	end
	part(Vector3.new(W + 4, 60, 2), CFrame.new(0, 26, zonesEnd + 1), Color3.fromRGB(40, 40, 55))
	part(Vector3.new(W + 4, 60, 2), CFrame.new(0, 26, -SAFE - 1), Color3.fromRGB(40, 40, 55))

	-- Boutiques
	local shops = { Skate = -45, Speed = 0, Sell = 45 }
	local shopInfo = {
		Skate = { "BOUTIQUE SKATE", Color3.fromRGB(80, 160, 255) },
		Speed = { "BOUTIQUE VITESSE", Color3.fromRGB(255, 220, 60) },
		Sell = { "VENDRE BRAINROTS", Color3.fromRGB(255, 100, 100) },
	}
	for kind, x in pairs(shops) do
		local stand = part(Vector3.new(12, 7, 8), CFrame.new(x, 3.5, -SAFE + 40), shopInfo[kind][2], Enum.Material.Neon)
		stand.Name = "Shop_" .. kind
		stand:SetAttribute("Shop", kind)
		label(stand, shopInfo[kind][1], 300)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = kind == "Sell" and "Vendre" or "Ouvrir"
		prompt.ObjectText = shopInfo[kind][1]
		prompt.MaxActivationDistance = 14
		prompt.RequiresLineOfSight = false
		prompt.Parent = stand
	end

	return { pits = pits, zoneRanges = zoneRanges, zonesEnd = zonesEnd, folder = folder }
end

return MapBuilder
