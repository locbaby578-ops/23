-- MOMEN BYPASS AIM  | South Bronx   (versión simplificada y optimizada - febrero 2026)

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("MOMEN BYPASS AIM | South Bronx", "DarkTheme")

local MainTab = Window:NewTab("Main")
local VisualsTab = Window:NewTab("Visuals")
local CombatTab = Window:NewTab("Combat")

local s = game:GetService("RunService")
local plrs = game:GetService("Players")
local lp = plrs.LocalPlayer
local cam = workspace.CurrentCamera

-- ────────────────────────────────────────────────────────────────
--                     Hitbox Expander (solo cabeza)
-- ────────────────────────────────────────────────────────────────

local HeadSizeEnabled = false
local HeadSizeValue = 5

local HeadSection = CombatTab:NewSection("Hitbox (Head only)")

HeadSection:NewToggle("Enable Head Expander", "", function(state)
    HeadSizeEnabled = state
end)

HeadSection:NewSlider("Head Size", "Ajusta el tamaño de la cabeza", 30, 4, function(v)
    HeadSizeValue = v
end)

s.RenderStepped:Connect(function()
    if not HeadSizeEnabled then return end
    
    for _, player in ipairs(plrs:GetPlayers()) do
        if player == lp or not player.Character then continue end
        
        local head = player.Character:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            head.Size = Vector3.new(HeadSizeValue, HeadSizeValue, HeadSizeValue)
            head.Transparency = 0.7
            head.CanCollide = false
            head.LocalTransparencyModifier = 0.7
        end
    end
end)

-- Limpieza al desactivar / al salir del personaje
lp.CharacterRemoving:Connect(function()
    for _, player in ipairs(plrs:GetPlayers()) do
        if player ~= lp and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head then
                head.Size = Vector3.new(2,1,1)
                head.Transparency = 0
                head.CanCollide = true
            end
        end
    end
end)

-- ────────────────────────────────────────────────────────────────
--                           ESP Section
-- ────────────────────────────────────────────────────────────────

local ESP = {
    Box   = {Enabled = false, Color = Color3.fromRGB(255,80,80)},
    Name  = {Enabled = false, Color = Color3.fromRGB(220,220,255)},
    Line  = {Enabled = false, Color = Color3.fromRGB(255,160,60)},
}

local espDrawings = {}

local function createESP(player)
    if player == lp then return end
    
    local box = Drawing.new("Square")
    box.Thickness = 1.4
    box.Filled = false
    box.Transparency = 0.95
    
    local name = Drawing.new("Text")
    name.Size = 13
    name.Center = true
    name.Outline = true
    name.Font = 2
    
    local line = Drawing.new("Line")
    line.Thickness = 1.3
    line.Transparency = 0.92
    
    espDrawings[player] = {Box = box, Name = name, Line = line}
    
    local con
    con = s.RenderStepped:Connect(function()
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") or not player.Character:FindFirstChild("Head") then
            box.Visible = false
            name.Visible = false
            line.Visible = false
            return
        end
        
        local root = player.Character.HumanoidRootPart
        local head = player.Character.Head
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            box.Visible = false
            name.Visible = false
            line.Visible = false
            return
        end
        
        local rootPos, onScreen = cam:WorldToViewportPoint(root.Position)
        if not onScreen then
            box.Visible = false
            name.Visible = false
            line.Visible = false
            return
        end
        
        -- Box 2D
        if ESP.Box.Enabled then
            local headPos = cam:WorldToViewportPoint(head.Position + Vector3.new(0,0.8,0))
            local legPos  = cam:WorldToViewportPoint(root.Position - Vector3.new(0,3.5,0))
            
            local sizeX = math.abs(headPos.X - legPos.X) * 2.4
            local sizeY = math.abs(headPos.Y - legPos.Y) * 1.8
            
            box.Size = Vector2.new(sizeX, sizeY)
            box.Position = Vector2.new(rootPos.X - sizeX/2, rootPos.Y - sizeY/2)
            box.Color = ESP.Box.Color
            box.Visible = true
        else
            box.Visible = false
        end
        
        -- Name
        if ESP.Name.Enabled then
            name.Text = player.Name .. " [" .. math.floor(hum.Health) .. "]"
            name.Position = Vector2.new(rootPos.X, rootPos.Y - 36)
            name.Color = ESP.Name.Color
            name.Visible = true
        else
            name.Visible = false
        end
        
        -- Tracer (Line)
        if ESP.Line.Enabled then
            line.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
            line.To = Vector2.new(rootPos.X, rootPos.Y)
            line.Color = ESP.Line.Color
            line.Visible = true
        else
            line.Visible = false
        end
    end)
    
    player.CharacterRemoving:Connect(function()
        box:Remove()
        name:Remove()
        line:Remove()
        espDrawings[player] = nil
        con:Disconnect()
    end)
end

-- Inicializar ESP para jugadores existentes
for _, player in ipairs(plrs:GetPlayers()) do
    if player.Character then
        task.spawn(createESP, player)
    end
    player.CharacterAdded:Connect(function()
        task.wait(0.4)
        createESP(player)
    end)
end

plrs.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.4)
        createESP(player)
    end)
end)

-- ────────────────────────────────────────────────────────────────
--                         Visuals Toggles
-- ────────────────────────────────────────────────────────────────

local ESPSection = VisualsTab:NewSection("ESP Controls")

ESPSection:NewToggle("Box ESP", "", function(v)
    ESP.Box.Enabled = v
end)

ESPSection:NewToggle("Name ESP", "", function(v)
    ESP.Name.Enabled = v
end)

ESPSection:NewToggle("Tracer ESP", "", function(v)
    ESP.Line.Enabled = v
end)

ESPSection:NewColorPicker("Box Color", "", Color3.fromRGB(255,80,80), function(c)
    ESP.Box.Color = c
end)

ESPSection:NewColorPicker("Name Color", "", Color3.fromRGB(220,220,255), function(c)
    ESP.Name.Color = c
end)

ESPSection:NewColorPicker("Tracer Color", "", Color3.fromRGB(255,160,60), function(c)
    ESP.Line.Color = c
end)

print("Script cargado - Hitbox cabeza + ESP (Box/Name/Tracer) limpio")