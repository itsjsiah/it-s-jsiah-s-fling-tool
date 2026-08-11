--[[
    its jsiahs fling hub tool - Universal Fling & Gun Hub
    Keyless, Clean UI, PC & Mobile Friendly, FE Bypass
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Backpack = LocalPlayer:WaitForChild("Backpack")

local GunEnabled = false
local Firing = false
local FireRate = 0.15
local LastShot = 0
local GunTool = nil
local Busy = false

local walkflingActive = false
local gunFlinging = false

--// MODERN CUSTOM UI CREATION //
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JsiahsFlingHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local success, _ = pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
    ScreenGui.Parent = game:GetService("CoreGui")
end)
if not success then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Floating Hide/Show Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleUI"
ToggleBtn.Size = UDim2.new(0, 45, 0, 45)
ToggleBtn.Position = UDim2.new(0.05, 0, 0.2, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
ToggleBtn.Text = "HUB"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 10)
local ToggleStroke = Instance.new("UIStroke", ToggleBtn)
ToggleStroke.Color = Color3.fromRGB(60, 60, 85)
ToggleStroke.Thickness = 1.5

-- Main Frame
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 240, 0, 340)
Main.Position = UDim2.new(0.5, -120, 0.5, -170)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(45, 45, 60)
MainStroke.Thickness = 1.5

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

local TitleBlock = Instance.new("Frame")
TitleBlock.Size = UDim2.new(1, 0, 0, 8)
TitleBlock.Position = UDim2.new(0, 0, 1, -8)
TitleBlock.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
TitleBlock.BorderSizePixel = 0
TitleBlock.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -15, 1, 0)
TitleText.Position = UDim2.new(0, 15, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "its jsiahs fling hub tool"
TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 13
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- UI Helper Function
local function CreateButton(text, yPos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 32)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.Parent = Main
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Color3.fromRGB(50, 50, 70)
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    return btn
end

local GunBtn = CreateButton("Gun Tool: OFF", 45)
local WalkBtn = CreateButton("Walkfling Mode: OFF", 85)
local ToolBtn = CreateButton("Get Gun Manually", 125)

-- Teleport Speed Box
local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(0.9, 0, 0, 15)
SpeedLabel.Position = UDim2.new(0.05, 0, 0, 165)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Teleport Speed (1-30)"
SpeedLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
SpeedLabel.Font = Enum.Font.Gotham
SpeedLabel.TextSize = 11
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = Main

local SpeedBox = Instance.new("TextBox")
SpeedBox.Size = UDim2.new(0.9, 0, 0, 28)
SpeedBox.Position = UDim2.new(0.05, 0, 0, 182)
SpeedBox.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
SpeedBox.Text = "30"
SpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBox.Font = Enum.Font.GothamMedium
SpeedBox.TextSize = 13
SpeedBox.Parent = Main
Instance.new("UICorner", SpeedBox).CornerRadius = UDim.new(0, 6)
local SpeedStroke = Instance.new("UIStroke", SpeedBox)
SpeedStroke.Color = Color3.fromRGB(50, 50, 70)
SpeedStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Power Box
local PowerLabel = Instance.new("TextLabel")
PowerLabel.Size = UDim2.new(0.9, 0, 0, 15)
PowerLabel.Position = UDim2.new(0.05, 0, 0, 218)
PowerLabel.BackgroundTransparency = 1
PowerLabel.Text = "Fling Power"
PowerLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
PowerLabel.Font = Enum.Font.Gotham
PowerLabel.TextSize = 11
PowerLabel.TextXAlignment = Enum.TextXAlignment.Left
PowerLabel.Parent = Main

local PowerBox = Instance.new("TextBox")
PowerBox.Size = UDim2.new(0.9, 0, 0, 28)
PowerBox.Position = UDim2.new(0.05, 0, 0, 235)
PowerBox.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
PowerBox.Text = "100000"
PowerBox.TextColor3 = Color3.fromRGB(255, 255, 255)
PowerBox.Font = Enum.Font.GothamMedium
PowerBox.TextSize = 13
PowerBox.Parent = Main
Instance.new("UICorner", PowerBox).CornerRadius = UDim.new(0, 6)
local BoxStroke = Instance.new("UIStroke", PowerBox)
BoxStroke.Color = Color3.fromRGB(50, 50, 70)
BoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Status Label
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0.9, 0, 0, 20)
StatusLabel.Position = UDim2.new(0.05, 0, 0, 275)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: Ready (Universal FE)"
StatusLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = Main

