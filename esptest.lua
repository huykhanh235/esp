-- // ESP Script with Draggable Menu + Round Toggle Button
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ESP = {
    Enabled = true,
    Box = true,
    Line = true,
    Name = true,
    TeamColor = true
}

local MenuVisible = true

--// ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ESP_Menu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

--// Main Menu Frame
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 260)
Frame.Position = UDim2.new(0, 20, 0.5, -130)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Visible = true
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = Frame

--// Title Bar (dùng để kéo thả)
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
Title.Text = "ESP Menu"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextScaled = true
Title.Parent = Frame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

--// Kéo thả Menu
local dragging = false
local dragInput
local dragStart
local startPos

local function updateInput(input)
    local delta = input.Position - dragStart
    Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Frame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        updateInput(input)
    end
end)

--// Close Button
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseButton.Text = "✕"
CloseButton.TextColor3 = Color3.new(1,1,1)
CloseButton.TextScaled = true
CloseButton.Parent = Frame

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1,0)
CloseCorner.Parent = CloseButton

--// Toggle Function
local function CreateToggle(text, yPos, defaultValue, callback)
    local Toggle = Instance.new("TextButton")
    Toggle.Size = UDim2.new(1, -20, 0, 35)
    Toggle.Position = UDim2.new(0, 10, 0, yPos)
    Toggle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    Toggle.Text = text .. ": ON"
    Toggle.TextColor3 = Color3.new(1,1,1)
    Toggle.TextScaled = true
    Toggle.Parent = Frame

    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0,6)
    tc.Parent = Toggle

    local enabled = defaultValue
    Toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        Toggle.Text = text .. ": " .. (enabled and "ON" or "OFF")
        callback(enabled)
    end)
    return Toggle
end

CreateToggle("ESP", 50, true, function(v) ESP.Enabled = v end)
CreateToggle("Box", 95, true, function(v) ESP.Box = v end)
CreateToggle("Line", 140, true, function(v) ESP.Line = v end)
CreateToggle("Name", 185, true, function(v) ESP.Name = v end)
CreateToggle("Team Color", 230, true, function(v) ESP.TeamColor = v end)

--// Nút tròn nhỏ
local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 50, 0, 50)
ToggleButton.Position = UDim2.new(0, 20, 0.5, -25)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ToggleButton.Text = "ESP"
ToggleButton.TextColor3 = Color3.new(1,1,1)
ToggleButton.TextScaled = true
ToggleButton.Visible = false
ToggleButton.Parent = ScreenGui

local RoundCorner = Instance.new("UICorner")
RoundCorner.CornerRadius = UDim.new(1, 0)
RoundCorner.Parent = ToggleButton

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 2
Stroke.Color = Color3.fromRGB(0, 170, 255)
Stroke.Parent = ToggleButton

--// Toggle Menu
local function ToggleMenu()
    MenuVisible = not MenuVisible
    Frame.Visible = MenuVisible
    ToggleButton.Visible = not MenuVisible
end

CloseButton.MouseButton1Click:Connect(ToggleMenu)
ToggleButton.MouseButton1Click:Connect(ToggleMenu)

-- ESP Drawing (giữ nguyên)
local function CreateDrawing(type)
    local obj = Drawing.new(type)
    obj.Visible = false
    return obj
end

local Connections = {}

local function AddESP(plr)
    if plr == LocalPlayer then return end
    
    local Box = CreateDrawing("Square")
    Box.Thickness = 2
    Box.Transparency = 1
    
    local Line = CreateDrawing("Line")
    Line.Thickness = 2
    Line.Transparency = 1
    
    local Name = CreateDrawing("Text")
    Name.Size = 16
    Name.Center = true
    Name.Outline = true
    Name.Transparency = 1

    local function Update()
        if not ESP.Enabled or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
            Box.Visible = false; Line.Visible = false; Name.Visible = false
            return
        end

        local Root = plr.Character.HumanoidRootPart
        local Head = plr.Character:FindFirstChild("Head")
        local Humanoid = plr.Character:FindFirstChild("Humanoid")
        if not Head then return end

        local Vector, OnScreen = Camera:WorldToViewportPoint(Root.Position)
        if not OnScreen then
            Box.Visible = false; Line.Visible = false; Name.Visible = false
            return
        end

        local HeadPos = Camera:WorldToViewportPoint(Head.Position)
        local LegPos = Camera:WorldToViewportPoint(Root.Position - Vector3.new(0,3,0))

        local BoxHeight = (HeadPos.Y - LegPos.Y) * 1.2
        local BoxWidth = BoxHeight / 2.2

        local Color = ESP.TeamColor and (plr.Team and plr.Team.TeamColor.Color or Color3.fromRGB(255,0,0)) or Color3.fromRGB(255,0,0)

        if ESP.Box then
            Box.Visible = true
            Box.Color = Color
            Box.Size = Vector2.new(BoxWidth, BoxHeight)
            Box.Position = Vector2.new(Vector.X - BoxWidth/2, Vector.Y - BoxHeight/2 + 5)
        else Box.Visible = false end

        if ESP.Line then
            Line.Visible = true
            Line.Color = Color
            Line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
            Line.To = Vector2.new(Vector.X, Vector.Y)
        else Line.Visible = false end

        if ESP.Name and Humanoid then
            Name.Visible = true
            Name.Text = plr.Name .. " [" .. math.floor(Humanoid.Health) .. "]"
            Name.Position = Vector2.new(Vector.X, HeadPos.Y - 25)
            Name.Color = Color
        else Name.Visible = false end
    end

    table.insert(Connections, RunService.RenderStepped:Connect(Update))

    plr.CharacterRemoving:Connect(function()
        Box.Visible = false; Line.Visible = false; Name.Visible = false
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do AddESP(plr) end
Players.PlayerAdded:Connect(AddESP)

print("ESP Script loaded! Kéo thanh tiêu đề để di chuyển menu.")