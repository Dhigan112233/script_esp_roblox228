-- =========================================================================
-- MEGA ESP & UTILS SCRIPT (Clean Version for GitHub Loadstring)
-- =========================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP = {
        Enabled = true, ShowBox = true, ShowSkeleton = true, ShowTracer = true, ShowInfo = true,
        BoxColor = Color3.fromRGB(0, 255, 0), SkeletonColor = Color3.fromRGB(255, 255, 255),
        TracerColor = Color3.fromRGB(255, 0, 0), BoxThickness = 1, SkeletonThickness = 1.5, TracerThickness = 1
    },
    Fly = { Enabled = false, Speed = 60, Velocity = nil, Gyro = nil, Connection = nil },
    Noclip = { Enabled = false },
    Freecam = { Enabled = false, Speed = 2, Connection = nil, SavedWalkSpeed = 16, SavedJumpPower = 50, CFrame = nil, Sensitivity = 0.4 }
}

local Bindings = {
    Menu = Enum.KeyCode.RightShift,
    ESP = Enum.KeyCode.RightControl,
    Noclip = Enum.KeyCode.N,
    Fly = Enum.KeyCode.F,
    Freecam = Enum.KeyCode.V
}

local BindButtons = {}
local CurrentBindAction = nil
local espObjects = {}
local tpButtons = {}

-- Вспомогательные UI функции
local function CreateFrame(parent, size, pos, color)
    local frame = Instance.new("Frame")
    frame.Size, frame.Position, frame.BackgroundColor3 = size, pos, color or Color3.fromRGB(25, 25, 30)
    frame.BorderSizePixel = 0; frame.Parent = parent
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 8); corner.Parent = frame
    return frame
end

local function CreateLabel(parent, text, size, pos, color, textSize)
    local label = Instance.new("TextLabel")
    label.Size, label.Position, label.Text = size, pos, text
    label.BackgroundTransparency, label.TextColor3 = 1, color or Color3.fromRGB(255, 255, 255)
    label.Font, label.TextSize, label.TextXAlignment = Enum.Font.Gotham, textSize or 14, Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function CreateButton(parent, text, size, pos, color, textSize)
    local btn = Instance.new("TextButton")
    btn.Size, btn.Position, btn.Text = size, pos, text
    btn.BackgroundColor3, btn.TextColor3 = color or Color3.fromRGB(40, 40, 50), Color3.fromRGB(255, 255, 255)
    btn.Font, btn.TextSize = Enum.Font.Gotham, textSize or 13
    btn.Parent = parent
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 6); corner.Parent = btn
    return btn
end

local function CreateToggle(parent, text, pos, initialState)
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size, toggleBtn.Position = UDim2.new(1, -10, 0, 25), pos
    toggleBtn.BackgroundColor3 = initialState and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
    toggleBtn.Text = text .. ": " .. (initialState and "ВКЛ" or "ВЫКЛ")
    toggleBtn.TextColor3, toggleBtn.Font, toggleBtn.TextSize = Color3.fromRGB(255, 255, 255), Enum.Font.Gotham, 11
    toggleBtn.Parent = parent
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 4); corner.Parent = toggleBtn
    return toggleBtn
end

