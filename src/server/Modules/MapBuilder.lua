local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local MapBuilder = {}

local function label(parent, text, size, color, offsetY)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(size or 260, 50)
	gui.StudsOffset = Vector3.new(0, offsetY or 4, 0)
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

local WOOD = Color3.fromRGB(140, 100, 60)
local SHOPS = {
	Skate = { title = "BOUTIQUE SKATE", color = Color3.fromRGB(60, 140, 255), x = -45 },
	Speed = { title = "BOUTIQUE VITESSE", color = Color3.fromRGB(255, 200, 40), x = 0 },
	Sell = { title = "VENDRE BRAINROTS", color = Color3.fromRGB(235, 70, 70), x = 45 },
}

function MapBuilder.build()
	local W, ZL, SAFE = Config.WIDTH, Config.ZONE_LENGTH, Config.SAFE_LENGTH
	local zonesEnd = ZL * #Config.Zones
	local folder = Instance.new("Folder")
	folder.Name = "Map"
	folder.Parent = Workspace

	local function part(size, cf, color, material, parent)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = parent or folder
		return p
	end

	local function invisible(cf)
		local p = part(Vector3.new(1, 1, 1), cf, Color3.new())
		p.Transparency = 1
		p.CanCollide = false
		return p
	end

	local function ground(a, b, color)
		if b - a <= 0 then return end
		part(Vector3.new(W, 4, b - a), CFrame.new(0, -2, (a + b) / 2), color)
	end

	local function slope(a, b, color) -- rampe entre deux points (y, z)
		local cf = CFrame.lookAt((a + b) / 2, b)
		part(Vector3.new(W, 1, (b - a).Magnitude), cf - cf.UpVector * 0.5, color)
	end

	-- Zone de sécurité
	ground(-SAFE, 0, Color3.fromRGB(90, 190, 90))
	part(Vector3.new(W, 0.2, 2), CFrame.new(0, 0.1, 0), Color3.fromRGB(255, 0, 0), Enum.Material.Neon).CanCollide = false
	label(invisible(CFrame.new(0, 12, -6)), "ZONE DE SÉCURITÉ", 420, Color3.fromRGB(120, 255, 120))

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.Position = Vector3.new(0, 0.5, -SAFE + 12)
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Parent = folder

	-- Zones + fosses + portails de vitesse
	local pits, zoneRanges = {}, {}
	local D, R = Config.PIT_DEPTH, Config.PIT_RAMP
	local pitColor = Color3.fromRGB(25, 25, 30)
	for i, zone in ipairs(Config.Zones) do
		local z0 = (i - 1) * ZL
		zoneRanges[i] = { z0 + 4, z0 + ZL - 4 }
		local cursor = z0
		for _, off in ipairs(Config.pitOffsets(i)) do
			local p0, p1 = z0 + off, z0 + off + Config.PIT_LENGTH
			ground(cursor, p0, zone.color)
			part(Vector3.new(W, 4, p1 - p0), CFrame.new(0, -D - 2, (p0 + p1) / 2), pitColor)
			slope(Vector3.new(0, 0, p0), Vector3.new(0, -D, p0 + R), pitColor)
			slope(Vector3.new(0, -D, p1 - R), Vector3.new(0, 0, p1), pitColor)
			for _, z in ipairs({ p0, p1 }) do
				part(Vector3.new(W, 0.1, 1), CFrame.new(0, 0.05, z), Color3.fromRGB(255, 220, 0), Enum.Material.Neon).CanCollide = false
			end
			table.insert(pits, { p0, p1 })
			cursor = p1
		end
		ground(cursor, z0 + ZL, zone.color)
		label(invisible(CFrame.new(0, 14, z0 + 3)), zone.name, 420, zone.color)

		local need = Config.ZoneMinSpeed[i]
		if need > 0 then
			local gate = part(Vector3.new(W, 30, 1), CFrame.new(0, 15, z0), Color3.fromRGB(255, 40, 40), Enum.Material.Neon)
			gate.Transparency = 0.7
			gate.CanCollide = false
			label(gate, ("🔒 Vitesse requise : %d"):format(need), 420, Color3.fromRGB(255, 120, 120), 8)
		end
	end

	-- Murs
	local total = SAFE + zonesEnd
	local wall = Color3.fromRGB(40, 40, 55)
	for _, x in ipairs({ -W / 2 - 1, W / 2 + 1 }) do
		part(Vector3.new(2, 60, total), CFrame.new(x, 26, (zonesEnd - SAFE) / 2), wall)
	end
	part(Vector3.new(W + 4, 60, 2), CFrame.new(0, 26, zonesEnd + 1), wall)
	part(Vector3.new(W + 4, 60, 2), CFrame.new(0, 26, -SAFE - 1), wall)

	-- Boutiques (bâtiments ouverts côté entrée, comptoir, étagères, vendeur)
	local cz = -SAFE + 40
	for kind, info in pairs(SHOPS) do
		local model = Instance.new("Model")
		model.Name = "Shop_" .. kind
		local base = CFrame.new(info.x, 0, cz)
		local function p(size, offset, color, mat)
			return part(size, base * offset, color, mat, model)
		end
		local wallColor = Color3.fromRGB(235, 225, 205)

		p(Vector3.new(24, 0.6, 16), CFrame.new(0, 0.3, 0), WOOD, Enum.Material.WoodPlanks)
		p(Vector3.new(24, 12, 1), CFrame.new(0, 6.6, 7.5), wallColor)
		p(Vector3.new(1, 12, 16), CFrame.new(-11.5, 6.6, 0), wallColor)
		p(Vector3.new(1, 12, 16), CFrame.new(11.5, 6.6, 0), wallColor)
		local roof = p(Vector3.new(26, 1, 18), CFrame.new(0, 13, 0), info.color)
		local light = Instance.new("PointLight")
		light.Range = 30
		light.Parent = roof

		-- auvent rayé
		for s = 0, 5 do
			local c = (s % 2 == 0) and info.color or Color3.new(1, 1, 1)
			p(Vector3.new(26 / 6, 0.5, 6), CFrame.new(-13 + 26 / 12 + s * 26 / 6, 10.6, -10.6) * CFrame.Angles(math.rad(-20), 0, 0), c)
		end

		-- enseigne
		local sign = p(Vector3.new(20, 4, 1), CFrame.new(0, 15.5, -8.5), Color3.fromRGB(30, 30, 40))
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 50
		sg.Parent = sign
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = info.title
		t.TextScaled = true
		t.Font = Enum.Font.FredokaOne
		t.TextColor3 = info.color
		t.Parent = sg

		-- comptoir (c'est lui qui porte l'interaction)
		local counter = p(Vector3.new(16, 3.5, 3), CFrame.new(0, 2.35, -5), WOOD, Enum.Material.Wood)
		counter:SetAttribute("Shop", kind)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = kind == "Sell" and "Vendre" or "Ouvrir"
		prompt.ObjectText = info.title
		prompt.MaxActivationDistance = 14
		prompt.RequiresLineOfSight = false
		prompt.Parent = counter

		-- étagères + articles
		local items = {}
		if kind == "Skate" then
			for _, s in ipairs(Config.Skates) do table.insert(items, s.color) end
		elseif kind == "Speed" then
			for _, c in ipairs({ "FFD400", "FF8A00", "FF3B3B", "FF3BD0", "8A3BFF", "3BC8FF" }) do
				table.insert(items, Color3.fromHex(c))
			end
		else
			for _, z in ipairs(Config.Zones) do table.insert(items, z.color) end
		end
		local per = math.ceil(#items / 2)
		for shelf = 1, 2 do
			local y = shelf == 1 and 4 or 8
			p(Vector3.new(20, 0.5, 2), CFrame.new(0, y, 6), WOOD, Enum.Material.Wood)
			for n = 1, per do
				local color = items[(shelf - 1) * per + n]
				if color then
					local x = -9 + (n - 0.5) * (18 / per)
					if kind == "Skate" then
						p(Vector3.new(1.4, 0.3, 3.2), CFrame.new(x, y + 0.5, 6) * CFrame.Angles(0, 0, math.rad(15)), color, Enum.Material.Neon)
					elseif kind == "Speed" then
						p(Vector3.new(1.4, 1.4, 1.4), CFrame.new(x, y + 1, 6) * CFrame.Angles(math.rad(45), math.rad(45), 0), color, Enum.Material.Neon)
					else
						local b = p(Vector3.new(1.6, 1.6, 1.6), CFrame.new(x, y + 1.1, 6), color, Enum.Material.Neon)
						b.Shape = Enum.PartType.Ball
					end
				end
			end
		end

		-- vendeur
		local skin = Color3.fromRGB(255, 204, 153)
		p(Vector3.new(0.9, 2, 0.9), CFrame.new(-0.5, 1.6, 0), Color3.fromRGB(40, 40, 60))
		p(Vector3.new(0.9, 2, 0.9), CFrame.new(0.5, 1.6, 0), Color3.fromRGB(40, 40, 60))
		p(Vector3.new(2, 2.2, 1.1), CFrame.new(0, 3.7, 0), info.color)
		p(Vector3.new(0.7, 2, 0.7), CFrame.new(-1.4, 3.6, 0), skin)
		p(Vector3.new(0.7, 2, 0.7), CFrame.new(1.4, 3.6, 0), skin)
		local head = p(Vector3.new(1.5, 1.5, 1.5), CFrame.new(0, 5.4, 0), skin)
		head.Shape = Enum.PartType.Ball
		for _, ex in ipairs({ -0.3, 0.3 }) do
			local eye = p(Vector3.new(0.2, 0.2, 0.2), CFrame.new(ex, 5.5, -0.7), Color3.new())
			eye.Shape = Enum.PartType.Ball
		end

		model.Parent = folder
	end

	return { pits = pits, zoneRanges = zoneRanges, zonesEnd = zonesEnd, folder = folder }
end

return MapBuilder
