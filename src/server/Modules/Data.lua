local DataStoreService = game:GetService("DataStoreService")

local ok, store = pcall(DataStoreService.GetDataStore, DataStoreService, "BrainrotSkateV1")
if not ok then store = nil end -- jeu non publié : pas de sauvegarde
local cache = {}
local Data = {}

local function default()
	return { coins = 0, speedLevel = 0, skates = { Basic = true }, equipped = "Basic" }
end

function Data.load(player)
	local ok, saved = false, nil
	if store then ok, saved = pcall(store.GetAsync, store, tostring(player.UserId)) end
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
	if data and store then
		pcall(store.SetAsync, store, tostring(player.UserId), data)
	end
end

function Data.release(player)
	Data.save(player)
	cache[player] = nil
end

return Data
