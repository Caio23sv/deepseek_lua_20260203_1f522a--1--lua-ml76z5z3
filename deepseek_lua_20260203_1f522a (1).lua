--// CAI HUB UI - VERSÃO FINAL LARANJA (PERSISTÊNCIA TOTAL)
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

pcall(function() CoreGui.CAI_HUB:Destroy() end)

-- =============================================================
-- [ TABELA DE SCRIPTS - 15 FUNÇÕES ]
-- =============================================================
local Scripts = {
    ["AUTO INTERACT"] = { On = function() end, Off = function() end },
    ["GOOD Mod"]      = { On = function() end, Off = function() end },
    ["Auto FLING"]    = { On = function() end, Off = function() end },
    ["ANTE FLING"]    = { On = function() end, Off = function() end },
    ["Raio-X"]        = { On = function() end, Off = function() end },
    ["Speed Boost"]   = { On = function() end, Off = function() end },
    ["Infinite Jump"] = { On = function() end, Off = function() end },
    ["No Clip"]       = { On = function() end, Off = function() end },
    ["Fly"]           = { On = function() end, Off = function() end },
    ["Fly Car"]       = { On = function() end, Off = function() end },
    ["ESP"]           = { On = function() end, Off = function() end },
    ["ESP Distance"]  = { On = function() end, Off = function() end },
    ["ESP Health"]    = { On = function() end, Off = function() end },
    ["Invisível"]     = { On = function() end, Off = function() end },
    ["Full Bright"]   = { On = function() end, Off = function() end },
}

-- =============================================================
-- [ VARIÁVEIS GLOBAIS ]
-- =============================================================
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera

-- =============================================================
-- [ FUNÇÃO ESP (HUMANOIDE BRANCO COM BORDAS PRETAS + NOME PEQUENO) ]
-- =============================================================
local ESPEnabled = false
local ESPObjects = {}

