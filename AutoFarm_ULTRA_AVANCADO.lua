-- ===== AUTO FARM ULTRA AVANÇADO - BLOX FRUITS =====
-- Versão Profissional com Recursos Premium Tipo Redz Hub
-- Desenvolvido com máxima performance e segurança

repeat wait() until game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ===== VARIÁVEIS GLOBAIS =====
_G.AutoFarmAtivo = false
_G.SafeFarm = true
_G.AutoQuestAtivo = true
_G.AutoAttackAtivo = true
_G.AutoEquipAtivo = true
_G.SkipTransition = true
_G.FarmSpeed = 1
_G.NotAutoEquip = false

local stats = {
    kills = 0,
    quests = 0,
    xp = 0,
    startTime = 0,
    lastKillTime = 0,
    sessionKills = 0
}

local config = {
    World = 1,
    CurrentMob = "",
    CurrentQuest = "",
    TeleportSpeed = 300,
    AttackDistance = 30,
    QuestDistance = 50,
    AutoRestart = true
}

local tween = nil
local isDragging = false
local dragStartPos = nil
local frameStartPos = nil

-- ===== DETECTAR MUNDO =====
if game.PlaceId == 2753915549 then
    config.World = 1
elseif game.PlaceId == 4442272183 then
    config.World = 2
elseif game.PlaceId == 7449423635 then
    config.World = 3
end

-- ===== ANTI-DETECÇÃO E PROTEÇÃO =====
local function SetupAntiDetection()
    if getrawmetatable and setreadonly and newcclosure then
        local grm = getrawmetatable(game)
        setreadonly(grm, false)
        local old = grm.__namecall
        
        grm.__namecall = newcclosure(function(self, ...)
            local args = {...}
            local methodName = tostring(args[1])
            
            local bannedMethods = {
                "TeleportDetect", "CHECKER_1", "CHECKER", "GUI_CHECK",
                "OneMoreTime", "checkingSPEED", "BANREMOTE", "PERMAIDBAN",
                "KICKREMOTE", "BR_KICKPC", "BR_KICKMOBILE"
            }
            
            for _, method in ipairs(bannedMethods) do
                if methodName == method then return end
            end
            
            return old(self, ...)
        end)
        
        setreadonly(grm, true)
    end
end

SetupAntiDetection()

-- ===== PROTEÇÃO DE CHARACTER =====
spawn(function()
    while wait() do
        if _G.SafeFarm and LocalPlayer.Character then
            pcall(function()
                local scriptsToRemove = {
                    "General", "Shiftlock", "FallDamage", "4444", "CamBob",
                    "JumpCD", "Looking", "Run", "RobloxMotor6DBugFix",
                    "Clans", "Codes", "CustomForceField", "MenuBloodSp", "PlayerList"
                }
                
                for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                    if v:IsA("LocalScript") and table.find(scriptsToRemove, v.Name) then
                        v:Destroy()
                    end
                end
                
                for _, v in pairs(LocalPlayer.PlayerScripts:GetDescendants()) do
                    if v:IsA("LocalScript") and table.find(scriptsToRemove, v.Name) then
                        v:Destroy()
                    end
                end
            end)
        end
    end
end)

