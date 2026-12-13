local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)

local PlayerService = {}
local carried = {} -- [player] = { zoneIndex, ... }
local stateEvent

function PlayerService.getCarried(player)
	carried[player] = carried[player] or {}
	return carried[player]
end

function PlayerService.pushState(player)
	local d = Data.get(player)
	if not d then return end
	stateEvent:FireClient(player, {
		coins = d.coins,
		speedLevel = d.speedLevel,
		skates = d.skates,
		equipped = d.equipped,
		carried = #PlayerService.getCarried(player),
	})
end

local function attachBoard(char, skate)
	local old = char:FindFirstChild("Skate")
	if old then old:Destroy() end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local board = Instance.new("Part")
	board.Name = "Skate"
	board.Size = Vector3.new(2, 0.3, 5)
	board.Color = skate.color
	board.Material = Enum.Material.Neon
	board.CanCollide = false
	board.Massless = true
	board.CFrame = hrp.CFrame * CFrame.new(0, -2.9, 0)
	board.Parent = char
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = hrp, board
	weld.Parent = board
	for _, dx in ipairs({ -0.8, 0.8 }) do
		for _, dz in ipairs({ -1.6, 1.6 }) do
			local w = Instance.new("Part")
			w.Shape = Enum.PartType.Ball
			w.Size = Vector3.new(0.6, 0.6, 0.6)
			w.Color = Color3.fromRGB(30, 30, 30)
			w.CanCollide = false
			w.Massless = true
			w.CFrame = board.CFrame * CFrame.new(dx, -0.3, dz)
			w.Parent = board
			local ww = Instance.new("WeldConstraint")
			ww.Part0, ww.Part1 = board, w
			ww.Parent = w
		end
	end
end

-- Le joueur glisse sur le skate : on coupe l'animation de course
local function disableRunAnimation(char, hum)
	local animate = char:WaitForChild("Animate", 5)
	if animate then animate.Disabled = true end
	local animator = hum:WaitForChild("Animator")
	for _, t in ipairs(animator:GetPlayingAnimationTracks()) do t:Stop() end
	animator.AnimationPlayed:Connect(function(track) track:Stop() end)
end

function PlayerService.applyStats(player)
	local d = Data.get(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (d and hum) then return end
	hum.WalkSpeed = Config.speedFor(d.speedLevel, d.equipped)
	attachBoard(char, Config.getSkate(d.equipped))
end

function PlayerService.init(remotes)
	stateEvent = remotes.State

	local function onPlayer(player)
		Data.load(player)
		player.CharacterAdded:Connect(function(char)
			carried[player] = {}
			local hum = char:WaitForChild("Humanoid")
			char:WaitForChild("HumanoidRootPart")
			PlayerService.applyStats(player)
			PlayerService.pushState(player)
			disableRunAnimation(char, hum)
			hum.Died:Connect(function()
				carried[player] = {}
				PlayerService.pushState(player)
			end)
		end)
		PlayerService.pushState(player)
	end

	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end
	Players.PlayerRemoving:Connect(function(p)
		Data.release(p)
		carried[p] = nil
	end)
	game:BindToClose(function()
		for _, p in ipairs(Players:GetPlayers()) do Data.save(p) end
	end)
end

return PlayerService
