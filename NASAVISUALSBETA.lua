-- // NASA MASTER SUITE v4.4 // --
if _G.NasaActive then
    pcall(function()
        game:GetService("CoreGui"):FindFirstChild("Rayfield"):Destroy()
    end)
end
_G.NasaActive = true

-- Load Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({
    Name = "NASA VISUALS v4.4 | MASTER",
    LoadingTitle = "FOV ADJUSTMENT ACTIVE",
    ConfigurationSaving = {
        Enabled = false
    },
    Discord = {
        Enabled = false
    },
    KeySystem = false
})

-- Configuration
local CFG = {
    Aimbot = false,
    FOV = 150,
    ShowFOV = true,
    FOVColor = Color3.fromRGB(0, 255, 255),
    HitboxSize = 15,
    Speed = 16,
    ESP = false,
    HealthESP = false,
    TeamCheck = true,
    ESPColor = Color3.fromRGB(0, 255, 255)
}

-- Store original hitbox sizes
local OriginalSizes = {}

-- Create Tabs
local MainTab = Window:CreateTab("Main", "home")
local VisualsTab = Window:CreateTab("Visuals", "eye")
local MovementTab = Window:CreateTab("Movement", "gamepad-2")
local MiscTab = Window:CreateTab("Misc", "settings")

-- MAIN TAB
MainTab:CreateSection("Aimbot Settings")

local aimbotToggle = MainTab:CreateToggle({
    Name = "Enable Aimbot (Hold RMB)",
    CurrentValue = false,
    Flag = "aimbot",
    Callback = function(Value)
        CFG.Aimbot = Value
    end
})

local fovSlider = MainTab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {10, 500},
    Increment = 5,
    CurrentValue = 150,
    Flag = "fov",
    Callback = function(Value)
        CFG.FOV = Value
    end
})

MainTab:CreateSection("FOV Circle")

local showFovToggle = MainTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = true,
    Flag = "showfov",
    Callback = function(Value)
        CFG.ShowFOV = Value
    end
})

local fovColorPicker = MainTab:CreateColorPicker({
    Name = "FOV Circle Color",
    Color = Color3.fromRGB(0, 255, 255),
    Flag = "fovcolor",
    Callback = function(Value)
        CFG.FOVColor = Value
    end
})

-- VISUALS TAB
VisualsTab:CreateSection("ESP Settings")

local espToggle = VisualsTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = false,
    Flag = "esp",
    Callback = function(Value)
        CFG.ESP = Value
    end
})

local healthEspToggle = VisualsTab:CreateToggle({
    Name = "Show Health Bars",
    CurrentValue = false,
    Flag = "healthesp",
    Callback = function(Value)
        CFG.HealthESP = Value
    end
})

local teamCheckToggle = VisualsTab:CreateToggle({
    Name = "Team Check",
    CurrentValue = true,
    Flag = "teamcheck",
    Callback = function(Value)
        CFG.TeamCheck = Value
    end
})

local espColorPicker = VisualsTab:CreateColorPicker({
    Name = "ESP Color",
    Color = Color3.fromRGB(0, 255, 255),
    Flag = "espcolor",
    Callback = function(Value)
        CFG.ESPColor = Value
    end
})

-- MOVEMENT TAB
MovementTab:CreateSection("Character Settings")

local speedSlider = MovementTab:CreateSlider({
    Name = "Walk Speed",
    Range = {16, 500},
    Increment = 5,
    CurrentValue = 16,
    Flag = "walkspeed",
    Callback = function(Value)
        CFG.Speed = Value
    end
})

local hitboxSlider = MovementTab:CreateSlider({
    Name = "Hitbox Size",
    Range = {2, 50},
    Increment = 1,
    CurrentValue = 15,
    Flag = "hitbox",
    Callback = function(Value)
        CFG.HitboxSize = Value
        -- Apply new size immediately
        if CFG.Aimbot then
            for _, Player in ipairs(game:GetService("Players"):GetPlayers()) do
                if Player ~= game.Players.LocalPlayer and Player.Character then
                    local Root = Player.Character:FindFirstChild("HumanoidRootPart")
                    if Root then
                        Root.Size = Vector3.new(CFG.HitboxSize, CFG.HitboxSize, CFG.HitboxSize)
                    end
                end
            end
        end
    end
})

-- MISC TAB
MiscTab:CreateSection("Server Tools")

