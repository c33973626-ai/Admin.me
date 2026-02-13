-- CONFIG
local ADMIN_ID = 9169693047

local player = game.Players.LocalPlayer
if player.UserId ~= ADMIN_ID then return end

local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

------------------------------------------------
-- GUI
------------------------------------------------

local gui = Instance.new("ScreenGui", player.PlayerGui)
gui.Name = "AdminMenu"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,300,0,400)
frame.Position = UDim2.new(0.5,-150,0.5,-200)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.Visible = false

local layout = Instance.new("UIListLayout", frame)
layout.Padding = UDim.new(0,5)

local function createButton(text)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1,-10,0,35)
	btn.BackgroundColor3 = Color3.fromRGB(45,45,45)
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Text = text
	btn.Parent = frame
	return btn
end

------------------------------------------------
-- TOGGLE MENU
------------------------------------------------

UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		frame.Visible = not frame.Visible
	end
end)

------------------------------------------------
-- FLY
------------------------------------------------

local flying = false
local flyBtn = createButton("FLY OFF")
local bodyVelocity

flyBtn.MouseButton1Click:Connect(function()
	flying = not flying
	flyBtn.Text = flying and "FLY ON" or "FLY OFF"

	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")

	if flying then
		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(1e5,1e5,1e5)
		bodyVelocity.Parent = hrp

		RunService.RenderStepped:Connect(function()
			if flying and hrp then
				bodyVelocity.Velocity = workspace.CurrentCamera.CFrame.LookVector * 60
			end
		end)
	else
		if bodyVelocity then bodyVelocity:Destroy() end
	end
end)

------------------------------------------------
-- SUPER JUMP
------------------------------------------------

local jumpOn = false
local jumpBtn = createButton("SUPER JUMP OFF")

jumpBtn.MouseButton1Click:Connect(function()
	jumpOn = not jumpOn
	jumpBtn.Text = jumpOn and "SUPER JUMP ON" or "SUPER JUMP OFF"

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.JumpPower = jumpOn and 100 or 50
	end
end)

------------------------------------------------
-- SPEED CONTROL
------------------------------------------------

local speed = 16
local speedLabel = createButton("SPEED: 16")

local plusBtn = createButton("SPEED +")
local minusBtn = createButton("SPEED -")

local function updateSpeed()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = speed
	end
	speedLabel.Text = "SPEED: "..speed
end

plusBtn.MouseButton1Click:Connect(function()
	speed = speed + 5
	updateSpeed()
end)

minusBtn.MouseButton1Click:Connect(function()
	speed = math.max(16, speed - 5)
	updateSpeed()
end)

------------------------------------------------
-- ESP
------------------------------------------------

local espOn = false
local espBtn = createButton("ESP OFF")
local highlights = {}

local function addESP(plr)
	if plr == player then return end
	if not plr.Character then return end

	local h = Instance.new("Highlight")
	h.FillColor = Color3.fromRGB(255,0,0)
	h.OutlineTransparency = 1
	h.Parent = plr.Character
	highlights[plr] = h
end

local function removeESP()
	for _,h in pairs(highlights) do
		if h then h:Destroy() end
	end
	highlights = {}
end

espBtn.MouseButton1Click:Connect(function()
	espOn = not espOn
	espBtn.Text = espOn and "ESP ON" or "ESP OFF"

	if espOn then
		for _,plr in pairs(Players:GetPlayers()) do
			addESP(plr)
		end
	else
		removeESP()
	end
end)

------------------------------------------------
-- TELEPORT TO PLAYER
------------------------------------------------

local tpBtn = createButton("TELEPORT RANDOM")

tpBtn.MouseButton1Click:Connect(function()
	local list = Players:GetPlayers()
	if #list > 1 then
		local target = list[math.random(1,#list)]
		if target ~= player and target.Character then
			player.Character:MoveTo(target.Character.HumanoidRootPart.Position)
		end
	end
end)

------------------------------------------------
-- SPECTATE RANDOM PLAYER
------------------------------------------------

local spectateBtn = createButton("SPECTATE RANDOM")
local spectating = false

spectateBtn.MouseButton1Click:Connect(function()
	local list = Players:GetPlayers()
	if #list > 1 then
		local target = list[math.random(1,#list)]
		if target ~= player and target.Character then
			workspace.CurrentCamera.CameraSubject = target.Character:FindFirstChildOfClass("Humanoid")
			spectating = true
		end
	end
end)

local stopSpectateBtn = createButton("STOP SPECTATE")

stopSpectateBtn.MouseButton1Click:Connect(function()
	workspace.CurrentCamera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
	spectating = false
end)

------------------------------------------------
-- RESET
------------------------------------------------

local resetBtn = createButton("RESET")

resetBtn.MouseButton1Click:Connect(function()
	player.Character:BreakJoints()
end)