-- ===== DATABASE COMPLETO DE MOBS (WORLD 1) =====
local MobDatabase = {
    {range = {1, 9}, mob = "Bandit", quest = "BanditQuest1", questLvl = 1, mobPos = Vector3.new(1045.96, 27.00, 1560.82), npcPos = CFrame.new(1059.37, 15.45, 1550.42, 0.9397, 0, -0.342, 0, 1, 0, 0.342, 0, 0.9397)},
    {range = {10, 14}, mob = "Monkey", quest = "JungleQuest", questLvl = 1, mobPos = Vector3.new(-1448.52, 67.85, 11.47), npcPos = CFrame.new(-1598.09, 35.55, 153.38, 0, 0, 1, 0, 1, 0, -1, 0, 0)},
    {range = {15, 29}, mob = "Gorilla", quest = "JungleQuest", questLvl = 2, mobPos = Vector3.new(-1129.88, 40.46, -525.42), npcPos = CFrame.new(-1598.09, 35.55, 153.38, 0, 0, 1, 0, 1, 0, -1, 0, 0)},
    {range = {30, 39}, mob = "Pirate", quest = "BuggyQuest1", questLvl = 1, mobPos = Vector3.new(-1103.51, 13.75, 3896.09), npcPos = CFrame.new(-1141.07, 4.10, 3831.55, 0.9659, 0, -0.2588, 0, 1, 0, 0.2588, 0, 0.9659)},
    {range = {40, 59}, mob = "Brute", quest = "BuggyQuest1", questLvl = 2, mobPos = Vector3.new(-1140.08, 14.81, 4322.92), npcPos = CFrame.new(-1141.07, 4.10, 3831.55, 0.9659, 0, -0.2588, 0, 1, 0, 0.2588, 0, 0.9659)},
    {range = {60, 74}, mob = "Desert Bandit", quest = "DesertQuest", questLvl = 1, mobPos = Vector3.new(924.80, 6.45, 4481.59), npcPos = CFrame.new(894.49, 5.14, 4392.43, 0.8192, 0, -0.5736, 0, 1, 0, 0.5736, 0, 0.8192)},
    {range = {75, 89}, mob = "Desert Officer", quest = "DesertQuest", questLvl = 2, mobPos = Vector3.new(1608.28, 8.61, 4371.01), npcPos = CFrame.new(894.49, 5.14, 4392.43, 0.8192, 0, -0.5736, 0, 1, 0, 0.5736, 0, 0.8192)},
    {range = {90, 99}, mob = "Snow Bandit", quest = "SnowQuest", questLvl = 1, mobPos = Vector3.new(1342.63, 102.08, -1353.99), npcPos = CFrame.new(1286.89, 103.06, -1171.57, 0.766, 0, 0.6428, 0, 1, 0, -0.6428, 0, 0.766)},
    {range = {100, 119}, mob = "Snow Officer", quest = "SnowQuest", questLvl = 2, mobPos = Vector3.new(1076.54, 102.08, -1454.16), npcPos = CFrame.new(1286.89, 103.06, -1171.57, 0.766, 0, 0.6428, 0, 1, 0, -0.6428, 0, 0.766)},
}

-- ===== FUNÇÕES PRINCIPAIS =====

local function GetMobConfig()
    local level = LocalPlayer.Data.Level.Value
    for _, config in ipairs(MobDatabase) do
        if level >= config.range[1] and level <= config.range[2] then
            return config
        end
    end
    return MobDatabase[1]
end

