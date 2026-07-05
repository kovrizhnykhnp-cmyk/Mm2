--[[
    MURDER MYSTERY 2 - PREMIUM SCRIPT (FIXED)
    Features: ESP Players, Invisibility
]]

-- СЕРВИСЫ
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- НАСТРОЙКИ
local Settings = {
    ESP_Enabled = false,
    Invisibility = false
}

-- ПЕРЕМЕННЫЕ
local espObjects = {}
local murderPlayer = nil
local sheriffPlayer = nil
local espConnections = {}
local invisConnection = nil

-- ПОИСК РОЛЕЙ ИГРОКОВ
local function detectRoles()
    murderPlayer = nil
    sheriffPlayer = nil
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            local backpack = player.Backpack
            
            if character then
                -- Проверка на Murder (нож в руке)
                if character:FindFirstChild("Knife") then
                    murderPlayer = player
                end
                
                -- Проверка на Sheriff (пистолет в руке)
                if character:FindFirstChild("Gun") then
                    sheriffPlayer = player
                end
            end
            
            if backpack then
                -- Проверка на Murder (нож в рюкзаке)
                if backpack:FindFirstChild("Knife") then
                    murderPlayer = player
                end
                
                -- Проверка на Sheriff (пистолет в рюкзаке)
                if backpack:FindFirstChild("Gun") then
                    sheriffPlayer = player
                end
            end
        end
    end
end

-- ОПРЕДЕЛЕНИЕ РОЛИ ИГРОКА
local function getPlayerRole(player)
    if player == murderPlayer then
        return "MURDERER"
    elseif player == sheriffPlayer then
        return "SHERIFF"
    else
        return "INNOCENT"
    end
end

-- ЦВЕТ ПО РОЛИ
local function getRoleColor(player)
    if player == murderPlayer then
        return Color3.fromRGB(255, 0, 0)     -- Красный для Murder
    elseif player == sheriffPlayer then
        return Color3.fromRGB(0, 100, 255)   -- Синий для Sheriff
    else
        return Color3.fromRGB(0, 255, 0)     -- Зелёный для Innocent
    end
end

-- === ESP PLAYERS ===
local function createESPForPlayer(player)
    if player == LocalPlayer then return end
    
    local function setupESP(character)
        -- Ждём появления Head
        local head = nil
        local attempts = 0
        while not head and attempts < 20 do
            head = character:FindFirstChild("Head")
            task.wait(0.1)
            attempts = attempts + 1
        end
        
        if not head then return end
        
        -- Создаём Highlight (Box ESP)
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESP_Highlight"
        highlight.FillTransparency = 0.6
        highlight.OutlineTransparency = 0
        highlight.OutlineColor = Color3.new(1, 1, 1)
        highlight.Adornee = character
        highlight.Parent = character
        
        -- Создаём BillboardGui (текст над головой)
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Billboard"
        billboard.Size = UDim2.new(0, 200, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 3.5, 0)
        billboard.AlwaysOnTop = true
        billboard.MaxDistance = 1000
        billboard.Adornee = head
        billboard.Parent = head
        
        -- Имя игрока
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0, 20)
        nameLabel.BackgroundTransparency = 1
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextStrokeTransparency = 0.5
        nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 12
        nameLabel.Text = player.Name
        nameLabel.Parent = billboard
        
        -- Роль игрока
        local roleLabel = Instance.new("TextLabel")
        roleLabel.Size = UDim2.new(1, 0, 0, 20)
        roleLabel.Position = UDim2.new(0, 0, 0, 20)
        roleLabel.BackgroundTransparency = 1
        roleLabel.TextStrokeTransparency = 0.5
        roleLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        roleLabel.Font = Enum.Font.GothamBlack
        roleLabel.TextSize = 14
        roleLabel.Text = getPlayerRole(player)
        roleLabel.TextColor3 = getRoleColor(player)
        roleLabel.Parent = billboard
        
        -- Сохраняем для очистки
        local espData = {
            highlight = highlight,
            billboard = billboard,
            player = player,
            character = character,
            roleLabel = roleLabel
        }
        table.insert(espObjects, espData)
        
        -- Обновление каждый кадр
        local updateConnection
        updateConnection = RunService.Heartbeat:Connect(function()
            if not Settings.ESP_Enabled then
                updateConnection:Disconnect()
                return
            end
            
            -- Проверяем что персонаж жив
            if not character or not character.Parent then
                updateConnection:Disconnect()
                -- Удаляем ESP объекты
                pcall(function() 
                    if highlight and highlight.Parent then
                        highlight:Destroy() 
                    end
                end)
                pcall(function() 
                    if billboard and billboard.Parent then
                        billboard:Destroy() 
                    end
                end)
                for i, data in pairs(espObjects) do
                    if data == espData then
                        table.remove(espObjects, i)
                        break
                    end
                end
                return
            end
            
            -- Обновляем цвета
            local role = getPlayerRole(player)
            local color = getRoleColor(player)
            
            pcall(function()
                if highlight and highlight.Parent then
                    highlight.FillColor = color
                    highlight.OutlineColor = color:Lerp(Color3.new(1, 1, 1), 0.3)
                end
                if roleLabel and roleLabel.Parent then
                    roleLabel.Text = role
                    roleLabel.TextColor3 = color
                end
            end)
        end)
        
        table.insert(espConnections, updateConnection)
    end
    
    -- Если персонаж уже есть
    if player.Character then
        setupESP(player.Character)
    end
    
    -- При респавне
    local charConnection
    charConnection = player.CharacterAdded:Connect(function(character)
        setupESP(character)
    end)
    table.insert(espConnections, charConnection)