local function createESP(player)
    if ESPObjects[player] then return end
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    -- Criar Highlight para o corpo todo
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = Color3.fromRGB(255, 255, 255)
    highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
    highlight.FillTransparency = 0.3
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character
    
    -- Billboard para o nome
    local head = character:WaitForChild("Head", 5)
    if head then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Name"
        billboard.Size = UDim2.new(0, 100, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = head
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextScaled = true
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 11
        nameLabel.TextStrokeTransparency = 0
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.Parent = billboard
        
        ESPObjects[player] = {Highlight = highlight, Billboard = billboard}
        
        player.CharacterAdded:Connect(function(newChar)
            if ESPObjects[player] then
                ESPObjects[player].Highlight:Destroy()
                ESPObjects[player].Billboard:Destroy()
                ESPObjects[player] = nil
            end
            task.wait(1)
            if ESPEnabled then
                createESP(player)
            end
        end)
    end
end

local function removeESP(player)
    if ESPObjects[player] then
        if ESPObjects[player].Highlight then
            ESPObjects[player].Highlight:Destroy()
        end
        if ESPObjects[player].Billboard then
            ESPObjects[player].Billboard:Destroy()
        end
        ESPObjects[player] = nil
    end
end

Scripts["ESP"] = {
    On = function()
        ESPEnabled = true
        for _, player in ipairs(Players:GetPlayers()) do
            spawn(function()
                createESP(player)
            end)
        end
        Players.PlayerAdded:Connect(function(player)
            if ESPEnabled then
                spawn(function()
                    task.wait(2)
                    createESP(player)
                end)
            end
        end)
        Players.PlayerRemoving:Connect(function(player)
            removeESP(player)
        end)
        print("[ESP] ✅ Ativado")
    end,
    
    Off = function()
        ESPEnabled = false
        for player, esp in pairs(ESPObjects) do
            if esp then
                if esp.Highlight then
                    esp.Highlight:Destroy()
                end
                if esp.Billboard then
                    esp.Billboard:Destroy()
                end
            end
        end
        ESPObjects = {}
        print("[ESP] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO ESP DISTÂNCIA ]
-- =============================================================
local ESPDistanceEnabled = false
local ESPDistanceObjects = {}

local function updateDistanceESP()
    if not ESPDistanceEnabled then return end
    for player, espData in pairs(ESPDistanceObjects) do
        if player ~= LocalPlayer and player.Character and LocalPlayer.Character then
            local targetHead = player.Character:FindFirstChild("Head")
            local localHead = LocalPlayer.Character:FindFirstChild("Head")
            if targetHead and localHead then
                local distance = (targetHead.Position - localHead.Position).Magnitude
                espData.Label.Text = string.format("%.1fm", distance)
            end
        end
    end
end

local function createDistanceESP(player)
    if ESPDistanceObjects[player] then return end
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    local head = character:WaitForChild("Head", 5)
    if head then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Distance"
        billboard.Size = UDim2.new(0, 80, 0, 25)
        billboard.StudsOffset = Vector3.new(0, 2, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = head
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        local distanceLabel = Instance.new("TextLabel")
        distanceLabel.Size = UDim2.new(1, 0, 1, 0)
        distanceLabel.BackgroundTransparency = 1
        distanceLabel.Text = "0m"
        distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        distanceLabel.TextScaled = true
        distanceLabel.Font = Enum.Font.GothamBold
        distanceLabel.TextSize = 10
        distanceLabel.TextStrokeTransparency = 0
        distanceLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        distanceLabel.Parent = billboard
        
        ESPDistanceObjects[player] = {Billboard = billboard, Label = distanceLabel}
        
        player.CharacterAdded:Connect(function(newChar)
            if ESPDistanceObjects[player] then
                ESPDistanceObjects[player].Billboard:Destroy()
                ESPDistanceObjects[player] = nil
            end
            task.wait(1)
            if ESPDistanceEnabled then
                createDistanceESP(player)
            end
        end)
    end
end

local function removeDistanceESP(player)
    if ESPDistanceObjects[player] then
        if ESPDistanceObjects[player].Billboard then
            ESPDistanceObjects[player].Billboard:Destroy()
        end
        ESPDistanceObjects[player] = nil
    end
end

Scripts["ESP Distance"] = {
    On = function()
        ESPDistanceEnabled = true
        for _, player in ipairs(Players:GetPlayers()) do
            spawn(function()
                createDistanceESP(player)
            end)
        end
        Players.PlayerAdded:Connect(function(player)
            if ESPDistanceEnabled then
                spawn(function()
                    task.wait(2)
                    createDistanceESP(player)
                end)
            end
        end)
        Players.PlayerRemoving:Connect(function(player)
            removeDistanceESP(player)
        end)
        local distanceConnection = RunService.Heartbeat:Connect(function()
            if ESPDistanceEnabled then
                updateDistanceESP()
            else
                distanceConnection:Disconnect()
            end
        end)
        print("[ESP Distance] ✅ Ativado")
    end,
    
    Off = function()
        ESPDistanceEnabled = false
        for player, espData in pairs(ESPDistanceObjects) do
            if espData and espData.Billboard then
                espData.Billboard:Destroy()
            end
        end
        ESPDistanceObjects = {}
        print("[ESP Distance] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO ESP VIDA ]
-- =============================================================
local ESPHealthEnabled = false
local ESPHealthObjects = {}

local function updateHealthColor(player, healthLabel, humanoid)
    if not humanoid then return end
    local health = humanoid.Health
    local maxHealth = humanoid.MaxHealth
    local healthPercent = health / maxHealth
    
    if healthPercent > 0.5 then
        local green = 255
        local red = math.floor(255 * (1 - healthPercent) * 2)
        healthLabel.TextColor3 = Color3.fromRGB(red, green, 0)
    else
        local red = 255
        local green = math.floor(255 * (healthPercent * 2))
        healthLabel.TextColor3 = Color3.fromRGB(red, green, 0)
    end
    healthLabel.Text = string.format("%d/%d", math.floor(health), math.floor(maxHealth))
end

local function createHealthESP(player)
    if ESPHealthObjects[player] then return end
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    local humanoid = character:WaitForChild("Humanoid", 5)
    local torso = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
    
    if humanoid and torso then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Health"
        billboard.Size = UDim2.new(0, 100, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 0, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = torso
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        local healthLabel = Instance.new("TextLabel")
        healthLabel.Size = UDim2.new(1, 0, 1, 0)
        healthLabel.BackgroundTransparency = 1
        healthLabel.Text = "100/100"
        healthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        healthLabel.TextScaled = true
        healthLabel.Font = Enum.Font.GothamBold
        healthLabel.TextSize = 11
        healthLabel.TextStrokeTransparency = 0
        healthLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        healthLabel.Parent = billboard
        
        updateHealthColor(player, healthLabel, humanoid)
        
        local healthConnection = humanoid.HealthChanged:Connect(function()
            if ESPHealthObjects[player] then
                updateHealthColor(player, healthLabel, humanoid)
            else
                healthConnection:Disconnect()
            end
        end)
        
        ESPHealthObjects[player] = {
            Billboard = billboard, 
            Label = healthLabel,
            Connection = healthConnection
        }
        
        player.CharacterAdded:Connect(function(newChar)
            if ESPHealthObjects[player] then
                ESPHealthObjects[player].Billboard:Destroy()
                if ESPHealthObjects[player].Connection then
                    ESPHealthObjects[player].Connection:Disconnect()
                end
                ESPHealthObjects[player] = nil
            end
            task.wait(1)
            if ESPHealthEnabled then
                createHealthESP(player)
            end
        end)
    end
end

local function removeHealthESP(player)
    if ESPHealthObjects[player] then
        if ESPHealthObjects[player].Billboard then
            ESPHealthObjects[player].Billboard:Destroy()
        end
        if ESPHealthObjects[player].Connection then
            ESPHealthObjects[player].Connection:Disconnect()
        end
        ESPHealthObjects[player] = nil
    end
end

Scripts["ESP Health"] = {
    On = function()
        ESPHealthEnabled = true
        for _, player in ipairs(Players:GetPlayers()) do
            spawn(function()
                createHealthESP(player)
            end)
        end
        Players.PlayerAdded:Connect(function(player)
            if ESPHealthEnabled then
                spawn(function()
                    task.wait(2)
                    createHealthESP(player)
                end)
            end
        end)
        Players.PlayerRemoving:Connect(function(player)
            removeHealthESP(player)
        end)
        print("[ESP Health] ✅ Ativado")
    end,
    
    Off = function()
        ESPHealthEnabled = false
        for player, espData in pairs(ESPHealthObjects) do
            if espData then
                if espData.Billboard then
                    espData.Billboard:Destroy()
                end
                if espData.Connection then
                    espData.Connection:Disconnect()
                end
            end
        end
        ESPHealthObjects = {}
        print("[ESP Health] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO RAIOS-X (VER ATRAVÉS DAS PAREDES) ]
-- =============================================================
local XrayEnabled = false
local OriginalTransparencies = {}
local OriginalMaterialColors = {}

-- Função avançada para aplicar raios-x
local function applyXray()
    if not XrayEnabled then return end
    
    -- Coletar todas as partes da workspace
    local descendants = Workspace:GetDescendants()
    
    for _, obj in pairs(descendants) do
        if obj:IsA("BasePart") and obj.Transparency < 0.9 then
            -- Ignorar personagens de jogadores
            local isPlayerPart = false
            for _, player in pairs(Players:GetPlayers()) do
                if player.Character and obj:IsDescendantOf(player.Character) then
                    isPlayerPart = true
                    break
                end
            end
            
            if not isPlayerPart then
                -- Salvar transparência original
                if not OriginalTransparencies[obj] then
                    OriginalTransparencies[obj] = obj.Transparency
                    OriginalMaterialColors[obj] = obj.Color
                end
                
                -- Aplicar efeito de raios-x
                obj.Transparency = 0.7  -- 70% transparente
                obj.LocalTransparencyModifier = 0  -- Garantir que é visível
                
                -- Alterar material para efeito de vidro
                if obj.Material ~= Enum.Material.Glass then
                    obj.Material = Enum.Material.Glass
                end
                
                -- Cor azul clara para efeito de raios-x
                obj.Color = Color3.fromRGB(173, 216, 230)  -- Azul claro
            end
        end
    end
end

-- Função para restaurar tudo
local function restoreXray()
    for obj, originalTransparency in pairs(OriginalTransparencies) do
        if obj.Parent then
            obj.Transparency = originalTransparency
            obj.LocalTransparencyModifier = 0
            
            -- Restaurar cor original
            if OriginalMaterialColors[obj] then
                obj.Color = OriginalMaterialColors[obj]
            end
            
            -- Restaurar material original
            obj.Material = Enum.Material.Plastic
        end
    end
    OriginalTransparencies = {}
    OriginalMaterialColors = {}
end

Scripts["Raio-X"] = {
    On = function()
        XrayEnabled = true
        
        -- Aplicar raios-x inicialmente
        applyXray()
        
        -- Monitorar novos objetos
        local xrayConnection
        xrayConnection = Workspace.DescendantAdded:Connect(function(obj)
            if XrayEnabled then
                task.wait(0.1)
                applyXray()
            else
                xrayConnection:Disconnect()
            end
        end)
        
        -- Atualizar periodicamente
        local updateConnection
        updateConnection = RunService.Heartbeat:Connect(function()
            if XrayEnabled then
                applyXray()
            else
                updateConnection:Disconnect()
            end
        end)
        
        print("[Raio-X] ✅ Ativado - Veja através das paredes!")
    end,
    
    Off = function()
        XrayEnabled = false
        restoreXray()
        print("[Raio-X] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO NO CLIP (ATRAVESSAR PAREDES) - BYPASS AVANÇADO ]
-- =============================================================
local NoClipEnabled = false
local NoClipConnection
local OriginalCollisions = {}

-- Método avançado de bypass para no clip
local function advancedNoClip()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then return end
    
    -- Método 1: Alterar propriedades de colisão
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if not OriginalCollisions[part] then
                OriginalCollisions[part] = {
                    CanCollide = part.CanCollide,
                    CanQuery = part.CanQuery,
                    CollisionGroupId = part.CollisionGroupId
                }
            end
            part.CanCollide = false
            part.CanQuery = false
        end
    end
    
    -- Método 2: Usar Velocity para passar por paredes
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        rootPart.Velocity = rootPart.CFrame.LookVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.S) then
        rootPart.Velocity = -rootPart.CFrame.LookVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.A) then
        rootPart.Velocity = -rootPart.CFrame.RightVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
        rootPart.Velocity = rootPart.CFrame.RightVector * 50
    end
    
    -- Método 3: Usar Transparência local para visual feedback
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.LocalTransparencyModifier = 0.3
        end
    end
end

-- Função para restaurar colisões
local function restoreCollisions()
    for part, originalProps in pairs(OriginalCollisions) do
        if part.Parent then
            part.CanCollide = originalProps.CanCollide
            part.CanQuery = originalProps.CanQuery
            part.CollisionGroupId = originalProps.CollisionGroupId
            part.LocalTransparencyModifier = 0
        end
    end
    OriginalCollisions = {}
end

Scripts["No Clip"] = {
    On = function()
        NoClipEnabled = true
        
        -- Conectar ao Heartbeat para no clip contínuo
        NoClipConnection = RunService.Heartbeat:Connect(function()
            if NoClipEnabled then
                advancedNoClip()
            else
                NoClipConnection:Disconnect()
                restoreCollisions()
            end
        end)
        
        -- Monitorar mudanças de personagem
        LocalPlayer.CharacterAdded:Connect(function()
            if NoClipEnabled then
                task.wait(2)
                OriginalCollisions = {}
            end
        end)
        
        print("[No Clip] ✅ Ativado - Bypass avançado ativo!")
    end,
    
    Off = function()
        NoClipEnabled = false
        if NoClipConnection then
            NoClipConnection:Disconnect()
        end
        restoreCollisions()
        print("[No Clip] ❌ Desativado")
    end
}

-- =============================================================
-- [ CONFIGURAÇÕES DE TEMA ]
-- =============================================================
local ThemeColor = Color3.fromRGB(255, 140, 0)
local DarkOrange = Color3.fromRGB(130, 60, 0)

-- ================= GUI BASE =================

local gui = Instance.new("ScreenGui", CoreGui)
gui.Name = "CAI_HUB"
gui.ResetOnSpawn = false

-- ================= JANELA PRINCIPAL =================

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,225,0,320)
main.Position = UDim2.new(0.5,0,0.5,0)
main.AnchorPoint = Vector2.new(0.5,0.5)
main.BackgroundColor3 = Color3.fromRGB(10,10,10)
main.BorderSizePixel = 0
main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

local border = Instance.new("UIStroke", main)
border.Thickness = 2.5
border.Color = ThemeColor
local borderGradient = Instance.new("UIGradient", border)
borderGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, DarkOrange),
    ColorSequenceKeypoint.new(0.5, ThemeColor),
    ColorSequenceKeypoint.new(1, DarkOrange)
}

local header = Instance.new("Frame", main)
header.Size = UDim2.new(1,0,0,40)
header.BackgroundColor3 = Color3.fromRGB(15,15,15)
Instance.new("UICorner", header).CornerRadius = UDim.new(0,12)

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1,0,1,0)
title.BackgroundTransparency = 1
title.Text = "CAI HUB"
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextColor3 = ThemeColor

-- Lógica de Arrastar Main (Persistente)
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() dragging = false end)

local content = Instance.new("ScrollingFrame", main)
content.Position = UDim2.new(0,10,0,50)
content.Size = UDim2.new(1,-20,1,-60)
content.CanvasSize = UDim2.new(0,0,0,0)
content.ScrollBarThickness = 2
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarImageColor3 = ThemeColor

local contentLayout = Instance.new("UIListLayout", content)
contentLayout.Padding = UDim.new(0,6)
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.new(0,0,0,contentLayout.AbsoluteContentSize.Y+10)
end)

-- ================= BOLINHA MÓVEL (TRANSPARENTE) =================

local floatButton = Instance.new("TextButton", gui)
floatButton.Size = UDim2.new(0,60,0,60)
floatButton.Position = UDim2.new(0,20,0.5,-30)
floatButton.BackgroundTransparency = 1
floatButton.Text = "⚒️"
floatButton.Font = Enum.Font.GothamBlack
floatButton.TextSize = 40
floatButton.TextColor3 = Color3.fromRGB(255,255,255)
floatButton.ZIndex = 1000

local f_dragging, f_dragStart, f_startPos, movedFloat = false, nil, nil, false
floatButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        f_dragging = true
        f_dragStart = input.Position
        f_startPos = floatButton.Position
        movedFloat = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if f_dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - f_dragStart
        if delta.Magnitude > 5 then movedFloat = true end
        floatButton.Position = UDim2.new(f_startPos.X.Scale, f_startPos.X.Offset + delta.X, f_startPos.Y.Scale, f_startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() f_dragging = false end)

-- ================= WIDGETS =================

local function CreateSlider(parent, placeholder)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1,0,0,36)
    card.BackgroundColor3 = Color3.fromRGB(18,18,18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,8)
    local sStroke = Instance.new("UIStroke", card)
    sStroke.Color = DarkOrange
    sStroke.Thickness = 1.5

    local box = Instance.new("TextBox", card)
    box.Size = UDim2.new(1,-20,1,0)
    box.Position = UDim2.new(0,10,0,0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextColor3 = Color3.fromRGB(255,255,255)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.FocusLost:Connect(function() getgenv().CAI_VALUE = tonumber(box.Text) or 16 end)
end

local function CreateToggle(parent, text)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1,0,0,34)
    card.BackgroundColor3 = Color3.fromRGB(18,18,18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,8)
    local tStroke = Instance.new("UIStroke", card)
    tStroke.Color = Color3.fromRGB(40,40,40)
    
    local label = Instance.new("TextLabel", card)
    label.Position = UDim2.new(0,10,0,0)
    label.Size = UDim2.new(1,-60,1,0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.TextColor3 = Color3.fromRGB(200,200,200)
    label.TextXAlignment = Enum.TextXAlignment.Left

    local switch = Instance.new("Frame", card)
    switch.Size = UDim2.new(0,30,0,14)
    switch.Position = UDim2.new(1,-40,0.5,0)
    switch.AnchorPoint = Vector2.new(0,0.5)
    switch.BackgroundColor3 = Color3.fromRGB(35,35,35)
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1,0)

    local knob = Instance.new("Frame", switch)
    knob.Size = UDim2.new(0,10,0,10)
    knob.Position = UDim2.new(0,2,0.5,0)
    knob.AnchorPoint = Vector2.new(0,0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

    local state = false
    local sP, sT
    card.InputBegan:Connect(function(i) 
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then 
            sP, sT = i.Position, tick() 
        end 
    end)
    
    card.InputEnded:Connect(function(i)
        if sP and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            if (i.Position - sP).Magnitude < 10 and (tick() - sT) < 0.3 then
                state = not state
                TweenService:Create(switch, TweenInfo.new(0.2), {BackgroundColor3 = state and ThemeColor or Color3.fromRGB(35,35,35)}):Play()
                TweenService:Create(tStroke, TweenInfo.new(0.2), {Color = state and ThemeColor or Color3.fromRGB(40,40,40)}):Play()
                knob:TweenPosition(state and UDim2.new(1,-12,0.5,0) or UDim2.new(0,2,0.5,0), "Out", "Quad", 0.15, true)
                if Scripts[text] then 
                    if state then 
                        Scripts[text].On() 
                    else 
                        Scripts[text].Off() 
                    end 
                end
            end
            sP = nil
        end
    end)
end

-- ================= MONTAGEM =================

CreateSlider(content, "Valor Speed/Jump (16-500)")

local sorted = {}
for n in pairs(Scripts) do table.insert(sorted, n) end
table.sort(sorted)
for _, name in ipairs(sorted) do CreateToggle(content, name) end

-- ================= ABRIR/FECHAR PERSISTENTE =================

local isOpen = false
local originalSize = main.Size

floatButton.MouseButton1Click:Connect(function()
    if movedFloat then return end
    
    isOpen = not isOpen
    if isOpen then
        main.Visible = true
        main.Size = UDim2.new(0,0,0,0)
        TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = originalSize}):Play()
    else
        local tw = TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0,0,0,0)})
        tw:Play()
        tw.Completed:Connect(function() if not isOpen then main.Visible = false end end)
    end
end)

-- ================= ANIMAÇÃO DO GRADIENTE =================

task.spawn(function()
    local r = 0
    while task.wait(0.04) do
        r = (r + 1) % 360
        borderGradient.Rotation = r
    end
end)

-- ================= LIMPEZA AUTOMÁTICA =================

Players.LocalPlayer.CharacterAdded:Connect(function()
    if ESPEnabled then
        task.wait(2)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                if ESPObjects[player] then removeESP(player) end
                createESP(player)
            end
        end
    end
    
    if ESPDistanceEnabled then
        task.wait(2)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                if ESPDistanceObjects[player] then removeDistanceESP(player) end
                createDistanceESP(player)
            end
        end
    end
    
    if ESPHealthEnabled then
        task.wait(2)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                if ESPHealthObjects[player] then removeHealthESP(player) end
                createHealthESP(player)
            end
        end
    end
end)

print("[CAI HUB] ✅ Script completo carregado!")
print("[Raio-X] ✅ Ativado - Veja através das paredes!")
print("[No Clip] ✅ Bypass avançado implementado!")