-- Roblox Cheat Logic
-- Created by: Rozix
-- Version: 1.0

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Cheat State Management
local CheatState = {
    Aimbot = {
        Enabled = false,
        FOV = 90,
        Smoothness = 0.1,
        TargetPart = "Head",
        TeamCheck = false,
        VisibleCheck = false
    },
    ESP = {
        Enabled = false,
        BoxESP = true,
        NameESP = true,
        HealthESP = true,
        DistanceESP = true,
        SkeletonESP = false,
        MaxDistance = 1000,
        TeamCheck = false
    },
    Nametags = {
        Enabled = false,
        ShowHealth = true,
        ShowDistance = true,
        MaxDistance = 500,
        TeamCheck = false
    }
}

-- Utility Functions
local function getTeam(player)
    return player.Team
end

local function isEnemy(player)
    if not CheatState.ESP.TeamCheck then return true end
    return getTeam(player) ~= getTeam(LocalPlayer)
end

local function isVisible(target)
    if not CheatState.Aimbot.VisibleCheck then return true end
    
    local origin = Camera.CFrame.Position
    local targetPart = target:FindFirstChild(CheatState.Aimbot.TargetPart)
    if not targetPart then return false end
    
    local direction = (targetPart.Position - origin).Unit
    local ray = Ray.new(origin, direction * 1000)
    local hit, position = Workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
    
    return hit and hit:IsDescendantOf(target)
end

local function getDistance(position)
    return (position - Camera.CFrame.Position).Magnitude
end

-- Aimbot Logic
local aimbotTarget = nil
local aimbotConnection = nil

local function findAimbotTarget()
    local closestTarget = nil
    local closestAngle = CheatState.Aimbot.FOV
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character or not player.Character:FindFirstChild("Humanoid") then continue end
        if player.Character.Humanoid.Health <= 0 then continue end
        if not isEnemy(player) then continue end
        
        local targetPart = player.Character:FindFirstChild(CheatState.Aimbot.TargetPart)
        if not targetPart then continue end
        
        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
        if not onScreen then continue end
        
        local mousePos = UserInputService:GetMouseLocation()
        local angle = math.sqrt((screenPos.X - mousePos.X)^2 + (screenPos.Y - mousePos.Y)^2)
        
        if angle < closestAngle and isVisible(player.Character) then
            closestAngle = angle
            closestTarget = targetPart
        end
    end
    
    return closestTarget
end

local function updateAimbot()
    if not CheatState.Aimbot.Enabled then
        aimbotTarget = nil
        return
    end
    
    aimbotTarget = findAimbotTarget()
    
    if aimbotTarget then
        local currentCFrame = Camera.CFrame
        local targetCFrame = CFrame.new(currentCFrame.Position, aimbotTarget.Position)
        local smoothedCFrame = currentCFrame:Lerp(targetCFrame, CheatState.Aimbot.Smoothness)
        Camera.CFrame = smoothedCFrame
    end
end

-- ESP Logic
local espDrawings = {}
local espConnection = nil

local function createESPDrawings(player)
    espDrawings[player] = {
        Box = Drawing.new("Square"),
        Name = Drawing.new("Text"),
        Health = Drawing.new("Text"),
        Distance = Drawing.new("Text"),
        Skeleton = {}
    }
end

local function removeESPDrawings(player)
    if espDrawings[player] then
        espDrawings[player].Box:Remove()
        espDrawings[player].Name:Remove()
        espDrawings[player].Health:Remove()
        espDrawings[player].Distance:Remove()
        
        for _, line in pairs(espDrawings[player].Skeleton) do
            line:Remove()
        end
        
        espDrawings[player] = nil
    end
end

local function createSkeletonLines(character)
    local lines = {}
    local connections = {
        {"Head", "UpperTorso"},
        {"UpperTorso", "LowerTorso"},
        {"UpperTorso", "LeftUpperArm"},
        {"LeftUpperArm", "LeftLowerArm"},
        {"LeftLowerArm", "LeftHand"},
        {"UpperTorso", "RightUpperArm"},
        {"RightUpperArm", "RightLowerArm"},
        {"RightLowerArm", "RightHand"},
        {"LowerTorso", "LeftUpperLeg"},
        {"LeftUpperLeg", "LeftLowerLeg"},
        {"LeftLowerLeg", "LeftFoot"},
        {"LowerTorso", "RightUpperLeg"},
        {"RightUpperLeg", "RightLowerLeg"},
        {"RightLowerLeg", "RightFoot"}
    }
    
    for _, connection in pairs(connections) do
        local line = Drawing.new("Line")
        line.Color = Color3.new(1, 1, 1)
        line.Thickness = 1
        line.Transparency = 1
        table.insert(lines, line)
    end
    
    return lines
end

