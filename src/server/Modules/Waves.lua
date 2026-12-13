local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local Waves = {}
local THICK = 6

local function spawnWave(map, speed)
	local wave = Instance.new("Part")
	wave.Name = "Wave"
	wave.Anchored = true
	wave.CanCollide = false
	wave.CanTouch = false
	wave.Size = Vector3.new(Config.WIDTH + 4, 18, THICK)
	wave.Color = Color3.fromRGB(40, 140, 255)
	wave.Material = Enum.Material.Glass
	wave.Transparency = 0.3
	local z = map.zonesEnd + 10
	wave.Position = Vector3.new(0, 9, z)
	wave.Parent = Workspace

	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		local prev = z
		z -= speed * (1 + Config.WAVE_FAR_BONUS * math.clamp(z / map.zonesEnd, 0, 1)) * dt
		wave.Position = Vector3.new(0, 9, z)
		local lo, hi = z - THICK / 2, prev + THICK / 2
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			-- Sûr : derrière la ligne rouge, ou dans un trou (sous le niveau du sol)
			if hrp and hum and hum.Health > 0 then
				local pos = hrp.Position
				if pos.Z > 0 and pos.Z >= lo and pos.Z <= hi and pos.Y > 1 then
					hum.Health = 0
				end
			end
		end
		if z < 0 then
			conn:Disconnect()
			wave:Destroy()
		end
	end)
end

function Waves.start(map, remotes)
	task.spawn(function()
		while true do
			task.wait(Config.WAVE_INTERVAL)
			local speed = math.random(Config.WAVE_SPEED[1], Config.WAVE_SPEED[2])
			remotes.WaveWarning:FireAllClients(Config.WAVE_WARNING)
			task.wait(Config.WAVE_WARNING)
			spawnWave(map, speed)
		end
	end)
end

return Waves