local function Teleport(CFramePos)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local distance = (CFramePos.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
    local speed = math.max(370, math.min(20000, 300 * _G.FarmSpeed))
    
    if tween then pcall(function() tween:Cancel() end) end
    
    local tweenService = game:GetService("TweenService")
    tween = tweenService:Create(
        LocalPlayer.Character.HumanoidRootPart,
        TweenInfo.new(distance / speed, Enum.EasingStyle.Linear),
        {CFrame = CFramePos}
    )
    tween:Play()
end

local function EquipWeapon(weaponName)
    if _G.NotAutoEquip then return end
    
    pcall(function()
        local weapon = LocalPlayer.Backpack:FindFirstChild(weaponName)
        if weapon then
            LocalPlayer.Character.Humanoid:EquipTool(weapon)
            wait(0.15)
        end
    end)
end

local function AcceptQuest(questName, questLevel)
    pcall(function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer(questName, questLevel)
        stats.quests = stats.quests + 1
    end)
end

local function AttackMob(mobCFrame)
    pcall(function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("MouseClick", mobCFrame.Position)
        stats.kills = stats.kills + 1
        stats.sessionKills = stats.sessionKills + 1
        stats.lastKillTime = tick()
    end)
end

local function GetNearestMob(mobName)
    local nearest = nil
    local nearestDistance = math.huge
    
    pcall(function()
        if workspace.Enemies:FindFirstChild(mobName) then
            for _, mob in pairs(workspace.Enemies[mobName]:GetChildren()) do
                if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                    local distance = (mob.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if distance < nearestDistance then
                        nearest = mob
                        nearestDistance = distance
                    end
                end
            end
        end
    end)
    
    return nearest, nearestDistance
end

local function ProcessAutoFarm()
    if not _G.AutoFarmAtivo or not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        return
    end
    
    pcall(function()
        local mobConfig = GetMobConfig()
        config.CurrentMob = mobConfig.mob
        config.CurrentQuest = mobConfig.quest
        
        local playerPos = LocalPlayer.Character.HumanoidRootPart.Position
        local npcDistance = (playerPos - mobConfig.npcPos.Position).Magnitude
        
        -- Se longe do NPC, ir para lá
        if npcDistance > config.QuestDistance then
            Teleport(mobConfig.npcPos)
            wait(2)
            
            if _G.AutoQuestAtivo then
                AcceptQuest(mobConfig.quest, mobConfig.questLvl)
            end
        else
            -- Procurar mob
            local nearestMob, distance = GetNearestMob(mobConfig.mob)
            
            if nearestMob then
                local mobPos = nearestMob.HumanoidRootPart.Position
                local mobDistance = (playerPos - mobPos).Magnitude
                
                if mobDistance > config.AttackDistance then
                    -- Teleportar perto do mob
                    Teleport(nearestMob.HumanoidRootPart.CFrame + nearestMob.HumanoidRootPart.CFrame.LookVector * 8)
                else
                    -- Atacar
                    if _G.AutoAttackAtivo then
                        AttackMob(nearestMob.HumanoidRootPart.CFrame)
                        wait(0.1)
                    end
                end
            else
                -- Ir para spawn padrão se nenhum mob encontrado
                Teleport(CFrame.new(mobConfig.mobPos))
            end
        end
    end)
end

-- ===== CRIAÇÃO DA GUI PROFISSIONAL =====

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmProGUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 360, 0, 420)
mainFrame.Position = UDim2.new(1, -380, 0, 20)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
mainFrame.BorderSizePixel = 0
mainFrame.CornerRadius = UDim.new(0, 15)
mainFrame.Parent = screenGui

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(60, 200, 100)
UIStroke.Thickness = 2.5
UIStroke.Parent = mainFrame

-- Efeito de brilho (gradiente sutil)
local gradientBg = Instance.new("UIGradient")
gradientBg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 15, 15)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 10))
})
gradientBg.Rotation = 90
gradientBg.Parent = mainFrame

-- ===== HEADER =====
local headerFrame = Instance.new("Frame")
headerFrame.Name = "Header"
headerFrame.Size = UDim2.new(1, 0, 0, 60)
headerFrame.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
headerFrame.BorderSizePixel = 0
headerFrame.CornerRadius = UDim.new(0, 15)
headerFrame.Parent = mainFrame

local headerGradient = Instance.new("UIGradient")
headerGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 80, 60)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 30, 20))
})
headerGradient.Rotation = 90
headerGradient.Parent = headerFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -50, 1, 0)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
titleLabel.TextSize = 20
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "⚡ AUTO FARM PRO"
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextYAlignment = Enum.TextYAlignment.Center
titleLabel.Parent = headerFrame

local versionLabel = Instance.new("TextLabel")
versionLabel.Size = UDim2.new(0, 80, 0, 20)
versionLabel.Position = UDim2.new(1, -90, 0, 20)
versionLabel.BackgroundTransparency = 1
versionLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
versionLabel.TextSize = 10
versionLabel.Font = Enum.Font.Gotham
versionLabel.Text = "v3.0 ULTRA"
versionLabel.Parent = headerFrame

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseBtn"
closeButton.Size = UDim2.new(0, 35, 0, 35)
closeButton.Position = UDim2.new(1, -45, 0.5, -17.5)
closeButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
closeButton.TextColor3 = Color3.fromRGB(255, 100, 100)
closeButton.TextSize = 22
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "✕"
closeButton.BorderSizePixel = 0
closeButton.Parent = headerFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 10)
closeCorner.Parent = closeButton

closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