local function updateESP()
    if not CheatState.ESP.Enabled then
        for player in pairs(espDrawings) do
            removeESPDrawings(player)
        end
        return
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character or not player.Character:FindFirstChild("Humanoid") then continue end
        if player.Character.Humanoid.Health <= 0 then continue end
        if not isEnemy(player) then continue end
        
        local character = player.Character
        local humanoid = character.Humanoid
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not rootPart then continue end
        
        local distance = getDistance(rootPart.Position)
        if distance > CheatState.ESP.MaxDistance then continue end
        
        local screenPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
        if not onScreen then continue end
        
        -- Create drawings if they don't exist
        if not espDrawings[player] then
            createESPDrawings(player)
            espDrawings[player].Skeleton = createSkeletonLines(character)
        end
        
        local drawings = espDrawings[player]
        
        -- Box ESP
        if CheatState.ESP.BoxESP then
            local size = math.max(50, 2000 / distance)
            drawings.Box.Visible = true
            drawings.Box.Size = Vector2.new(size, size * 1.5)
            drawings.Box.Position = Vector2.new(screenPos.X - size/2, screenPos.Y - size * 0.75)
            drawings.Box.Color = Color3.new(1, 0, 0)
            drawings.Box.Thickness = 2
            drawings.Box.Filled = false
        else
            drawings.Box.Visible = false
        end
        
        -- Name ESP
        if CheatState.ESP.NameESP then
            drawings.Name.Visible = true
            drawings.Name.Position = Vector2.new(screenPos.X, screenPos.Y - 100)
            drawings.Name.Text = player.Name
            drawings.Name.Color = Color3.new(1, 1, 1)
            drawings.Name.Size = 14
            drawings.Name.Center = true
            drawings.Name.Outline = true
        else
            drawings.Name.Visible = false
        end
        
        -- Health ESP
        if CheatState.ESP.HealthESP then
            drawings.Health.Visible = true
            drawings.Health.Position = Vector2.new(screenPos.X, screenPos.Y - 85)
            drawings.Health.Text = "HP: " .. math.floor(humanoid.Health) .. "/" .. humanoid.MaxHealth
            drawings.Health.Color = humanoid.Health > 50 and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
            drawings.Health.Size = 12
            drawings.Health.Center = true
            drawings.Health.Outline = true
        else
            drawings.Health.Visible = false
        end
        
        -- Distance ESP
        if CheatState.ESP.DistanceESP then
            drawings.Distance.Visible = true
            drawings.Distance.Position = Vector2.new(screenPos.X, screenPos.Y - 70)
            drawings.Distance.Text = math.floor(distance) .. "m"
            drawings.Distance.Color = Color3.new(1, 1, 0)
            drawings.Distance.Size = 12
            drawings.Distance.Center = true
            drawings.Distance.Outline = true
        else
            drawings.Distance.Visible = false
        end
        
        -- Skeleton ESP
        if CheatState.ESP.SkeletonESP then
            local connections = {
                {"Head", "UpperTorso"},
                {"UpperTorso", "LowerTorso"},
                {"UpperTorso", "LeftUpperArm"},
                {"LeftUpperArm", "LeftLowerArm"},
                {"LeftLowerArm", "LeftHand"},
                {"UpperTorso", "RightUpperArm"},
                {"RightUpperArm", "RightLowerArm"},
                {"RightLowerArm", "RightHand"},
                {"LowerTorso", "LeftUpperLeg"},
                {"LeftUpperLeg", "LeftLowerLeg"},
                {"LeftLowerLeg", "LeftFoot"},
                {"LowerTorso", "RightUpperLeg"},
                {"RightUpperLeg", "RightLowerLeg"},
                {"RightLowerLeg", "RightFoot"}
            }
            
            for i, connection in pairs(connections) do
                local part1 = character:FindFirstChild(connection[1])
                local part2 = character:FindFirstChild(connection[2])
                
                if part1 and part2 then
                    local pos1, onScreen1 = Camera:WorldToViewportPoint(part1.Position)
                    local pos2, onScreen2 = Camera:WorldToViewportPoint(part2.Position)
                    
                    if onScreen1 and onScreen2 then
                        drawings.Skeleton[i].Visible = true
                        drawings.Skeleton[i].From = Vector2.new(pos1.X, pos1.Y)
                        drawings.Skeleton[i].To = Vector2.new(pos2.X, pos2.Y)
                        drawings.Skeleton[i].Color = Color3.new(1, 1, 1)
                    else
                        drawings.Skeleton[i].Visible = false
                    end
                else
                    drawings.Skeleton[i].Visible = false
                end
            end
        else
            for _, line in pairs(drawings.Skeleton) do
                line.Visible = false
            end
        end
    end
    
    -- Remove drawings for players that left
    for player in pairs(espDrawings) do
        local found = false
        for _, p in pairs(Players:GetPlayers()) do
            if p == player then
                found = true
                break
            end
        end
        if not found then
            removeESPDrawings(player)
        end
    end