-- Создание интерфейса
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name, ScreenGui.ResetOnSpawn = "MegaESP_Menu", false
ScreenGui.IgnoreGuiInset, ScreenGui.DisplayOrder = true, 999
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Уведомление
local NotifyFrame = CreateFrame(ScreenGui, UDim2.new(0, 220, 0, 40), UDim2.new(1, -240, 0, 20), Color3.fromRGB(40, 160, 40))
local NotifyText = CreateLabel(NotifyFrame, "Accept Executor!", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(255, 255, 255), 16)
NotifyText.Font, NotifyText.TextXAlignment = Enum.Font.GothamBold, Enum.TextXAlignment.Center
task.delay(3, function()
    TweenService:Create(NotifyFrame, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(NotifyText, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    task.wait(0.5); NotifyFrame:Destroy()
end)

-- Главное меню
local MainFrame = CreateFrame(ScreenGui, UDim2.new(0, 270, 0, 590), UDim2.new(1, -290, 0, 60), Color3.fromRGB(25, 25, 30))
MainFrame.Active, MainFrame.Draggable = true, true

local Title = CreateLabel(MainFrame, "Admin Menu", UDim2.new(1, 0, 0, 40), UDim2.new(0, 10, 0, 0), Color3.fromRGB(255, 255, 255), 16)
Title.Font, Title.TextXAlignment = Enum.Font.GothamBold, Enum.TextXAlignment.Center

local Divider = Instance.new("Frame")
Divider.Size, Divider.Position = UDim2.new(1, -20, 0, 1), UDim2.new(0, 10, 0, 40)
Divider.BackgroundColor3, Divider.BorderSizePixel = Color3.fromRGB(70, 70, 80), 0
Divider.Parent = MainFrame

local ESPBtn = CreateButton(MainFrame, "ESP: ВКЛ", UDim2.new(0.48, 0, 0, 30), UDim2.new(0, 10, 0, 45), Color3.fromRGB(40, 150, 40), 13)
local NoclipBtn = CreateButton(MainFrame, "Noclip: ВЫКЛ", UDim2.new(0.48, 0, 0, 30), UDim2.new(0.52, 0, 0, 45), Color3.fromRGB(150, 40, 40), 13)
local FlyBtn = CreateButton(MainFrame, "Fly: ВЫКЛ", UDim2.new(0.48, 0, 0, 30), UDim2.new(0, 10, 0, 80), Color3.fromRGB(150, 40, 40), 13)
local FreecamBtn = CreateButton(MainFrame, "Freecam: ВЫКЛ", UDim2.new(0.48, 0, 0, 30), UDim2.new(0.52, 0, 0, 80), Color3.fromRGB(150, 40, 40), 13)
local BindBtn = CreateButton(MainFrame, "Настройки биндов", UDim2.new(1, -20, 0, 30), UDim2.new(0, 10, 0, 115), Color3.fromRGB(50, 50, 70), 13)

-- Контекстное меню ESP
local ContextMenu = CreateFrame(MainFrame, UDim2.new(0, 150, 0, 240), UDim2.new(1, 10, 0, 45), Color3.fromRGB(35, 35, 45))
ContextMenu.Visible, ContextMenu.ZIndex, ContextMenu.ClipsDescendants = false, 10, true
local ContextTitle = CreateLabel(ContextMenu, "Настройки ESP", UDim2.new(1, 0, 0, 25), UDim2.new(0, 0, 0, 5), Color3.fromRGB(255, 255, 255), 13)
ContextTitle.Font, ContextTitle.TextXAlignment, ContextTitle.ZIndex = Enum.Font.GothamBold, Enum.TextXAlignment.Center, 11

local BoxToggle = CreateToggle(ContextMenu, "Бокс", UDim2.new(0, 5, 0, 35), Config.ESP.ShowBox)
local SkeletonToggle = CreateToggle(ContextMenu, "Скелет", UDim2.new(0, 5, 0, 65), Config.ESP.ShowSkeleton)
local TracerToggle = CreateToggle(ContextMenu, "Полосы", UDim2.new(0, 5, 0, 95), Config.ESP.ShowTracer)
local InfoToggle = CreateToggle(ContextMenu, "Инфо", UDim2.new(0, 5, 0, 125), Config.ESP.ShowInfo)

CreateLabel(ContextMenu, "Цвет:", UDim2.new(1, 0, 0, 20), UDim2.new(0, 5, 0, 155), Color3.fromRGB(200, 200, 200), 12)
CreateButton(ContextMenu, "", UDim2.new(0, 25, 0, 25), UDim2.new(0, 5, 0, 175), Color3.fromRGB(0, 255, 0))
CreateButton(ContextMenu, "", UDim2.new(0, 25, 0, 25), UDim2.new(0, 35, 0, 175), Color3.fromRGB(255, 0, 0))
CreateButton(ContextMenu, "", UDim2.new(0, 25, 0, 25), UDim2.new(0, 65, 0, 175), Color3.fromRGB(0, 150, 255))
CreateButton(ContextMenu, "", UDim2.new(0, 25, 0, 25), UDim2.new(0, 95, 0, 175), Color3.fromRGB(255, 255, 255))

for _, child in pairs(ContextMenu:GetDescendants()) do
    if child:IsA("GuiObject") then child.ZIndex = 11 end
end

-- Меню биндов
local BindsMenu = CreateFrame(MainFrame, UDim2.new(1, -20, 0, 180), UDim2.new(0, 10, 0, 150), Color3.fromRGB(35, 35, 45))
BindsMenu.Visible, BindsMenu.ZIndex = false, 10

local function CreateBindRow(text, action, yPos)
    CreateLabel(BindsMenu, text, UDim2.new(0.5, 0, 0, 25), UDim2.new(0, 5, 0, yPos), Color3.fromRGB(200, 200, 200), 12)
    local rowBtn = CreateButton(BindsMenu, Bindings[action].Name, UDim2.new(0.4, 0, 0, 25), UDim2.new(0.55, 0, 0, yPos), Color3.fromRGB(60, 60, 80), 12)
    rowBtn.ZIndex = 11
    BindButtons[action] = rowBtn
    rowBtn.MouseButton1Click:Connect(function()
        if CurrentBindAction then
            BindButtons[CurrentBindAction].Text = Bindings[CurrentBindAction].Name
            BindButtons[CurrentBindAction].BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        end
        CurrentBindAction = action
        rowBtn.Text = "Нажми клавишу..."
        rowBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
    end)
end

CreateBindRow("Открыть меню", "Menu", 5)
CreateBindRow("Вкл/Выкл ESP", "ESP", 35)
CreateBindRow("Вкл/Выкл Noclip", "Noclip", 65)
CreateBindRow("Вкл/Выкл Fly", "Fly", 95)
CreateBindRow("Вкл/Выкл Freecam", "Freecam", 125)

local closeBindsBtn = CreateButton(BindsMenu, "Закрыть", UDim2.new(1, -10, 0, 25), UDim2.new(0, 5, 0, 155), Color3.fromRGB(150, 40, 40), 12)
closeBindsBtn.ZIndex = 11
closeBindsBtn.MouseButton1Click:Connect(function() BindsMenu.Visible = false end)

-- Смена неба
CreateLabel(MainFrame, "Смена неба:", UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 155), Color3.fromRGB(200, 200, 200), 13)
local function CreateSkyBtn(text, xPos, yPos, color, clockTime, fogColor)
    local btn = CreateButton(MainFrame, text, UDim2.new(0.48, 0, 0, 25), UDim2.new(xPos, 0, 0, yPos), color, 12)
    btn.MouseButton1Click:Connect(function()
        Lighting.ClockTime, Lighting.FogColor, Lighting.FogEnd = clockTime, fogColor, 1000
    end)
end
CreateSkyBtn("День", 0, 180, Color3.fromRGB(100, 150, 200), 14, Color3.fromRGB(200, 200, 200))
CreateSkyBtn("Закат", 0.52, 180, Color3.fromRGB(200, 100, 50), 18, Color3.fromRGB(150, 50, 50))
CreateSkyBtn("Космос", 0, 210, Color3.fromRGB(50, 50, 100), 0, Color3.fromRGB(10, 10, 20))
CreateSkyBtn("Стандарт", 0.52, 210, Color3.fromRGB(80, 80, 80), 12, Color3.fromRGB(192, 192, 192))

-- Список TP
CreateLabel(MainFrame, "Телепорт к игроку:", UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 245), Color3.fromRGB(200, 200, 200), 13)
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size, ScrollFrame.Position = UDim2.new(1, -20, 0, 280), UDim2.new(0, 10, 0, 270)
ScrollFrame.BackgroundColor3, ScrollFrame.BorderSizePixel, ScrollFrame.ScrollBarThickness = Color3.fromRGB(15, 15, 20), 0, 4
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0); ScrollFrame.Parent = MainFrame
local UIListLayout = Instance.new("UIListLayout"); UIListLayout.Padding = UDim.new(0, 4); UIListLayout.Parent = ScrollFrame

