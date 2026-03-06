local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({Name = "NasaVisuals | v1.3", LoadingTitle = "NasaHub: Arsenal Edition"})

local Combat = Window:CreateTab("Combat")
local Visuals = Window:CreateTab("Visuals")

-- Variables
local AimbotEnabled = false
local ShowFOV = true
local FOVSize = 100
local Smoothness = 1
local InfAmmo = false
local ESPEnabled = false
local ShowNames = true
local ShowHealth = true
local TeamCheck = true

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- FOV Circle Drawing
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Filled = false
FOVCircle.Transparency = 1

-- UI Elements: Combat
Combat:CreateToggle({Name = "Aimbot (Right Click)", Callback = function(v) AimbotEnabled = v end})
Combat:CreateToggle({Name = "Show FOV Circle", CurrentValue = true, Callback = function(v) ShowFOV = v end})
Combat:CreateSlider({Name = "FOV Size", Range = {30, 500}, CurrentValue = 100, Callback = function(v) FOVSize = v end})
Combat:CreateSlider({Name = "Smoothness", Range = {1, 10}, CurrentValue = 1, Callback = function(v) Smoothness = v end})
Combat:CreateToggle({Name = "Infinite Ammo", Callback = function(v) InfAmmo = v end})

-- UI Elements: Visuals
Visuals:CreateToggle({Name = "Enable ESP Boxes", Callback = function(v) ESPEnabled = v end})
Visuals:CreateToggle({Name = "Show Names", CurrentValue = true, Callback = function(v) ShowNames = v end})
Visuals:CreateToggle({Name = "Show Health Bars", CurrentValue = true, Callback = function(v) ShowHealth = v end})
Visuals:CreateToggle({Name = "Team Check", CurrentValue = true, Callback = function(v) TeamCheck = v end})

-- Helper: Get Closest Player to Mouse
local function GetClosestPlayer()
    local Target = nil
    local ShortestDistance = FOVSize
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
            if TeamCheck and v.Team == LocalPlayer.Team then continue end
            local Pos, OnScreen = Camera:WorldToViewportPoint(v.Character.Head.Position)
            if OnScreen then
                local Distance = (Vector2.new(Pos.X, Pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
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
    -- 1. FOV Circle Logic
    FOVCircle.Visible = ShowFOV
    FOVCircle.Radius = FOVSize
    FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y + 36)

    -- 2. Aimbot Logic
    if AimbotEnabled and game:GetService("UserInputService"):IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local Target = GetClosestPlayer()
        if Target and Target.Character then
            local TargetPos = Target.Character.Head.Position
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, TargetPos), 1/Smoothness)
        end
    end

    -- 3. ESP & Ammo Logic
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local char = p.Character
            local hrp = char.HumanoidRootPart
            local hum = char:FindFirstChildOfClass("Humanoid")
            
            -- Only process if ESP is ON and Team Check passes
            local isEnemy = not TeamCheck or (p.Team ~= LocalPlayer.Team)
            
            if ESPEnabled and isEnemy and hum and hum.Health > 0 then
                local Pos, OnScreen = Camera:WorldToViewportPoint(hrp.Position)
                if OnScreen then
                    -- Using Highlights for Box/Outline style (Most stable in 2026)
                    local Box = char:FindFirstChild("NasaBox") or Instance.new("Highlight", char)
                    Box.Name = "NasaBox"
                    Box.Adornee = char
                    Box.FillTransparency = 1 -- Box only, no fill
                    Box.OutlineColor = Color3.fromRGB(255, 0, 0)
                    Box.OutlineTransparency = 0
                end
            else
                if char:FindFirstChild("NasaBox") then char.NasaBox:Destroy() end
            end
        end
    end
    
    -- Ammo Fallback
    if InfAmmo then
        local gun = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if gun and gun:FindFirstChild("Ammo") then gun.Ammo.Value = 999 end
    end
end)