MiscTab:CreateButton({
    Name = "Server Hop (Balanced)",
    Callback = function()
        local HttpService = game:GetService("HttpService")
        local TeleportService = game:GetService("TeleportService")
        local PlaceId = game.PlaceId
        
        Rayfield:Notify({
            Title = "Server Hop",
            Content = "Searching for balanced server...",
            Duration = 3
        })
        
        local success, response = pcall(function()
            return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?limit=100"))
        end)
        
        if success and response and response.data then
            for _, server in ipairs(response.data) do
                if server.playing < server.maxPlayers and server.id ~= game.JobId then
                    if server.playing >= server.maxPlayers * 0.4 then
                        TeleportService:TeleportToPlaceInstance(PlaceId, server.id, game.Players.LocalPlayer)
                        return
                    end
                end
            end
            
            -- Fallback to any available server
            for _, server in ipairs(response.data) do
                if server.playing < server.maxPlayers and server.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(PlaceId, server.id, game.Players.LocalPlayer)
                    return
                end
            end
            
            Rayfield:Notify({
                Title = "Server Hop",
                Content = "No servers found",
                Duration = 3
            })
        end
    end
})

MiscTab:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        local TeleportService = game:GetService("TeleportService")
        TeleportService:Teleport(game.PlaceId, game.Players.LocalPlayer)
    end
})

-- Create FOV Circle
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Thickness = 1.5
FOVCircle.NumSides = 60
FOVCircle.Color = CFG.FOVColor
FOVCircle.Radius = CFG.FOV
FOVCircle.Filled = false
FOVCircle.Transparency = 1

-- ESP Storage
local ESPCache = {}

-- Create ESP function
local function CreateESP(Player)
    if Player == game.Players.LocalPlayer then return end
    
    local Box = Drawing.new("Square")
    Box.Visible = false
    Box.Thickness = 1.5
    Box.Filled = false
    Box.Color = CFG.ESPColor
    
    local HealthBar = Drawing.new("Line")
    HealthBar.Visible = false
    HealthBar.Thickness = 2
    
    local NameTag = Drawing.new("Text")
    NameTag.Visible = false
    NameTag.Size = 13
    NameTag.Center = true
    NameTag.Outline = true
    NameTag.Color = Color3.new(1, 1, 1)
    NameTag.Font = 2
    
    ESPCache[Player] = {
        Box = Box,
        HealthBar = HealthBar,
        NameTag = NameTag,
        LastHealth = 100
    }
end

-- Initialize ESP for existing players
for _, Player in ipairs(game:GetService("Players"):GetPlayers()) do
    CreateESP(Player)
end

-- Connect events
game:GetService("Players").PlayerAdded:Connect(CreateESP)
game:GetService("Players").PlayerRemoving:Connect(function(Player)
    if ESPCache[Player] then
        ESPCache[Player].Box:Remove()
        ESPCache[Player].HealthBar:Remove()
        ESPCache[Player].NameTag:Remove()
        ESPCache[Player] = nil
    end
end)

