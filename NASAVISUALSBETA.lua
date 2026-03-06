local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({
    Name = "NasaVisuals | v1.4", 
    LoadingTitle = "NasaHub: Arsenal Edition",
    ConfigurationSaving = {Enabled = false}
})

local Combat = Window:CreateTab("Combat")
local Visuals = Window:CreateTab("Visuals")

-- Variables (Updated via Callbacks)
local AimbotEnabled = false
local ShowFOV = true
local FOVSize = 100
local Smoothness = 1
local InfAmmo = false
local ESPEnabled = false
local TeamCheck = true

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

-- FOV Circle Drawing
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Filled = false
FOVCircle.Transparency = 1
FOVCircle.Visible = false

-- UI Elements: Combat
Combat:CreateToggle({Name = "Aimbot (Right Click)", Callback = function(v) AimbotEnabled = v end})
Combat:CreateToggle({Name = "Show FOV Circle", CurrentValue = true, Callback = function(v) ShowFOV = v end})

-- FIXED SLIDERS
Combat:CreateSlider({
    Name = "FOV Size", 
    Range = {30, 500}, 
    CurrentValue = 100, 
    Increment = 1,
    Suffix = "px",
    Flag = "FOV_Slider",
    Callback = function(v) FOVSize = v end
})

Combat:CreateSlider({
    Name = "Smoothness", 
    Range = {1, 20}, 
    CurrentValue = 1, 
    Increment = 1,
    Suffix = "x",
    Flag = "Smooth_Slider",
    Callback = function(v) Smoothness = v end
})

Combat:CreateToggle({Name = "Infinite Ammo", Callback = function(v) InfAmmo = v end})

-- UI Elements: Visuals
Visuals:CreateToggle({Name = "Enable ESP Highlights", Callback = function(v) ESPEnabled = v end})
Visuals:CreateToggle({Name = "Team Check", CurrentValue = true, Callback = function(v) TeamCheck = v end})

-- Helper: Get Closest Player to Crosshair
local function GetClosestPlayer()
    local Target = nil
    local ShortestDistance = FOVSize
    local MousePos = UserInputService:GetMouseLocation()

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
            if TeamCheck and v.Team == LocalPlayer.Team then continue end
            
            local head = v.Character.Head
            local Pos, OnScreen = Camera:WorldToViewportPoint(head.Position)
            
            if OnScreen then
                local Distance = (Vector2.new(Pos.X, Pos.Y) - MousePos).Magnitude
                if Distance < ShortestDistance then
                    Target = v
                    ShortestDistance = Distance
                end
            end
        end
    end
    return Target
end

-- Main Loop
RunService.RenderStepped:Connect(function()
    local MousePos = UserInputService:GetMouseLocation()

    -- 1. FOV Circle Logic
    FOVCircle.Visible = ShowFOV
    FOVCircle.Radius = FOVSize
    FOVCircle.Position = MousePos

    -- 2. Aimbot Logic
    if AimbotEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local Target = GetClosestPlayer()
        if Target and Target.Character and Target.Character:FindFirstChild("Head") then
            local TargetPos = Target.Character.Head.Position
            -- Improved Smoothness Logic
            local SmoothVal = math.max(1, Smoothness)
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, TargetPos), 1/SmoothVal)
        end
    end

    -- 3. ESP & Ammo Logic
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local char = p.Character
            local isEnemy = not TeamCheck or (p.Team ~= LocalPlayer.Team)
            
            -- FIX: Stable Highlight ESP
            if ESPEnabled and isEnemy and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local highlight = char:FindFirstChild("NasaHighlight")
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "NasaHighlight"
                    highlight.Parent = char
                end
                highlight.Enabled = true
                highlight.FillTransparency = 0.5
                highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                highlight.FillColor = Color3.fromRGB(255, 50, 50)
            else
                -- Remove/Disable if not needed
                if char:FindFirstChild("NasaHighlight") then
                    char.NasaHighlight.Enabled = false
                end
            end
        end
    end
    
    -- Ammo Logic
    if InfAmmo then
        local char = LocalPlayer.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool and tool:FindFirstChild("Ammo") then 
            tool.Ammo.Value = 999 
        end
    end
end)

Rayfield:Notify({Title = "READY", Content = "NasaVisuals v1.4 Loaded Successfully", Duration = 3})
