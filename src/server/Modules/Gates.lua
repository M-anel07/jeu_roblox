local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.Shared.Config)

local Gates = {}

function Gates.start(map, remotes)
	local spawnCF = CFrame.new(0, 4, -Config.SAFE_LENGTH + 12)
	task.spawn(function()
		while true do
			task.wait(0.25)
			for _, p in ipairs(Players:GetPlayers()) do
				local char = p.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 and hrp.Position.Z > 0 then
					local idx = math.min(#Config.Zones, math.floor(hrp.Position.Z / Config.ZONE_LENGTH) + 1)
					local need = Config.ZoneMinSpeed[idx]
					if hum.WalkSpeed < need then
						hrp.CFrame = spawnCF
						remotes.Notify:FireClient(p, ("🔒 %s : vitesse %d requise (tu as %d)")
							:format(Config.Zones[idx].name, need, hum.WalkSpeed))
					end
				end
			end
		end
	end)
end

return Gates