-- Drag Logic Helper
local function MakeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

MakeDraggable(Main, TitleBar)
MakeDraggable(ToggleBtn, ToggleBtn)

ToggleBtn.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

local function UpdateStatus(text, color)
    StatusLabel.Text = "Status: " .. text
    StatusLabel.TextColor3 = color
end

--// UNIVERSAL FE BYPASS PHYSICS ENGINE //
RunService.PostSimulation:Connect(function()
    local MyChar = LocalPlayer.Character
    if MyChar and MyChar:FindFirstChild("HumanoidRootPart") and MyChar:FindFirstChildOfClass("Humanoid") then
        local hrp = MyChar.HumanoidRootPart
        local hum = MyChar:FindFirstChildOfClass("Humanoid")
        local moving = hum.MoveDirection.Magnitude > 0

        if (walkflingActive and moving) or gunFlinging then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    for _, part in pairs(player.Character:GetDescendants()) do
                        if part:IsA("BasePart") then 
                            part.CanCollide = false 
                        end
                    end
                end
            end

            local strength = tonumber(PowerBox.Text) or 100000
            local oldV = hrp.Velocity
            hrp.Velocity = Vector3.new(strength, strength, strength)
            
            for _, v in pairs(MyChar:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
            
            RunService.RenderStepped:Wait()
            hrp.Velocity = oldV
        end
    end
end)

--// GUN EXECUTION LOGIC //
local function ExecuteGunAction(targetPlayer)
	if Busy then return end
	local TChar = targetPlayer.Character
	if not TChar then return end
	local TRoot = TChar:FindFirstChild("HumanoidRootPart")
	local THum = TChar:FindFirstChildOfClass("Humanoid")
	if not TRoot or not THum or THum.Health <= 0 then return end

	local MyChar = LocalPlayer.Character
	local MyRoot = MyChar and MyChar:FindFirstChild("HumanoidRootPart")
	local MyHum = MyChar and MyChar:FindFirstChild("Humanoid")
	if not MyRoot or not MyHum then return end

	Busy = true

    local speedVal = math.clamp(tonumber(SpeedBox.Text) or 30, 1, 30)
    local holdDuration = math.max(0.01, 0.5 - (speedVal * 0.016))

	if walkflingActive then
		local wasGlobal = walkflingActive
		walkflingActive = false 
		
		local oldWalkSpeed = MyHum.WalkSpeed
		MyHum.WalkSpeed = 0
		MyHum.PlatformStand = true

		UpdateStatus("Locked inside " .. targetPlayer.Name, Color3.fromRGB(255, 180, 50))

		local holdLoop = RunService.Stepped:Connect(function()
			if TRoot and TRoot.Parent then
				MyRoot.CFrame = TRoot.CFrame
			end
		end)
		
		task.wait(holdDuration)
		if holdLoop then holdLoop:Disconnect() end

		UpdateStatus("Flinging " .. targetPlayer.Name .. "!", Color3.fromRGB(255, 80, 80))
		gunFlinging = true 
		
		local flingLoop = RunService.Stepped:Connect(function()
			if TRoot and TRoot.Parent then
				MyRoot.CFrame = TRoot.CFrame
			end
		end)

		task.wait(0.2)
		
		gunFlinging = false
		if flingLoop then flingLoop:Disconnect() end

		pcall(function()
			MyHum.PlatformStand = false
            MyHum.AutoRotate = true
			MyHum.WalkSpeed = oldWalkSpeed > 0 and oldWalkSpeed or 16
            MyHum:ChangeState(Enum.HumanoidStateType.Running)
		end)
		
		walkflingActive = wasGlobal
	else
		UpdateStatus("Teleported to " .. targetPlayer.Name, Color3.fromRGB(100, 200, 255))
		MyRoot.CFrame = TRoot.CFrame
		task.wait(holdDuration)
        pcall(function()
            MyHum.PlatformStand = false
            MyHum.AutoRotate = true
            MyHum:ChangeState(Enum.HumanoidStateType.Running)
        end)
	end
	
	UpdateStatus("Ready", Color3.fromRGB(80, 220, 120))
	Busy = false
end

--// GUN TOOL CREATION & RAYCASTING //
local function CreateInventoryTool()
	if GunTool and GunTool.Parent then return end
	GunTool = Instance.new("Tool")
	GunTool.Name = "Jsiah Fling Gun"
	GunTool.RequiresHandle = true
	GunTool.CanBeDropped = false

	local handle = Instance.new("Part", GunTool)
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.3, 0.5, 1.3)
	handle.Color = Color3.fromRGB(35, 35, 45)
	handle.CanCollide = false

	GunTool.Parent = Backpack
	GunTool.Activated:Connect(function() Firing = true end)
	GunTool.Deactivated:Connect(function() Firing = false end)
	UpdateStatus("Gun added to inventory", Color3.fromRGB(100, 200, 255))