local function UpdateTPList()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and not tpButtons[player] then
            local btn = CreateButton(ScrollFrame, "", UDim2.new(1, -5, 0, 25), UDim2.new(0, 0, 0, 0), Color3.fromRGB(40, 40, 50), 12)
            btn.MouseButton1Click:Connect(function()
                if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                end
            end)
            tpButtons[player] = btn
        end
    end
    for player, btn in pairs(tpButtons) do
        if not player.Parent or player == LocalPlayer then btn:Destroy(); tpButtons[player] = nil end
    end
    for player, btn in pairs(tpButtons) do
        local dist = "??"
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude) .. "m"
        end
        btn.Text = player.Name .. " [" .. dist .. "]"
    end
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, #ScrollFrame:GetChildren() * 29)
end
task.spawn(function() while task.wait(1) do if ScreenGui.Enabled then UpdateTPList() end end end)
UpdateTPList(); Players.PlayerAdded:Connect(UpdateTPList); Players.PlayerRemoving:Connect(function() task.wait(0.5) UpdateTPList() end)

-- Переключатели функций
local function ToggleESP()
    Config.ESP.Enabled = not Config.ESP.Enabled
    ESPBtn.Text = "ESP: " .. (Config.ESP.Enabled and "ВКЛ" or "ВЫКЛ")
    ESPBtn.BackgroundColor3 = Config.ESP.Enabled and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
