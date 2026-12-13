local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local PlayerService = require(script.Parent.PlayerService)

local Shops = {}

local function sell(player)
	local list = PlayerService.getCarried(player)
	local d = Data.get(player)
	if not d or #list == 0 then return end
	local total = 0
	for _, zoneIndex in ipairs(list) do
		total += Config.Zones[zoneIndex].value
	end
	d.coins += total
	table.clear(list)
	PlayerService.pushState(player)
end

local function buy(player, kind, id)
	local d = Data.get(player)
	if not d then return false end

	if kind == "Speed" then
		local nextLevel = d.speedLevel + 1
		if nextLevel > Config.MAX_SPEED_LEVEL then return false end
		local cost = Config.speedCost(nextLevel)
		if d.coins < cost then return false end
		d.coins -= cost
		d.speedLevel = nextLevel
	elseif kind == "Skate" then
		local skate = type(id) == "string" and Config.getSkate(id)
		if not skate then return false end
		if not d.skates[id] then
			if d.coins < skate.price then return false end
			d.coins -= skate.price
			d.skates[id] = true
		end
		d.equipped = id
	else
		return false
	end

	PlayerService.applyStats(player)
	PlayerService.pushState(player)
	return true
end

function Shops.init(map, remotes)
	for _, stand in ipairs(map.folder:GetDescendants()) do
		local kind = stand:GetAttribute("Shop")
		local prompt = kind and stand:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Triggered:Connect(function(player)
				if kind == "Sell" then
					sell(player)
				else
					remotes.OpenShop:FireClient(player, kind)
				end
			end)
		end
	end
	remotes.Buy.OnServerInvoke = buy
end

return Shops
