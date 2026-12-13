local DataStoreService = game:GetService("DataStoreService")

local store = DataStoreService:GetDataStore("BrainrotSkateV1")
local cache = {}
local Data = {}

local function default()
	return { coins = 0, speedLevel = 0, skates = { Basic = true }, equipped = "Basic" }
end

function Data.load(player)
	local ok, saved = pcall(store.GetAsync, store, tostring(player.UserId))
	local data = default()
	if ok and type(saved) == "table" then
		for k, v in pairs(saved) do data[k] = v end
	end
	cache[player] = data
	return data
end

function Data.get(player)
	return cache[player]
end

function Data.save(player)
	local data = cache[player]
	if data then
		pcall(store.SetAsync, store, tostring(player.UserId), data)
	end
end

function Data.release(player)
	Data.save(player)
	cache[player] = nil
end

return Data