end

local function ToggleNoclip()
    Config.Noclip.Enabled = not Config.Noclip.Enabled
    NoclipBtn.Text = "Noclip: " .. (Config.Noclip.Enabled and "ВКЛ" or "ВЫКЛ")
    NoclipBtn.BackgroundColor3 = Config.Noclip.Enabled and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
    if not Config.Noclip.Enabled and LocalPlayer.Character then
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = true end
        end
    end
end

local function StopFly()
    Config.Fly.Enabled = false
    FlyBtn.Text = "Fly: ВЫКЛ"; FlyBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
    if Config.Fly.Velocity then Config.Fly.Velocity:Destroy() Config.Fly.Velocity = nil end
    if Config.Fly.Gyro then Config.Fly.Gyro:Destroy() Config.Fly.Gyro = nil end
    if Config.Fly.Connection then Config.Fly.Connection:Disconnect() Config.Fly.Connection = nil end
end

local function StartFly()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    Config.Fly.Enabled = true
    FlyBtn.Text = "Fly: ВКЛ"; FlyBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 40)
    local root = LocalPlayer.Character.HumanoidRootPart
    Config.Fly.Velocity = Instance.new("BodyVelocity"); Config.Fly.Velocity.MaxForce = Vector3.new(1e5, 1e5, 1e5); Config.Fly.Velocity.Velocity = Vector3.zero; Config.Fly.Velocity.Parent = root
    Config.Fly.Gyro = Instance.new("BodyGyro"); Config.Fly.Gyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5); Config.Fly.Gyro.P = 1000; Config.Fly.Gyro.D = 50; Config.Fly.Gyro.Parent = root
    Config.Fly.Connection = RunService.RenderStepped:Connect(function()
        if not LocalPlayer.Character or not root.Parent then return end
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir -= Vector3.new(0, 1, 0) end
        Config.Fly.Velocity.Velocity = moveDir.Magnitude > 0 and moveDir.Unit * Config.Fly.Speed or Vector3.zero
        Config.Fly.Gyro.CFrame = Camera.CFrame
    end)
end

local function ToggleFly() if Config.Fly.Enabled then StopFly() else StartFly() end end