end

-- Nametags Logic
local nametagDrawings = {}
local nametagConnection = nil

local function createNametagDrawings(player)
    nametagDrawings[player] = {
        Name = Drawing.new("Text"),
        Health = Drawing.new("Text"),
        Distance = Drawing.new("Text")
    }
end

local function removeNametagDrawings(player)
    if nametagDrawings[player] then
        nametagDrawings[player].Name:Remove()
        nametagDrawings[player].Health:Remove()
        nametagDrawings[player].Distance:Remove()
        nametagDrawings[player] = nil
    end
end

local function updateNametags()
    if not CheatState.Nametags.Enabled then
        for player in pairs(nametagDrawings) do
            removeNametagDrawings(player)
        end
        return
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character or not player.Character:FindFirstChild("Humanoid") then continue end
        if player.Character.Humanoid.Health <= 0 then continue end
        if not isEnemy(player) then continue end
        
        local character = player.Character
        local humanoid = character.Humanoid
        local head = character:FindFirstChild("Head")
        if not head then continue end
        
        local distance = getDistance(head.Position)
        if distance > CheatState.Nametags.MaxDistance then continue end
        
        local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        if not onScreen then continue end
        
        -- Create drawings if they don't exist
        if not nametagDrawings[player] then
            createNametagDrawings(player)
        end
        
        local drawings = nametagDrawings[player]
        
        -- Name
        drawings.Name.Visible = true
        drawings.Name.Position = Vector2.new(screenPos.X, screenPos.Y)
        drawings.Name.Text = player.Name
        drawings.Name.Color = Color3.new(1, 1, 1)
        drawings.Name.Size = 16
        drawings.Name.Center = true
        drawings.Name.Outline = true
        drawings.Name.Font = 2
        
        -- Health
        if CheatState.Nametags.ShowHealth then
            drawings.Health.Visible = true
            drawings.Health.Position = Vector2.new(screenPos.X, screenPos.Y + 18)
            drawings.Health.Text = "❤️ " .. math.floor(humanoid.Health)
            drawings.Health.Color = humanoid.Health > 50 and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
            drawings.Health.Size = 14
            drawings.Health.Center = true
            drawings.Health.Outline = true
            drawings.Health.Font = 2
        else
            drawings.Health.Visible = false
        end
        
        -- Distance
        if CheatState.Nametags.ShowDistance then
            drawings.Distance.Visible = true
            drawings.Distance.Position = Vector2.new(screenPos.X, screenPos.Y + 34)
            drawings.Distance.Text = math.floor(distance) .. "m"
            drawings.Distance.Color = Color3.new(1, 1, 0)
            drawings.Distance.Size = 12
            drawings.Distance.Center = true
            drawings.Distance.Outline = true
            drawings.Distance.Font = 2
        else
            drawings.Distance.Visible = false
        end
    end
    
    -- Remove drawings for players that left
    for player in pairs(nametagDrawings) do
        local found = false
        for _, p in pairs(Players:GetPlayers()) do
            if p == player then
                found = true
                break
            end
        end
        if not found then
            removeNametagDrawings(player)
        end
    end
end

-- Control Functions
local function startAimbot()
    if aimbotConnection then return end
    aimbotConnection = RunService.RenderStepped:Connect(updateAimbot)
end

local function stopAimbot()
    if aimbotConnection then
        aimbotConnection:Disconnect()
        aimbotConnection = nil
    end
end

local function startESP()
    if espConnection then return end
    espConnection = RunService.RenderStepped:Connect(updateESP)
end

local function stopESP()
    if espConnection then
        espConnection:Disconnect()
        espConnection = nil
    end
    for player in pairs(espDrawings) do
        removeESPDrawings(player)
    end
end

local function startNametags()
    if nametagConnection then return end
    nametagConnection = RunService.RenderStepped:Connect(updateNametags)
end

local function stopNametags()
    if nametagConnection then
        nametagConnection:Disconnect()
        nametagConnection = nil
    end
    for player in pairs(nametagDrawings) do
        removeNametagDrawings(player)
    end
end

-- Public API
return {
    CheatState = CheatState,
    
    -- Aimbot Functions
    StartAimbot = startAimbot,
    StopAimbot = stopAimbot,
    
    -- ESP Functions
    StartESP = startESP,
    StopESP = stopESP,
    
    -- Nametags Functions
    StartNametags = startNametags,
    StopNametags = stopNametags,
    
    -- Utility Functions
    IsEnemy = isEnemy,
    GetDistance = getDistance,
    IsVisible = isVisible
}