end

local function enableESP()
    disableESP() -- Очищаем сначала
    
    -- Для всех текущих игроков
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            createESPForPlayer(player)
        end
    end
    
    -- Для новых игроков
    local newPlayerConnection
    newPlayerConnection = Players.PlayerAdded:Connect(function(player)
        if Settings.ESP_Enabled and player ~= LocalPlayer then
            createESPForPlayer(player)
        end
    end)
    table.insert(espConnections, newPlayerConnection)
end

local function disableESP()
    -- Удаляем все ESP объекты
    for _, data in pairs(espObjects) do
        pcall(function() 
            if data.highlight then data.highlight:Destroy() end
        end)
        pcall(function() 
            if data.billboard then data.billboard:Destroy() end
        end)
    end
    espObjects = {}
    
    -- Отключаем все соединения
    for _, conn in pairs(espConnections) do
        pcall(function() conn:Disconnect() end)
    end
    espConnections = {}
end

-- === INVISIBILITY ===
local function makeInvisible(character)
    if not character then return end
    
    task.wait(0.2) -- Небольшая задержка для загрузки
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Transparency = 0.7
        end
        if part:IsA("Accessory") then
            local handle = part:FindFirstChild("Handle")
            if handle then
                handle.Transparency = 0.7
            end
        end
    end
    
    -- Скрываем имя над головой
    local head = character:FindFirstChild("Head")
    if head then
        for _, child in pairs(head:GetChildren()) do
            if child:IsA("BillboardGui") and child.Name ~= "ESP_Billboard" then
                child.Enabled = false
            end
        end
    end
end

local function makeVisible(character)
    if not character then return end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Transparency = 0
        end
        if part:IsA("Accessory") then
            local handle = part:FindFirstChild("Handle")
            if handle then
                handle.Transparency = 0
            end
        end
    end
    
    local head = character:FindFirstChild("Head")
    if head then
        for _, child in pairs(head:GetChildren()) do
            if child:IsA("BillboardGui") and child.Name ~= "ESP_Billboard" then
                child.Enabled = true
            end
        end
    end
end

local function toggleInvisibility()
    Settings.Invisibility = not Settings.Invisibility
    
    local character = LocalPlayer.Character
    if not character then 
        -- Если персонажа нет, ждём его появления
        local charConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
            if Settings.Invisibility then
                makeInvisible(newChar)
            end
            charConn:Disconnect()
        end)
        return 
    end
    
    if Settings.Invisibility then
        makeInvisible(character)
        -- Отслеживаем респавн
        if invisConnection then
            invisConnection:Disconnect()
        end
        invisConnection = LocalPlayer.CharacterAdded:Connect(function(newChar)
            makeInvisible(newChar)
        end)
    else
        makeVisible(character)
        if invisConnection then
            invisConnection:Disconnect()
            invisConnection = nil
        end
    end
end