local function ToggleFreecam()
    Config.Freecam.Enabled = not Config.Freecam.Enabled
    FreecamBtn.Text = "Freecam: " .. (Config.Freecam.Enabled and "ВКЛ" or "ВЫКЛ")
    FreecamBtn.BackgroundColor3 = Config.Freecam.Enabled and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if Config.Freecam.Enabled then
        if Config.Fly.Enabled then StopFly() end
        if hum then
            if hum.WalkSpeed > 0 then Config.Freecam.SavedWalkSpeed = hum.WalkSpeed end
            if hum.JumpPower > 0 then Config.Freecam.SavedJumpPower = hum.JumpPower end
            hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 0, 0, 0
        end
        Config.Freecam.CFrame = Camera.CFrame
        UserInputService.MouseIconEnabled = false
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        Camera.CameraType = Enum.CameraType.Scriptable
        
        Config.Freecam.Connection = RunService.RenderStepped:Connect(function(dt)
            if LocalPlayer.Character then
                local currentHum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if currentHum then currentHum.WalkSpeed, currentHum.JumpPower = 0, 0 end
            end
            local speed = Config.Freecam.Speed * (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 3 or 1)
            local moveVec = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec += Config.Freecam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec -= Config.Freecam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec -= Config.Freecam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec += Config.Freecam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec -= Vector3.new(0, 1, 0) end
            if moveVec.Magnitude > 0 then Config.Freecam.CFrame = Config.Freecam.CFrame + (moveVec.Unit * speed * dt * 60) end
            Camera.CFrame = Config.Freecam.CFrame
        end)
    else
        UserInputService.MouseIconEnabled = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        if Config.Freecam.Connection then Config.Freecam.Connection:Disconnect() Config.Freecam.Connection = nil end
        Camera.CameraType = Enum.CameraType.Custom
        if char and char:FindFirstChild("Humanoid") then Camera.CameraSubject = char.Humanoid end
        if hum then
            hum.WalkSpeed = Config.Freecam.SavedWalkSpeed > 0 and Config.Freecam.SavedWalkSpeed or 16
            hum.JumpPower = Config.Freecam.SavedJumpPower > 0 and Config.Freecam.SavedJumpPower or 50
            hum.JumpHeight = 7.2
        end
    end
end

local function ToggleMenu() ScreenGui.Enabled = not ScreenGui.Enabled end

-- ESP Логика
local function CreateESP(player)
    if player == LocalPlayer or not Drawing then return end
    local esp = { box = Drawing.new("Square"), tracer = Drawing.new("Line"), info = Drawing.new("Text"), skeletonLines = {} }
    esp.info.Size, esp.info.Color, esp.info.Center, esp.info.Outline, esp.info.Visible = 14, Color3.fromRGB(255, 255, 255), true, true, false
    for i = 1, 5 do
        local line = Drawing.new("Line"); line.Thickness, line.Color, line.Visible = Config.ESP.SkeletonThickness, Config.ESP.SkeletonColor, false
        table.insert(esp.skeletonLines, line)
    end
    esp.box.Thickness, esp.box.Color, esp.box.Filled, esp.box.Visible = Config.ESP.BoxThickness, Config.ESP.BoxColor, false, false
    esp.tracer.Thickness, esp.tracer.Color, esp.tracer.Visible = Config.ESP.TracerThickness, Config.ESP.TracerColor, false
    espObjects[player] = esp
end

local function RemoveESP(player)
    local esp = espObjects[player]; if not esp then return end
    pcall(function() esp.box:Remove() esp.tracer:Remove() esp.info:Remove() end)
    for _, line in pairs(esp.skeletonLines) do pcall(function() line:Remove() end) end
    espObjects[player] = nil
end

local function GetCharacterPart(char, names) for _, name in ipairs(names) do local part = char:FindFirstChild(name); if part then return part end end return nil end