closeButton.MouseEnter:Connect(function()
    closeButton.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

closeButton.MouseLeave:Connect(function()
    closeButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    closeButton.TextColor3 = Color3.fromRGB(255, 100, 100)
end)

-- ===== CONTENT CONTAINER =====
local contentFrame = Instance.new("Frame")
contentFrame.Name = "Content"
contentFrame.Size = UDim2.new(1, 0, 1, -60)
contentFrame.Position = UDim2.new(0, 0, 0, 60)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame

-- ===== TOGGLE PRINCIPAL =====
local toggleFrame = Instance.new("Frame")
toggleFrame.Name = "ToggleFrame"
toggleFrame.Size = UDim2.new(1, -30, 0, 55)
toggleFrame.Position = UDim2.new(0, 15, 0, 15)
toggleFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
toggleFrame.BorderSizePixel = 0
toggleFrame.CornerRadius = UDim.new(0, 10)
toggleFrame.Parent = contentFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 10)
toggleCorner.Parent = toggleFrame

local toggleLabel = Instance.new("TextLabel")
toggleLabel.Size = UDim2.new(0.6, 0, 1, 0)
toggleLabel.BackgroundTransparency = 1
toggleLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
toggleLabel.TextSize = 16
toggleLabel.Font = Enum.Font.GothamBold
toggleLabel.Text = "AUTO FARM"
toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
toggleLabel.TextYAlignment = Enum.TextYAlignment.Center
toggleLabel.Position = UDim2.new(0, 15, 0, 0)
toggleLabel.Parent = toggleFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.4, 0, 1, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
statusLabel.TextSize = 14
statusLabel.Font = Enum.Font.GothamBold
statusLabel.Text = "● INATIVO"
statusLabel.TextXAlignment = Enum.TextXAlignment.Right
statusLabel.TextYAlignment = Enum.TextYAlignment.Center
statusLabel.Position = UDim2.new(0, -15, 0, 0)
statusLabel.Parent = toggleFrame

local switchBg = Instance.new("Frame")
switchBg.Name = "Switch"
switchBg.Size = UDim2.new(0, 65, 0, 40)
switchBg.Position = UDim2.new(1, -80, 0.5, -20)
switchBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
switchBg.BorderSizePixel = 0
switchBg.CornerRadius = UDim.new(0, 20)
switchBg.Parent = toggleFrame

local switchCorner = Instance.new("UICorner")
switchCorner.CornerRadius = UDim.new(0, 20)
switchCorner.Parent = switchBg

local switchButton = Instance.new("Frame")
switchButton.Size = UDim2.new(0, 32, 0, 32)
switchButton.Position = UDim2.new(0, 4, 0.5, -16)
switchButton.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
switchButton.BorderSizePixel = 0
switchButton.CornerRadius = UDim.new(1, 0)
switchButton.Parent = switchBg

local switchButtonCorner = Instance.new("UICorner")
switchButtonCorner.CornerRadius = UDim.new(0, 8)
switchButtonCorner.Parent = switchButton

-- ===== STATS BOX =====
local statsFrame = Instance.new("Frame")
statsFrame.Name = "Stats"
statsFrame.Size = UDim2.new(1, -30, 0, 100)
statsFrame.Position = UDim2.new(0, 15, 0, 80)
statsFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
statsFrame.BorderSizePixel = 0
statsFrame.CornerRadius = UDim.new(0, 10)
statsFrame.Parent = contentFrame

local statsCorner = Instance.new("UICorner")
statsCorner.CornerRadius = UDim.new(0, 10)
statsCorner.Parent = statsFrame

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0.5, -6, 0, 35)
gridLayout.CellPadding = UDim2.new(0, 6, 0, 6)
gridLayout.StartCorner = Enum.StartCorner.TopLeft
gridLayout.FillDirection = Enum.FillDirection.Horizontal
gridLayout.Parent = statsFrame

local function CreateStatLabel(Name, Color)
    local label = Instance.new("TextLabel")
    label.Name = Name
    label.BackgroundTransparency = 1
    label.TextColor3 = Color
    label.TextSize = 11
    label.Font = Enum.Font.Gotham
    label.Text = Name .. ": 0"
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Parent = statsFrame
    return label
end