-- === UI ДИЗАЙН ===
local function createUI()
    -- Защита от дублирования
    if LocalPlayer.PlayerGui:FindFirstChild("MM2_Hack_Menu") then
        LocalPlayer.PlayerGui.MM2_Hack_Menu:Destroy()
    end
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MM2_Hack_Menu"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = LocalPlayer.PlayerGui
    
    -- Главная кнопка
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Name = "ToggleButton"
    ToggleButton.Size = UDim2.new(0, 200, 0, 45)
    ToggleButton.Position = UDim2.new(0, 20, 0, 20)
    ToggleButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    ToggleButton.BorderSizePixel = 0
    ToggleButton.Text = "🔪  MM2 HACK  🔪"
    ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleButton.Font = Enum.Font.GothamBlack
    ToggleButton.TextSize = 16
    ToggleButton.AutoButtonColor = false
    ToggleButton.Parent = ScreenGui
    
    -- Красная полоска сверху
    local GradientLine = Instance.new("Frame")
    GradientLine.Size = UDim2.new(1, 0, 0, 3)
    GradientLine.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    GradientLine.BorderSizePixel = 0
    GradientLine.Parent = ToggleButton
    
    -- Контейнер для кнопок
    local ButtonsFrame = Instance.new("Frame")
    ButtonsFrame.Name = "ButtonsFrame"
    ButtonsFrame.Size = UDim2.new(0, 200, 0, 0)
    ButtonsFrame.Position = UDim2.new(0, 0, 0, 48)
    ButtonsFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ButtonsFrame.BorderSizePixel = 0
    ButtonsFrame.ClipsDescendants = true
    ButtonsFrame.Visible = false
    ButtonsFrame.Parent = ToggleButton
    
    -- Функция создания кнопки
    local function createButton(name, color, callback)
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, 0, 0, 38)
        button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        button.BorderSizePixel = 0
        button.Text = name
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.Font = Enum.Font.GothamBold
        button.TextSize = 13
        button.AutoButtonColor = false
        button.Parent = ButtonsFrame
        
        -- Полоска слева
        local leftBar = Instance.new("Frame")
        leftBar.Size = UDim2.new(0, 3, 1, 0)
        leftBar.BackgroundColor3 = color
        leftBar.BorderSizePixel = 0
        leftBar.Parent = button
        
        button.MouseEnter:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        end)
        button.MouseLeave:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        end)
        button.MouseButton1Click:Connect(function()
            callback(button)
            button.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
            task.wait(0.1)
            button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        end)
        
        local childCount = #ButtonsFrame:GetChildren()
        ButtonsFrame.Size = UDim2.new(0, 200, 0, childCount * 38)
        return button
    end
    
    -- Кнопка ESP
    local espButton = createButton("👁 ESP Players: OFF", Color3.fromRGB(255, 50, 50), function(btn)
        Settings.ESP_Enabled = not Settings.ESP_Enabled
        if Settings.ESP_Enabled then
            detectRoles()
            enableESP()
            btn.Text = "👁 ESP Players: ON"
            btn.TextColor3 = Color3.fromRGB(0, 255, 0)
        else
            disableESP()
            btn.Text = "👁 ESP Players: OFF"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end)
    
    -- Кнопка Invisibility
    local invisButton = createButton("👻 Invisibility: OFF", Color3.fromRGB(180, 130, 255), function(btn)
        toggleInvisibility()
        if Settings.Invisibility then
            btn.Text = "👻 Invisibility: ON"
            btn.TextColor3 = Color3.fromRGB(0, 255, 0)
        else
            btn.Text = "👻 Invisibility: OFF"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end)
    
    -- Кнопка закрытия
    createButton("❌ Close Menu", Color3.fromRGB(255, 80, 80), function(btn)
        ButtonsFrame.Visible = false
        ToggleButton.Text = "🔪  MM2 HACK  🔪"
    end)
    
    -- Открытие/закрытие меню
    local menuOpen = false
    ToggleButton.MouseButton1Click:Connect(function()
        menuOpen = not menuOpen
        ButtonsFrame.Visible = menuOpen
        if menuOpen then
            ToggleButton.Text = "🔪  MM2 HACK  ▼"
        else
            ToggleButton.Text = "🔪  MM2 HACK  🔪"
        end
    end)
end

-- === ЗАПУСК ===
createUI()

-- Обновление ролей каждую секунду
spawn(function()
    while task.wait(1) do
        if Settings.ESP_Enabled then
            detectRoles()
        end
    end
end)

print("✅ MM2 Script Loaded Successfully!")
print("🔴 Murder - Красный")
print("🔵 Sheriff - Синий")
print("🟢 Innocent - Зелёный")