-- Main Render Loop
game:GetService("RunService").RenderStepped:Connect(function()
    local UserInputService = game:GetService("UserInputService")
    local Camera = workspace.CurrentCamera
    local LocalPlayer = game:GetService("Players").LocalPlayer
    local MousePosition = UserInputService:GetMouseLocation()
    
    -- Update FOV Circle
    FOVCircle.Visible = CFG.ShowFOV
    FOVCircle.Position = MousePosition
    FOVCircle.Radius = CFG.FOV
    FOVCircle.Color = CFG.FOVColor
    
    -- Update WalkSpeed
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = CFG.Speed
    end
    
    -- Hitbox Extender (Actual hitbox expansion)
    for _, Player in ipairs(game:GetService("Players"):GetPlayers()) do
        if Player ~= LocalPlayer and Player.Character then
            local Root = Player.Character:FindFirstChild("HumanoidRootPart")
            if Root then
                if CFG.Aimbot then
                    -- Store original size if not stored
                    if not OriginalSizes[Player] then
                        OriginalSizes[Player] = Root.Size
                    end
                    -- Expand hitbox
                    Root.Size = Vector3.new(CFG.HitboxSize, CFG.HitboxSize, CFG.HitboxSize)
                    Root.Transparency = 0.8 -- Make it visible so you can see the hitbox
                    
                    -- Also expand other important parts for better hit detection
                    local Head = Player.Character:FindFirstChild("Head")
                    if Head then
                        Head.Size = Vector3.new(CFG.HitboxSize * 0.8, CFG.HitboxSize * 0.8, CFG.HitboxSize * 0.8)
                        Head.Transparency = 0.8
                    end
                    
                    local Torso = Player.Character:FindFirstChild("Torso") or Player.Character:FindFirstChild("UpperTorso")
                    if Torso then
                        Torso.Size = Vector3.new(CFG.HitboxSize * 0.9, CFG.HitboxSize * 0.9, CFG.HitboxSize * 0.9)
                        Torso.Transparency = 0.8
                    end
                else
                    -- Restore original sizes when aimbot is off
                    if OriginalSizes[Player] then
                        Root.Size = OriginalSizes[Player]
                        Root.Transparency = 0
                        
                        local Head = Player.Character:FindFirstChild("Head")
                        if Head then
                            Head.Size = Vector3.new(2, 1, 1) -- Default head size
                            Head.Transparency = 0
                        end
                        
                        local Torso = Player.Character:FindFirstChild("Torso") or Player.Character:FindFirstChild("UpperTorso")
                        if Torso then
                            Torso.Size = Vector3.new(2, 2, 1) -- Default torso size
                            Torso.Transparency = 0
                        end
                    end
                end
            end
        end
    end
    
    -- Aimbot
    if CFG.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local ClosestPlayer = nil
        local ClosestDistance = CFG.FOV
        
        for _, Player in ipairs(game:GetService("Players"):GetPlayers()) do
            if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("Head") then
                if CFG.TeamCheck and Player.Team == LocalPlayer.Team then continue end
                
                -- Use the expanded hitbox parts for aiming
                local TargetPart = Player.Character:FindFirstChild("Head") or Player.Character:FindFirstChild("HumanoidRootPart")
                if TargetPart then
                    local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(TargetPart.Position)
                    
                    if OnScreen then
                        local Distance = (Vector2.new(ScreenPosition.X, ScreenPosition.Y) - MousePosition).Magnitude
                        if Distance < ClosestDistance then
                            ClosestPlayer = Player
                            ClosestDistance = Distance
                        end
                    end
                end
            end
        end
        
        if ClosestPlayer and ClosestPlayer.Character then
            local TargetPart = ClosestPlayer.Character:FindFirstChild("Head") or ClosestPlayer.Character:FindFirstChild("HumanoidRootPart")
            if TargetPart then
                Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, TargetPart.Position)
            end
        end
    end
    
    -- ESP (with dynamic health bars)
    for Player, Objects in pairs(ESPCache) do
        if CFG.ESP and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
            local Root = Player.Character.HumanoidRootPart
            local Humanoid = Player.Character:FindFirstChildOfClass("Humanoid")
            
            if Root and Humanoid and Humanoid.Health > 0 then
                local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(Root.Position)
                
                if OnScreen and (not CFG.TeamCheck or Player.Team ~= LocalPlayer.Team) then
                    -- Calculate box size based on character height
                    local TopPosition = Camera:WorldToViewportPoint(Root.Position + Vector3.new(0, 3, 0)).Y
                    local BottomPosition = Camera:WorldToViewportPoint(Root.Position - Vector3.new(0, 3, 0)).Y
                    local Height = math.abs(TopPosition - BottomPosition)
                    local Width = Height * 0.6
                    
                    -- Update Box
                    Objects.Box.Visible = true
                    Objects.Box.Size = Vector2.new(Width, Height)
                    Objects.Box.Position = Vector2.new(ScreenPosition.X - Width/2, ScreenPosition.Y - Height/2)
                    Objects.Box.Color = CFG.ESPColor
                    
                    -- Update Name
                    Objects.NameTag.Visible = true
                    Objects.NameTag.Position = Vector2.new(ScreenPosition.X, ScreenPosition.Y - Height/2 - 15)
                    Objects.NameTag.Text = Player.Name .. " [" .. math.floor(Humanoid.Health) .. "]"
                    
                    -- Update Health Bar (Dynamic - updates in real-time)
                    if CFG.HealthESP then
                        local HealthPercent = math.clamp(Humanoid.Health / Humanoid.MaxHealth, 0, 1)
                        
                        -- Health bar background (optional, but we'll just use the line)
                        Objects.HealthBar.Visible = true
                        Objects.HealthBar.From = Vector2.new(Objects.Box.Position.X - 5, Objects.Box.Position.Y + Height)
                        Objects.HealthBar.To = Vector2.new(Objects.Box.Position.X - 5, Objects.Box.Position.Y + Height - (Height * HealthPercent))
                        
                        -- Color changes based on health percentage
                        Objects.HealthBar.Color = Color3.fromRGB(
                            math.floor(255 - (255 * HealthPercent)),  -- Red increases as health decreases
                            math.floor(255 * HealthPercent),          -- Green decreases as health decreases
                            0
                        )
                        
                        -- Store last health for debugging
                        Objects.LastHealth = Humanoid.Health
                    else
                        Objects.HealthBar.Visible = false
                    end
                    
                    continue
                end
            end
        end
        
        -- Hide if not visible
        Objects.Box.Visible = false
        Objects.HealthBar.Visible = false
        Objects.NameTag.Visible = false
    end
end)

-- Cleanup on game leave
game:GetService("Players").LocalPlayer.OnTeleport:Connect(function()
    for Player, Objects in pairs(ESPCache) do
        if Objects.Box then Objects.Box:Remove() end
        if Objects.HealthBar then Objects.HealthBar:Remove() end
        if Objects.NameTag then Objects.NameTag:Remove() end
    end
end)

-- Welcome Notification
Rayfield:Notify({
    Title = "NASA MASTER SUITE v4.4",
    Content = "Loaded Successfully!",
    Duration = 3
})
