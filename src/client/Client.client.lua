local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.Shared.Config)
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local gui = Instance.new("ScreenGui")
gui.Name = "BrainrotUI"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function text(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.3
	t.TextScaled = true
	for k, v in pairs(props) do t[k] = v end
	t.Parent = parent
	return t
end

-- HUD
local hud = text(gui, { Size = UDim2.fromOffset(260, 70), Position = UDim2.fromOffset(12, 12),
	TextXAlignment = Enum.TextXAlignment.Left })
local warning = text(gui, { Size = UDim2.fromOffset(500, 60), Position = UDim2.new(0.5, -250, 0, 20),
	TextColor3 = Color3.fromRGB(255, 70, 70), Visible = false, Text = "⚠ VAGUE ! Cache-toi dans un trou ⚠" })

local state = { coins = 0, speedLevel = 0, skates = {}, equipped = "Basic", carried = 0 }
local openKind

-- Boutique
local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(420, 460)
frame.Position = UDim2.new(0.5, -210, 0.5, -230)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame)
local title = text(frame, { Size = UDim2.new(1, -60, 0, 44), Position = UDim2.fromOffset(10, 6) })
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(40, 40)
close.Position = UDim2.new(1, -46, 0, 6)
close.Text = "X"
close.Font = Enum.Font.FredokaOne
close.TextScaled = true
close.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
close.Parent = frame
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -64)
list.Position = UDim2.fromOffset(10, 54)
list.BackgroundTransparency = 1
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = frame
local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0, 6)

local function row(label, btnText, enabled, onClick)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -8, 0, 54)
	r.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
	r.Parent = list
	Instance.new("UICorner", r)
	text(r, { Size = UDim2.new(0.55, 0, 1, -8), Position = UDim2.fromOffset(8, 4),
		Text = label, TextXAlignment = Enum.TextXAlignment.Left })
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.4, 0, 1, -12)
	b.Position = UDim2.new(0.58, 0, 0, 6)
	b.Text = btnText
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BackgroundColor3 = enabled and Color3.fromRGB(60, 170, 80) or Color3.fromRGB(90, 90, 90)
	b.AutoButtonColor = enabled
	b.Parent = r
	Instance.new("UICorner", b)
	if enabled then b.Activated:Connect(onClick) end
end

local function refresh()
	hud.Text = ("💰 %d\n🧠 %d/%d"):format(state.coins, state.carried, Config.MAX_CARRY)
	if not frame.Visible then return end
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	if openKind == "Skate" then
		title.Text = "Boutique Skate"
		for _, s in ipairs(Config.Skates) do
			local label = ("%s (+%d)"):format(s.name, s.bonus)
			if state.equipped == s.id then
				row(label, "Équipé", false)
			elseif state.skates[s.id] then
				row(label, "Équiper", true, function() remotes.Buy:InvokeServer("Skate", s.id) end)
			else
				row(label, "💰 " .. s.price, state.coins >= s.price, function() remotes.Buy:InvokeServer("Skate", s.id) end)
			end
		end
	else
		title.Text = "Boutique Vitesse"
		local nextLevel = state.speedLevel + 1
		local label = ("Niveau %d → %d\nVitesse %d"):format(state.speedLevel, nextLevel,
			Config.speedFor(nextLevel, state.equipped))
		if nextLevel > Config.MAX_SPEED_LEVEL then
			row("Niveau max", "MAX", false)
		else
			local cost = Config.speedCost(nextLevel)
			row(label, "💰 " .. cost, state.coins >= cost, function() remotes.Buy:InvokeServer("Speed") end)
		end
	end
end

close.Activated:Connect(function() frame.Visible = false end)
remotes.State.OnClientEvent:Connect(function(s) state = s; refresh() end)
remotes.OpenShop.OnClientEvent:Connect(function(kind)
	openKind = kind
	frame.Visible = true
	refresh()
end)
remotes.Notify.OnClientEvent:Connect(function(msg)
	local n = text(gui, { Size = UDim2.fromOffset(600, 50), Position = UDim2.new(0.5, -300, 0.25, 0), Text = msg })
	task.delay(4, function() n:Destroy() end)
end)

-- Alerte : affichée seulement quand une vague approche du joueur
game:GetService("RunService").Heartbeat:Connect(function()
	local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local near = false
	if hrp then
		for _, w in ipairs(workspace:GetChildren()) do
			if w.Name == "Wave" then
				local dz = w.Position.Z - hrp.Position.Z
				if dz > 0 and dz < 250 then near = true end
			end
		end
	end
	warning.Visible = near
end)
refresh()
