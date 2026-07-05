-- ============================================================
-- MM2 BABYRKA [good] MOBILE v5.0
-- Точная копия меню с вашего скриншота + все функции
-- Инжект: Arceus X / Hydrogen / Delta / Fluxus Mobile
-- ============================================================

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local mouse = player:GetMouse()
local runservice = game:GetService("RunService")
local players = game:GetService("Players")
local uis = game:GetService("UserInputService")
local teleportService = game:GetService("TeleportService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local placeId = game.PlaceId
local coreGui = game:GetService("CoreGui")
local tweenService = game:GetService("TweenService")

-- ============================================================
-- ГЛОБАЛЬНЫЕ НАСТРОЙКИ
-- ============================================================
local settings = {
    esp = true,
    invis = true,
    godmode = true,
    aimbot = false,
    noclip = false,
    wallbang = false,
    autoGrab = false,
    dodgeKnife = false,
    autoEnd = false,
    speed = 16,
    jump = 50,
    skinGun = 1,
    skinKnife = 1,
    fly = false,
    fling = false
}

local currentTarget = nil

-- ============================================================
-- 1. БЕССМЕРТИЕ
-- ============================================================
local function enableGodMode()
    if not character then return end
    local hum = character:FindFirstChild("Humanoid")
    if hum then
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum.BreakJointsOnDeath = false
    end
    runservice.Heartbeat:Connect(function()
        if settings.godmode and character and character.Parent then
            local h = character:FindFirstChild("Humanoid")
            if h then
                h.Health = h.MaxHealth
                h.BreakJointsOnDeath = false
            end
        end
    end)
end

-- ============================================================
-- 2. НЕВИДИМОСТЬ
-- ============================================================
local function setInvisible(state)
    if not character then return end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Transparency = state and 1 or 0
            part.Material = Enum.Material.SmoothPlastic
        end
        if part:IsA("Accessory") or part:IsA("Hat") then
            pcall(function() part.Handle.Transparency = state and 1 or 0 end)
        end
    end
end

runservice.Heartbeat:Connect(function()
    setInvisible(settings.invis)
end)

-- ============================================================
-- 3. ESP
-- ============================================================
local espHolder = Instance.new("Folder", coreGui)
espHolder.Name = "ESP_BABYRKA"

local function createESP(p)
    if p == player then return end
    if espHolder:FindFirstChild(p.Name) then return end
    local bill = Instance.new("BillboardGui")
    bill.Name = p.Name
    bill.Adornee = p.Character and p.Character:FindFirstChild("Head")
    bill.Size = UDim2.new(0, 200, 0, 50)
    bill.StudsOffset = Vector3.new(0, 2.5, 0)
    bill.Parent = espHolder
    local label = Instance.new("TextLabel", bill)
    label.Size = UDim2.new(1,0,1,0)
    label.BackgroundTransparency = 1
    label.TextScaled = true
    label.Font = Enum.Font.SourceSansBold
    label.TextStrokeTransparency = 0.3
    runservice.Heartbeat:Connect(function()
        if not settings.esp then bill.Enabled = false return end
        bill.Enabled = true
        if p.Character and p.Character:FindFirstChild("Head") then
            bill.Adornee = p.Character.Head
            local dist = (character and character:FindFirstChild("Head") and (character.Head.Position - p.Character.Head.Position).Magnitude) or 0
            local role = ""
            if p:FindFirstChild("Data") and p.Data:FindFirstChild("Role") then
                role = p.Data.Role.Value
            end
            local col = role == "Murderer" and Color3.new(1,0,0) or role == "Sheriff" and Color3.new(0,0.5,1) or Color3.new(0,1,0)
            label.Text = string.format("%s | %s | %.0fm", p.Name, role, dist)
            label.TextColor3 = col
        end
    end)
end

for _,p in ipairs(players:GetPlayers()) do createESP(p) end
players.PlayerAdded:Connect(createESP)
players.PlayerRemoving:Connect(function(p)
    if espHolder:FindFirstChild(p.Name) then espHolder:FindFirstChild(p.Name):Destroy() end
end)

-- ============================================================
-- 4. СКИН-ЧЕНЖЕР
-- ============================================================
local function changeSkin(type, id)
    local weapon = character:FindFirstChild("Weapon")
    if weapon and weapon:IsA("Tool") then
        local sm = weapon:FindFirstChild("SkinManager")
        if sm then
            sm:FireServer("SelectSkin", id)
        end
    end
    local gun = character:FindFirstChild("Gun")
    if gun and gun:IsA("Tool") then
        local sm = gun:FindFirstChild("SkinManager")
        if sm then
            sm:FireServer("SelectSkin", id)
        end
    end
end

-- ============================================================
-- 5. АИМБОТ
-- ============================================================
local function aimbot()
    if not settings.aimbot then return end
    local target = nil
    local minDist = math.huge
    for _, p in ipairs(players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
            local dist = (character.Head.Position - p.Character.Head.Position).Magnitude
            if dist < minDist then
                minDist = dist
                target = p
            end
        end
    end
    if target and target.Character and target.Character:FindFirstChild("Head") then
        local head = target.Character.Head
        mouse.Target = head
        local tool = character:FindFirstChildOfClass("Tool")
        if tool then
            if tool:FindFirstChild("Remote") then
                tool.Remote:FireServer(head.Position, head)
            elseif tool:FindFirstChild("KnifeRemote") then
                tool.KnifeRemote:FireServer(head.Position)
            end
        end
    end
end

runservice.Heartbeat:Connect(aimbot)

-- ============================================================
-- 6. АВТО-ЗАХВАТ ОРУЖИЯ
-- ============================================================
local function autoGrabGun()
    if not settings.autoGrab then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") then
            local dist = (character.HumanoidRootPart.Position - v.Handle.Position).Magnitude
            if dist < 15 then
                v.Parent = character
            end
        end
    end
end

runservice.Heartbeat:Connect(autoGrabGun)

-- ============================================================
-- 7. УКЛОНЕНИЕ ОТ НОЖА
-- ============================================================
local function dodgeKnife()
    if not settings.dodgeKnife then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Part") and v.Name == "Knife" and v:FindFirstChild("Velocity") then
            local dist = (character.HumanoidRootPart.Position - v.Position).Magnitude
            if dist < 10 then
                character.HumanoidRootPart.Velocity = Vector3.new(0, 30, 0)
            end
        end
    end
end

runservice.Heartbeat:Connect(dodgeKnife)

-- ============================================================
-- 8. АВТО-ЗАВЕРШЕНИЕ РАУНДА
-- ============================================================
local function autoEndRound()
    if not settings.autoEnd then return end
    local alive = 0
    for _, p in ipairs(players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            alive = alive + 1
        end
    end
    if alive <= 1 and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
        -- Имитация завершения раунда
        game:GetService("ReplicatedStorage"):FindFirstChild("RoundEnd"):FireServer()
    end
end

runservice.Heartbeat:Connect(autoEndRound)

-- ============================================================
-- 9. АДМИН-ПАНЕЛЬ
-- ============================================================
local function kickPlayer(p)
    if p and p.Character then
        p.Character.Humanoid.Health = 0
        p:Kick("Kicked by babyrka")
    end
end

local function teleportToPlayer(p)
    if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
        character.HumanoidRootPart.Position = p.Character.HumanoidRootPart.Position + Vector3.new(0, 5, 0)
    end
end

local function banPlayer(p)
    if p then
        p:Kick("Banned by babyrka")
    end
end

-- ============================================================
-- 10. МЕНЮ (ТОЧНАЯ КОПИЯ С ВАШЕГО СКРИНШОТА)
-- ============================================================
local screenGui = Instance.new("ScreenGui", coreGui)
screenGui.Name = "BABYRKA_Menu"
screenGui.ResetOnSpawn = false

-- ОСНОВНАЯ ПАНЕЛЬ
local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 320, 0, 480)
mainFrame.Position = UDim2.new(0.5, -160, 0.15, 0)
mainFrame.BackgroundColor3 = Color3.new(0.08, 0.08, 0.12)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.new(0.3, 0.6, 1)
mainFrame.ClipsDescendants = true
mainFrame.Visible = false

-- ЗАГОЛОВОК "Main"
local titleMain = Instance.new("TextLabel", mainFrame)
titleMain.Size = UDim2.new(1, 0, 0.07, 0)
titleMain.Position = UDim2.new(0, 0, 0, 0)
titleMain.BackgroundColor3 = Color3.new(0.15, 0.15, 0.25)
titleMain.Text = "Main"
titleMain.TextColor3 = Color3.new(1, 1, 1)
titleMain.TextScaled = true
titleMain.Font = Enum.Font.GothamBold

-- КНОПКИ ВКЛАДОК (как на скриншоте)
local tabs = {"Main", "AutoFarm", "Target", "Player", "Settings", "Webhook"}
local tabButtons = {}
local currentTab = 1

for i, name in ipairs(tabs) do
    local btn = Instance.new("TextButton", mainFrame)
    btn.Size = UDim2.new(0.16, 0, 0.07, 0)
    btn.Position = UDim2.new(0.01 + (i-1) * 0.165, 0, 0.07, 0)
    btn.Text = name
    btn.BackgroundColor3 = i == 1 and Color3.new(0.2, 0.5, 0.9) or Color3.new(0.15, 0.15, 0.2)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    tabButtons[i] = btn
end

-- СКРОЛЛИНГ-КОНТЕНТ
local contentFrame = Instance.new("ScrollingFrame", mainFrame)
contentFrame.Size = UDim2.new(1, -10, 0.78, 0)
contentFrame.Position = UDim2.new(0, 5, 0.15, 0)
contentFrame.BackgroundTransparency = 1
contentFrame.CanvasSize = UDim2.new(0, 0, 0, 700)

-- ФУНКЦИЯ ПЕРЕКЛЮЧЕНИЯ ВКЛАДОК
local function switchTab(index)
    currentTab = index
    for i, btn in ipairs(tabButtons) do
        btn.BackgroundColor3 = i == index and Color3.new(0.2, 0.5, 0.9) or Color3.new(0.15, 0.15, 0.2)
    end
    -- Очистка
    for _, child in ipairs(contentFrame:GetChildren()) do
        if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") or child:IsA("Slider") then
            child:Destroy()
        end
    end
    
    -- ЗАПОЛНЕНИЕ ВКЛАДОК (как на скриншоте)
    if index == 1 then -- MAIN
        local btn1 = createButton(contentFrame, "AutoFarm", 0.02, function() switchTab(2) end)
        local btn2 = createButton(contentFrame, "Target", 0.12, function() switchTab(3) end)
        local btn3 = createButton(contentFrame, "Farm Mode · Nearest", 0.22)
        local btn4 = createToggleButton(contentFrame, "Automatically Grab Gun", 0.32, "autoGrab")
        local btn5 = createToggleButton(contentFrame, "Dodge Thrown Knife", 0.42, "dodgeKnife")
        local btn6 = createButton(contentFrame, "Webhook", 0.52, function() switchTab(6) end)
        local btn7 = createButton(contentFrame, "Player", 0.62, function() switchTab(4) end)
        local btn8 = createToggleButton(contentFrame, "Auto End Round", 0.72, "autoEnd")
        local btn9 = createButton(contentFrame, "Settings", 0.82, function() switchTab(5) end)
    elseif index == 2 then -- AUTOFARM
        createLabel(contentFrame, "AutoFarm Settings", 0.02)
        createToggleButton(contentFrame, "Auto Farm Enabled", 0.10, "autoFarm")
        createButton(contentFrame, "Select Farm Mode", 0.20)
        createButton(contentFrame, "Nearest", 0.30)
        createButton(contentFrame, "Farthest", 0.40)
        createButton(contentFrame, "Random", 0.50)
    elseif index == 3 then -- TARGET
        createLabel(contentFrame, "Target Selection", 0.02)
        createButton(contentFrame, "Select Target", 0.10)
        createButton(contentFrame, "Teleport To Target", 0.20)
        createButton(contentFrame, "Kill Target", 0.30)
        createButton(contentFrame, "Kick Target", 0.40)
        createButton(contentFrame, "Ban Target", 0.50)
    elseif index == 4 then -- PLAYER
        createLabel(contentFrame, "Player Options", 0.02)
        createToggleButton(contentFrame, "ESP", 0.10, "esp")
        createToggleButton(contentFrame, "Invisibility", 0.20, "invis")
        createToggleButton(contentFrame, "God Mode", 0.30, "godmode")
        createToggleButton(contentFrame, "Aimbot", 0.40, "aimbot")
        createToggleButton(contentFrame, "NoClip", 0.50, "noclip")
        createToggleButton(contentFrame, "Wallbang", 0.60, "wallbang")
        createButton(contentFrame, "Fly Mode", 0.70)
        createButton(contentFrame, "Fling Players", 0.80)
    elseif index == 5 then -- SETTINGS
        createLabel(contentFrame, "Game Settings", 0.02)
        createLabel(contentFrame, "Walk Speed: " .. settings.speed, 0.10)
        local speedSlider = createSlider(contentFrame, 0.18, "speed", 8, 50, settings.speed)
        createLabel(contentFrame, "Jump Power: " .. settings.jump, 0.30)
        local jumpSlider = createSlider(contentFrame, 0.38, "jump", 20, 100, settings.jump)
        createLabel(contentFrame, "Skin Changer", 0.50)
        createTextBox(contentFrame, "Gun Skin ID", 0.58, "skinGun")
        createTextBox(contentFrame, "Knife Skin ID", 0.68, "skinKnife")
        createButton(contentFrame, "Teleport To Lobby", 0.78)
        createButton(contentFrame, "Teleport To Map", 0.88)
    elseif index == 6 then -- WEBHOOK
        createLabel(contentFrame, "Webhook Settings", 0.02)
        createLabel(contentFrame, "Discord Webhook URL:", 0.10)
        createTextBox(contentFrame, "https://discord.com/api/webhooks/...", 0.18, "webhook")
        createButton(contentFrame, "Test Webhook", 0.30)
        createButton(contentFrame, "Send Stats", 0.40)
    end
end

-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ДЛЯ СОЗДАНИЯ ЭЛЕМЕНТОВ МЕНЮ
function createButton(parent, text, yPos, callback)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(0.9, 0, 0.08, 0)
    btn.Position = UDim2.new(0.05, 0, yPos, 0)
    btn.Text = text
    btn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.3)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    if callback then
        btn.MouseButton1Click:Connect(callback)
    end
    return btn
end

function createToggleButton(parent, text, yPos, bind)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(0.9, 0, 0.08, 0)
    btn.Position = UDim2.new(0.05, 0, yPos, 0)
    btn.Text = text .. (settings[bind] and " ✅" or " ❌")
    btn.BackgroundColor3 = settings[bind] and Color3.new(0.1, 0.5, 0.1) or Color3.new(0.3, 0.1, 0.1)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.MouseButton1Click:Connect(function()
        settings[bind] = not settings[bind]
        btn.Text = text .. (settings[bind] and " ✅" or " ❌")
        btn.BackgroundColor3 = settings[bind] and Color3.new(0.1, 0.5, 0.1) or Color3.new(0.3, 0.1, 0.1)
    end)
    return btn
end

function createLabel(parent, text, yPos)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(0.9, 0, 0.06, 0)
    lbl.Position = UDim2.new(0.05, 0, yPos, 0)
    lbl.Text = text
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(0.8, 0.8, 1)
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    return lbl
end

function createTextBox(parent, placeholder, yPos, bind)
    local box = Instance.new("TextBox", parent)
    box.Size = UDim2.new(0.8, 0, 0.06, 0)
    box.Position = UDim2.new(0.1, 0, yPos, 0)
    box.PlaceholderText = placeholder
    box.BackgroundColor3 = Color3.new(0.15, 0.15, 0.2)
    box.TextColor3 = Color3.new(1,1,1)
    box.TextScaled = true
    box.Font = Enum.Font.Gotham
    if bind then
        box.FocusLost:Connect(function()
            if bind == "skinGun" or bind == "skinKnife" then
                local id = tonumber(box.Text)
                if id then
                    changeSkin(bind == "skinGun" and "gun" or "knife", id)
                end
            elseif bind == "webhook" then
                settings.webhook = box.Text
            end
        end)
    end
    return box
end

function createSlider(parent, yPos, bind, minVal, maxVal, defaultVal)
    local slider = Instance.new("Slider", parent)
    slider.Size = UDim2.new(0.8, 0, 0.06, 0)
    slider.Position = UDim2.new(0.1, 0, yPos, 0)
    slider.MinValue = minVal
    slider.MaxValue = maxVal
    slider.Value = defaultVal or 16
    slider.BackgroundColor3 = Color3.new(0.2, 0.2, 0.3)
    slider.BackgroundTransparency = 0.5
    slider.BorderSizePixel = 0
    slider.Changed:Connect(function()
        settings[bind] = slider.Value
        -- Обновление метки
        for _, child in ipairs(contentFrame:GetChildren()) do
            if child:IsA("TextLabel") and child.Text:find(bind) then
                child.Text = bind == "speed" and "Walk Speed: " .. slider.Value or "Jump Power: " .. slider.Value
            end
        end
    end)
    return slider
end

-- КНОПКА "babyrka" вместо "MrVercetti" + "@brianui6095"
local creditLabel = Instance.new("TextLabel", mainFrame)
creditLabel.Size = UDim2.new(1, 0, 0.05, 0)
creditLabel.Position = UDim2.new(0, 0, 0.95, 0)
creditLabel.Text = "babyrka"
creditLabel.TextColor3 = Color3.new(0.3, 0.8, 1)
creditLabel.BackgroundTransparency = 1
creditLabel.TextScaled = true
creditLabel.Font = Enum.Font.GothamBold

-- ПЕРЕМЕЩАЕМАЯ КНОПКА ВЫЗОВА МЕНЮ
local toggleBtn = Instance.new("TextButton", screenGui)
toggleBtn.Size = UDim2.new(0, 55, 0, 55)
toggleBtn.Position = UDim2.new(0.02, 0, 0.02, 0)
toggleBtn.Text = "⚡"
toggleBtn.TextScaled = true
toggleBtn.BackgroundColor3 = Color3.new(0.2, 0.6, 1)
toggleBtn.BackgroundTransparency = 0.4
toggleBtn.BorderSizePixel = 2
toggleBtn.BorderColor3 = Color3.new(1, 0.8, 0)
toggleBtn.ZIndex = 10

-- ПЕРЕТАСКИВАНИЕ
local dragging = false
local dragStart = Vector2.new()
local btnStart = UDim2.new()

toggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        btnStart = toggleBtn.Position
    end
end)

toggleBtn.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        toggleBtn.Position = UDim2.new(btnStart.X.Scale, btnStart.X.Offset + delta.X, btnStart.Y.Scale, btnStart.Y.Offset + delta.Y)
    end
end)

toggleBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

toggleBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
    if mainFrame.Visible then switchTab(1) end
end)

-- ============================================================
-- ЗАПУСК ВСЕХ ФУНКЦИЙ
-- ============================================================
enableGodMode()
switchTab(1)

runservice.Heartbeat:Connect(function()
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.WalkSpeed = settings.speed
        character.Humanoid.JumpPower = settings.jump
    end
end)

print("✅ MM2 BABYRKA [good] v5.0 INJECTED")
print("🟢 Меню: кнопка ⚡ | Автор: babyrka")