local killsLabel = CreateStatLabel("Kills", Color3.fromRGB(100, 200, 100))
local timeLabel = CreateStatLabel("Tempo", Color3.fromRGB(100, 150, 255))
local rateLabel = CreateStatLabel("Taxa", Color3.fromRGB(255, 200, 100))
local levelLabel = CreateStatLabel("Level", Color3.fromRGB(200, 100, 255))

-- ===== FEATURE TOGGLES =====
local featuresFrame = Instance.new("Frame")
featuresFrame.Name = "Features"
featuresFrame.Size = UDim2.new(1, -30, 0, 95)
featuresFrame.Position = UDim2.new(0, 15, 0, 190)
featuresFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
featuresFrame.BorderSizePixel = 0
featuresFrame.CornerRadius = UDim.new(0, 10)
featuresFrame.Parent = contentFrame

local featuresCorner = Instance.new("UICorner")
featuresCorner.CornerRadius = UDim.new(0, 10)
featuresCorner.Parent = featuresFrame

local featuresGrid = Instance.new("UIGridLayout")
featuresGrid.CellSize = UDim2.new(0.5, -6, 0, 40)
featuresGrid.CellPadding = UDim2.new(0, 6, 0, 6)
featuresGrid.StartCorner = Enum.StartCorner.TopLeft
featuresGrid.FillDirection = Enum.FillDirection.Horizontal
featuresGrid.Parent = featuresFrame

local function CreateToggleButton(Name, Text, DefaultState)
    local btn = Instance.new("TextButton")
    btn.Name = Name
    btn.BackgroundColor3 = DefaultState and Color3.fromRGB(0, 150, 100) or Color3.fromRGB(60, 60, 60)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBold
    btn.Text = Text
    btn.BorderSizePixel = 0
    btn.CornerRadius = UDim.new(0, 8)
    btn.Parent = featuresFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn
    
    return btn
end

local questBtn = CreateToggleButton("QuestBtn", "📋 Auto Quest", _G.AutoQuestAtivo)
local attackBtn = CreateToggleButton("AttackBtn", "⚔️ Auto Attack", _G.AutoAttackAtivo)
local equipBtn = CreateToggleButton("EquipBtn", "🎯 Auto Equip", _G.AutoEquipAtivo)
local speedBtn = CreateToggleButton("SpeedBtn", "🚀 Speed x2", _G.FarmSpeed > 1)

-- ===== BUTTONS SECTION =====
local buttonsFrame = Instance.new("Frame")
buttonsFrame.Name = "Buttons"
buttonsFrame.Size = UDim2.new(1, -30, 0, 45)
buttonsFrame.Position = UDim2.new(0, 15, 0, 295)
buttonsFrame.BackgroundTransparency = 1
buttonsFrame.BorderSizePixel = 0
buttonsFrame.Parent = contentFrame

local buttonGrid = Instance.new("UIGridLayout")
buttonGrid.CellSize = UDim2.new(0.5, -6, 1, 0)
buttonGrid.CellPadding = UDim2.new(0, 6, 0, 0)
buttonGrid.FillDirection = Enum.FillDirection.Horizontal
buttonGrid.Parent = buttonsFrame

local function CreateActionButton(Name, Text, Color)
    local btn = Instance.new("TextButton")
    btn.Name = Name
    btn.BackgroundColor3 = Color
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.Text = Text
    btn.BorderSizePixel = 0
    btn.CornerRadius = UDim.new(0, 8)
    btn.Parent = buttonsFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn
    
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(
            math.min(255, Color.R * 255 + 40),
            math.min(255, Color.G * 255 + 40),
            math.min(255, Color.B * 255 + 40)
        )
    end)
    
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = Color
    end)
    
    return btn
end

local resetBtn = CreateActionButton("Reset", "🔄 Reset", Color3.fromRGB(100, 100, 100))
local stopBtn = CreateActionButton("Stop", "⏹️ Stop", Color3.fromRGB(200, 50, 50))

-- ===== EVENTOS =====

