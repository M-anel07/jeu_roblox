local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
for _, n in ipairs({ "State", "OpenShop", "Notify" }) do
	Instance.new("RemoteEvent", remotes).Name = n
end
Instance.new("RemoteFunction", remotes).Name = "Buy"
remotes.Parent = ReplicatedStorage

local Modules = script.Parent.Modules
local map = require(Modules.MapBuilder).build()
require(Modules.PlayerService).init(remotes)
require(Modules.Shops).init(map, remotes)
require(Modules.Brainrots).start(map)
require(Modules.Waves).start(map, remotes)
require(Modules.Gates).start(map, remotes)