end

local function FireBullet()
	if tick() - LastShot < FireRate or Busy then return end
	LastShot = tick()

	local origin = Camera.CFrame.Position
	local dir = (Mouse.Hit.Position - origin).Unit

	local bullet = Instance.new("Part")
	bullet.Size = Vector3.new(0.15, 0.15, 0.6)
	bullet.Color = Color3.fromRGB(120, 180, 255)
	bullet.Material = Enum.Material.Neon
	bullet.CanCollide = false
	bullet.Anchored = true
	bullet.CFrame = CFrame.new(origin, origin + dir)
	bullet.Parent = workspace

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {Character, GunTool}
	params.IgnoreWater = true

	local result = workspace:Raycast(origin, dir * 800, params)
	local hitPos = result and result.Position or (origin + dir * 800)

	local speedVal = math.clamp(tonumber(SpeedBox.Text) or 30, 1, 30)
	local bulletTime = math.max(0.01, 0.1 - (speedVal * 0.003))

	local tw = TweenService:Create(bullet, TweenInfo.new(bulletTime, Enum.EasingStyle.Linear), { CFrame = CFrame.new(hitPos) })
	tw:Play()
	tw.Completed:Connect(function() bullet:Destroy() end)

	if result and result.Instance then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		if model and model ~= Character then
			local plr = Players:GetPlayerFromCharacter(model)
			if plr then
				ExecuteGunAction(plr)
			end
		end
	end
end

--// BUTTON BINDINGS //
GunBtn.MouseButton1Click:Connect(function()
    GunEnabled = not GunEnabled
    if GunEnabled then
        GunBtn.Text = "Gun Tool: ON"
        GunBtn.BackgroundColor3 = Color3.fromRGB(45, 120, 75)
        GunBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        CreateInventoryTool()
    else
        GunBtn.Text = "Gun Tool: OFF"
        GunBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        GunBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        Firing = false
    end
end)

WalkBtn.MouseButton1Click:Connect(function()
    walkflingActive = not walkflingActive
    if walkflingActive then
        WalkBtn.Text = "Walkfling Mode: ON"
        WalkBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
        WalkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
        WalkBtn.Text = "Walkfling Mode: OFF"
        WalkBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        WalkBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
end)

ToolBtn.MouseButton1Click:Connect(function()
    CreateInventoryTool()
end)

--// CORE INPUT LOOPS //
UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if GunEnabled or (GunTool and GunTool.Parent == Character) then
			Firing = true
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		Firing = false
	end
end)

RunService.Heartbeat:Connect(function()
	if Firing and (GunEnabled or (GunTool and GunTool.Parent == Character)) then
		FireBullet()
	end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	Character = char
	Backpack = LocalPlayer:WaitForChild("Backpack")
	if GunTool then GunTool.Parent = Backpack end
end)