local function ToggleAutoFarm()
    _G.AutoFarmAtivo = not _G.AutoFarmAtivo
    
    if _G.AutoFarmAtivo then
        stats.startTime = tick()
        stats.kills = 0
        stats.quests = 0
        stats.sessionKills = 0
        
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
        statusLabel.Text = "● ATIVO"
        switchBg.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
        
        game:GetService("TweenService"):Create(
            switchButton,
            TweenInfo.new(0.3, Enum.EasingStyle.Quad),
            {Position = UDim2.new(0, 29, 0.5, -16)}
        ):Play()
    else
        statusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
        statusLabel.Text = "● INATIVO"
        switchBg.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        
        game:GetService("TweenService"):Create(
            switchButton,
            TweenInfo.new(0.3, Enum.EasingStyle.Quad),
            {Position = UDim2.new(0, 4, 0.5, -16)}
        ):Play()
    end
end

toggleFrame.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        ToggleAutoFarm()
    end
end)

questBtn.MouseButton1Click:Connect(function()
    _G.AutoQuestAtivo = not _G.AutoQuestAtivo
    questBtn.BackgroundColor3 = _G.AutoQuestAtivo and Color3.fromRGB(0, 150, 100) or Color3.fromRGB(60, 60, 60)
end)

attackBtn.MouseButton1Click:Connect(function()
    _G.AutoAttackAtivo = not _G.AutoAttackAtivo
    attackBtn.BackgroundColor3 = _G.AutoAttackAtivo and Color3.fromRGB(0, 150, 100) or Color3.fromRGB(60, 60, 60)
end)

equipBtn.MouseButton1Click:Connect(function()
    _G.AutoEquipAtivo = not _G.AutoEquipAtivo
    _G.NotAutoEquip = not _G.AutoEquipAtivo
    equipBtn.BackgroundColor3 = _G.AutoEquipAtivo and Color3.fromRGB(0, 150, 100) or Color3.fromRGB(60, 60, 60)
end)

speedBtn.MouseButton1Click:Connect(function()
    _G.FarmSpeed = _G.FarmSpeed == 1 and 2 or 1
    speedBtn.BackgroundColor3 = _G.FarmSpeed > 1 and Color3.fromRGB(0, 150, 100) or Color3.fromRGB(60, 60, 60)
end)

resetBtn.MouseButton1Click:Connect(function()
    stats.kills = 0
    stats.quests = 0
    stats.sessionKills = 0
    stats.startTime = tick()
end)

stopBtn.MouseButton1Click:Connect(function()
    _G.AutoFarmAtivo = false
    ToggleAutoFarm()
end)

-- ===== DRAGGING =====
local function StartDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = true
        dragStartPos = Vector2.new(Mouse.X, Mouse.Y)
        frameStartPos = mainFrame.Position
    end
end

local function EndDrag()
    isDragging = false
end

local function OnMouseMove()
    if isDragging then
        local delta = Vector2.new(Mouse.X, Mouse.Y) - dragStartPos
        mainFrame.Position = UDim2.new(frameStartPos.X.Scale, frameStartPos.X.Offset + delta.X, frameStartPos.Y.Scale, frameStartPos.Y.Offset + delta.Y)
    end
end

headerFrame.InputBegan:Connect(StartDrag)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        EndDrag()
    end
end)
Mouse.Move:Connect(OnMouseMove)

-- ===== ATUALIZAÇÕES =====
spawn(function()
    while wait(1) do
        pcall(function()
            if _G.AutoFarmAtivo then
                local elapsed = math.floor(tick() - stats.startTime)
                local minutes = math.floor(elapsed / 60)
                local seconds = elapsed % 60
                
                killsLabel.Text = "Kills: " .. stats.kills
                timeLabel.Text = string.format("Tempo: %d:%02d", minutes, seconds)
                rateLabel.Text = string.format("Taxa: %.1f/min", (stats.kills / math.max(1, elapsed)) * 60)
                
                if LocalPlayer:FindFirstChild("Data") then
                    levelLabel.Text = "Level: " .. LocalPlayer.Data.Level.Value
                end
            end
        end)
    end
end)

-- ===== MAIN LOOP =====
spawn(function()
    while wait(0.2) do
        if _G.AutoFarmAtivo then
            ProcessAutoFarm()
        end
    end
end)

print("✓ AUTO FARM ULTRA AVANÇADO CARREGADO!")
print("✓ Versão 3.0 - Tipo Redz Hub")
print("✓ Tudo pronto para usar!")