RunService.RenderStepped:Connect(function()
    for player, esp in pairs(espObjects) do
        if not Config.ESP.Enabled then
            pcall(function() esp.box.Visible=false esp.tracer.Visible=false esp.info.Visible=false for _, l in pairs(esp.skeletonLines) do l.Visible=false end end)
            continue
        end
        local char = player.Character
        if not char then pcall(function() esp.box.Visible=false esp.tracer.Visible=false esp.info.Visible=false for _, l in pairs(esp.skeletonLines) do l.Visible=false end end) continue end
        local root, head = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("Head")
        if not root or not head then pcall(function() esp.box.Visible=false esp.tracer.Visible=false esp.info.Visible=false for _, l in pairs(esp.skeletonLines) do l.Visible=false end end) continue end

        local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)
        local headPos, onScreenHead = Camera:WorldToViewportPoint(head.Position)

        if onScreen and onScreenHead then
            local distance = (Camera.CFrame.Position - root.Position).Magnitude
            local height, width = 0, 0
            if Config.ESP.ShowBox then
                height = math.clamp(Camera.ViewportSize.Y / distance * 2, 20, 200); width = height / 2
                pcall(function() esp.box.Size = Vector2.new(width, height); esp.box.Position = Vector2.new(rootPos.X - width/2, rootPos.Y - height/2); esp.box.Visible = true end)
            else pcall(function() esp.box.Visible = false end) end

            if Config.ESP.ShowTracer then
                pcall(function() esp.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y); esp.tracer.To = Vector2.new(rootPos.X, rootPos.Y); esp.tracer.Visible = true end)
            else pcall(function() esp.tracer.Visible = false end) end

            if Config.ESP.ShowInfo then
                pcall(function() esp.info.Text = player.Name .. " [" .. math.floor(distance) .. "m]"; esp.info.Position = Vector2.new(rootPos.X, rootPos.Y - (height/2) - 20); esp.info.Visible = true end)
            else pcall(function() esp.info.Visible = false end) end

            if Config.ESP.ShowSkeleton then
                local torso, lArm, rArm, lLeg, rLeg = GetCharacterPart(char, {"UpperTorso", "Torso"}), GetCharacterPart(char, {"LeftUpperArm", "Left Arm"}), GetCharacterPart(char, {"RightUpperArm", "Right Arm"}), GetCharacterPart(char, {"LeftUpperLeg", "Left Leg"}), GetCharacterPart(char, {"RightUpperLeg", "Right Leg"})
                if torso and lArm and rArm and lLeg and rLeg then
                    local linesConfig = {
                        {headPos, Camera:WorldToViewportPoint(torso.Position)}, {Camera:WorldToViewportPoint(torso.Position), Camera:WorldToViewportPoint(lArm.Position)}, 
                        {Camera:WorldToViewportPoint(torso.Position), Camera:WorldToViewportPoint(rArm.Position)}, {Camera:WorldToViewportPoint(torso.Position), Camera:WorldToViewportPoint(lLeg.Position)}, 
                        {Camera:WorldToViewportPoint(torso.Position), Camera:WorldToViewportPoint(rLeg.Position)}
                    }
                    for i, config in ipairs(linesConfig) do
                        local p1, p2 = config[1], config[2]
                        if p1.Z > 0 and p2.Z > 0 and esp.skeletonLines[i] then
                            pcall(function() esp.skeletonLines[i].From = Vector2.new(p1.X, p1.Y); esp.skeletonLines[i].To = Vector2.new(p2.X, p2.Y); esp.skeletonLines[i].Visible = true end)
                        else pcall(function() esp.skeletonLines[i].Visible = false end) end
                    end
                else for _, line in pairs(esp.skeletonLines) do pcall(function() line.Visible = false end) end end
            else for _, line in pairs(esp.skeletonLines) do pcall(function() line.Visible = false end) end end
        else pcall(function() esp.box.Visible = false; esp.tracer.Visible = false; esp.info.Visible = false; for _, l in pairs(esp.skeletonLines) do l.Visible = false end end) end
    end
end)
Players.PlayerAdded:Connect(CreateESP); Players.PlayerRemoving:Connect(RemoveESP); for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end

