local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Images = require(ReplicatedStorage.Shared.BrainrotImages)
local PlayerService = require(script.Parent.PlayerService)

local Brainrots = {}

local function inPit(map, z)
	for _, pit in ipairs(map.pits) do
		if z > pit[1] - 5 and z < pit[2] + 5 then return true end
	end
	return false
end

local function randomPos(map, zoneIndex)
	local range = map.zoneRanges[zoneIndex]
	local half = Config.WIDTH / 2 - 8
	for _ = 1, 30 do
		local z = math.random(range[1], range[2])
		if not inPit(map, z) then
			return Vector3.new(math.random(-half, half), 2.5, z)
		end
	end
	return Vector3.new(0, 2.5, range[1])
end

local function spawnOne(map, zoneIndex)
	local zone = Config.Zones[zoneIndex]
	local name = zone.brainrots[math.random(#zone.brainrots)]

	local image = Images[name]
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.Position = randomPos(map, zoneIndex)
	if image then
		p.Size = Vector3.new(4, 4, 4)
		p.Transparency = 1
	else
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(3, 3, 3)
		p.Color = zone.color
		p.Material = Enum.Material.Neon
	end

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, image and 160 or 40)
	gui.StudsOffset = Vector3.new(0, image and 2.5 or 3, 0)
	gui.MaxDistance = 120
	if image then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(1, 0, 1, -40)
		img.BackgroundTransparency = 1
		img.Image = image
		img.ScaleType = Enum.ScaleType.Fit
		img.Parent = gui
	end
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, 0, 0, 40)
	t.Position = UDim2.new(0, 0, 1, -40)
	t.BackgroundTransparency = 1
	t.Text = name
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = zone.color
	t.TextStrokeTransparency = 0
	t.Parent = gui
	gui.Parent = p

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ramasser"
	prompt.ObjectText = name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = p

	prompt.Triggered:Connect(function(player)
		local list = PlayerService.getCarried(player)
		if #list >= Config.MAX_CARRY then return end
		table.insert(list, zoneIndex)
		PlayerService.pushState(player)
		p:Destroy()
		task.delay(5, spawnOne, map, zoneIndex)
	end)

	p.Parent = map.folder
end

function Brainrots.start(map)
	for i = 1, #Config.Zones do
		for _ = 1, Config.BRAINROTS_PER_ZONE do
			spawnOne(map, i)
		end
	end
end

return Brainrots