-- Обработчики UI и клавиш
RunService.Stepped:Connect(function()
    if Config.Noclip.Enabled and LocalPlayer.Character then
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if CurrentBindAction then
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            Bindings[CurrentBindAction] = input.KeyCode
            BindButtons[CurrentBindAction].Text = input.KeyCode.Name
            BindButtons[CurrentBindAction].BackgroundColor3 = Color3.fromRGB(60, 60, 80)
            CurrentBindAction = nil
        end
        return
    end
    if input.KeyCode == Bindings.Menu then ToggleMenu() end
    if input.KeyCode == Bindings.ESP then ToggleESP() end
    if input.KeyCode == Bindings.Noclip then ToggleNoclip() end
    if input.KeyCode == Bindings.Fly then ToggleFly() end
    if input.KeyCode == Bindings.Freecam then ToggleFreecam() end
end)

ESPBtn.MouseButton1Click:Connect(ToggleESP)
NoclipBtn.MouseButton1Click:Connect(ToggleNoclip)
FlyBtn.MouseButton1Click:Connect(ToggleFly)
FreecamBtn.MouseButton1Click:Connect(ToggleFreecam)
ESPBtn.MouseButton2Click:Connect(function() ContextMenu.Visible = not ContextMenu.Visible; BindsMenu.Visible = false end)
BindBtn.MouseButton1Click:Connect(function() BindsMenu.Visible = not BindsMenu.Visible; ContextMenu.Visible = false end)

BoxToggle.MouseButton1Click:Connect(function() Config.ESP.ShowBox = not Config.ESP.ShowBox; BoxToggle.Text = "Бокс: " .. (Config.ESP.ShowBox and "ВКЛ" or "ВЫКЛ"); BoxToggle.BackgroundColor3 = Config.ESP.ShowBox and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40) end)
SkeletonToggle.MouseButton1Click:Connect(function() Config.ESP.ShowSkeleton = not Config.ESP.ShowSkeleton; SkeletonToggle.Text = "Скелет: " .. (Config.ESP.ShowSkeleton and "ВКЛ" or "ВЫКЛ"); SkeletonToggle.BackgroundColor3 = Config.ESP.ShowSkeleton and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40) end)
TracerToggle.MouseButton1Click:Connect(function() Config.ESP.ShowTracer = not Config.ESP.ShowTracer; TracerToggle.Text = "Полосы: " .. (Config.ESP.ShowTracer and "ВКЛ" or "ВЫКЛ"); TracerToggle.BackgroundColor3 = Config.ESP.ShowTracer and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40) end)
InfoToggle.MouseButton1Click:Connect(function() Config.ESP.ShowInfo = not Config.ESP.ShowInfo; InfoToggle.Text = "Инфо: " .. (Config.ESP.ShowInfo and "ВКЛ" or "ВЫКЛ"); InfoToggle.BackgroundColor3 = Config.ESP.ShowInfo and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40) end)

local function ChangeColor(color)
    Config.ESP.BoxColor, Config.ESP.SkeletonColor, Config.ESP.TracerColor = color, color, color
    for _, esp in pairs(espObjects) do
        pcall(function() esp.box.Color = color; esp.tracer.Color = color; for _, line in pairs(esp.skeletonLines) do line.Color = color end end)
    end
end
for _, child in ipairs(ContextMenu:GetChildren()) do
    if child:IsA("TextButton") and child.Text == "" then
        child.MouseButton1Click:Connect(function() ChangeColor(child.BackgroundColor3) end)
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    if Config.Fly.Enabled then StopFly() end
    if Config.Freecam.Enabled then ToggleFreecam() end
end)

UserInputService.InputChanged:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if Config.Freecam.Enabled and input.UserInputType == Enum.UserInputType.MouseMovement then
        local x, y, z = Config.Freecam.CFrame:ToOrientation()
        local newX = math.clamp(x - math.rad(input.Delta.Y * Config.Freecam.Sensitivity), -math.rad(89), math.rad(89))
        local newY = y - math.rad(input.Delta.X * Config.Freecam.Sensitivity)
        Config.Freecam.CFrame = CFrame.fromOrientation(newX, newY, 0) + Config.Freecam.CFrame.Position
    end
end)

print("MegaESP загружен по ссылке!")
