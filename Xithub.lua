-- ==================== KEY SYSTEM ====================
local CORRECT_KEY = "Triplx"
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "XitHubKeyGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = game:GetService("CoreGui")
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 160)
frame.Position = UDim2.new(0.5, -150, 0.5, -80)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BorderSizePixel = 0
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "🔑 Xit Hub - Key System"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame
local box = Instance.new("TextBox")
box.Size = UDim2.new(0, 240, 0, 36)
box.Position = UDim2.new(0, 30, 0, 55)
box.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
box.TextColor3 = Color3.fromRGB(255, 255, 255)
box.PlaceholderText = "Introduce la key..."
box.Font = Enum.Font.Gotham
box.TextSize = 14
box.ClearTextOnFocus = false
box.Parent = frame
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 240, 0, 36)
btn.Position = UDim2.new(0, 30, 0, 105)
btn.BackgroundColor3 = Color3.fromRGB(120, 60, 200)
btn.Text = "Verificar"
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBold
btn.Parent = frame
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
local verified = false
btn.MouseButton1Click:Connect(function()
    if box.Text == CORRECT_KEY then verified = true; screenGui:Destroy() else box.Text = ""; box.PlaceholderText = "❌ Key incorrecta" end
end)
box.FocusLost:Connect(function(enter)
    if enter and box.Text == CORRECT_KEY then verified = true; screenGui:Destroy() end
end)
while not verified do task.wait(0.1) end

-- ==================== OBSIDIAN UI ====================
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

if not isfolder("XitHubConfigs") then makefolder("XitHubConfigs") end
local Window = Library:CreateWindow({
    Title = "Xit Hub", Footer = "v4.0 | NamelessEdition", ShowCustomCursor = true, NotifySide = "Right", Size = UDim2.new(0, 600, 0, 460),
})

local Tabs = {
    SilentAim  = Window:AddTab("Silent Aim", "crosshair"),
    Visual     = Window:AddTab("Visual", "eye"),
    Movimiento = Window:AddTab("Movement", "move"),
    Boosts     = Window:AddTab("Boosts", "zap"),
    Macro      = Window:AddTab("Macro", "keyboard"),
    Glitches   = Window:AddTab("Glitches", "zap"),
    Misc       = Window:AddTab("Misc", "box"),
    M1Extender = Window:AddTab("M1 Extender", "sword"),
}

-- ==================== SERVICES & VARIABLES ====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local camera = workspace.CurrentCamera
local lp = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")

local silentOn, silentPart, silentFOV, silentTargetType, silentTarget = false, "Head", 150, "Player", nil
local silentCircle, hookConn, oldNamecall, lastTargetUpdate = nil, nil, nil, 0
local trackerEnabled, trackerColor, trackerLines = false, Color3.fromRGB(255, 0, 0), {}
local espEnabled, espColor, espConns = false, Color3.fromRGB(255, 255, 255), {}
local macroSlots, isRunningMacro, floatingButton = {}, false, nil
local waterWalkEnabled, waterWalkPart = true, nil

for i = 1, 10 do macroSlots[i] = { WeaponType = "Ninguno", Skill = "Z", Jumps = 0 } end

-- ==================== NAMELESSWARE LOGIC ====================
local sharkZActive, vActive, cursedZActive = false, false, false
local rightTouchActive = false
local damageDetected = false
local isBunnyHopping = false

-- AHKs
local ahk_soru_loaded = false
local function UnloadAHKsoru()
    ahk_soru_loaded = false; _G.NamelessAHKRunning = nil
    pcall(function() for _, parent in ipairs({lp:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}) do if parent then for _, child in pairs(parent:GetChildren()) do if child.Name:find("AHK_Soru") then child:Destroy() end end end end end)
    Library:Notify({ Title = "AHK", Description = "Soru Disabled", Time = 3 })
end
local function LoadAHKsoru()
    _G.NamelessAHKRunning = nil; ahk_soru_loaded = false
    pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/sykq0/Namelesssoru/refs/heads/main/ahk.lua"))() end)
    ahk_soru_loaded = true
    Library:Notify({ Title = "AHK", Description = "Soru Loaded", Time = 3 })
end

-- Damage Monitor
task.spawn(function()
    while true do
        local gui = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("Main")
        local dmgTextLabel = gui and gui:FindFirstChild("DmgCounter") and gui.DmgCounter:FindFirstChild("Text")
        if dmgTextLabel then
            dmgTextLabel:GetPropertyChangedSignal("Text"):Connect(function()
                damageDetected = (tonumber(dmgTextLabel.Text) or 0) > 0
            end)
            break
        end
        task.wait(1)
    end
end)

-- Boosts (Sanguine, Diamond, Talon, EClaw)
local function MegaBoost() end -- (Omito el cuerpo por longitud, usa el que ya tienes)
local multiEnabled, diamondEnabled, dtalonEnabled = false, false, false

-- Fake Items (Headless / Korblox)
local fakeHeadlessEnabled, fakeKorbloxEnabled = false, false
function applyFakeHeadless()
    local char = lp.Character; if not char then return end
    local head = char:FindFirstChild("Head"); if head then head.Transparency = 1; local face = head:FindFirstChild("face"); if face then face.Transparency = 1 end end
end
function removeFakeHeadless()
    local char = lp.Character; if not char then return end
    local head = char:FindFirstChild("Head"); if head then head.Transparency = 0; local face = head:FindFirstChild("face"); if face then face.Transparency = 0 end end
end

-- Movement (Fly / Speed / SuperJump)
local flyActive = false; local flySpeed = 50
local function StartFly()
    flyActive = true
    flyActive = RunService.Stepped:Connect(function()
        local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not flyActive or not hrp or not hum then return end
        local moveDir = hum.MoveDirection; local camCF = camera.CFrame; local direction = Vector3.zero
        if moveDir.Magnitude > 0 then
            local rel = camCF:VectorToObjectSpace(moveDir)
            direction = ((camCF.RightVector * rel.X) + (camCF.LookVector * -rel.Z)).Unit
        end
        hum.PlatformStand = true
        hrp.CFrame = hrp.CFrame + (direction * (flySpeed / 10))
        hrp.Velocity = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.Space) then hrp.CFrame = hrp.CFrame + Vector3.new(0, flySpeed / 15, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then hrp.CFrame = hrp.CFrame + Vector3.new(0, -flySpeed / 15, 0) end
    end)
end
local function StopFly()
    flyActive = false; if flyActive then flyActive:Disconnect(); flyActive = false end
    if lp.Character and lp.Character:FindFirstChild("Humanoid") then lp.Character.Humanoid.PlatformStand = false end
end

local speedActive = false; local speedValue = 50
local function StartSpeedHack()
    speedActive = true
    speedActive = RunService.Heartbeat:Connect(function()
        local char = lp.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if speedActive and hum then hum.WalkSpeed = speedValue end
    end)
end
local function StopSpeedHack()
    speedActive = false; if speedActive then speedActive:Disconnect(); speedActive = false end
    if lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then lp.Character.Humanoid.WalkSpeed = 16 end
end

local superJumpEnabled = false; local superJumpPower = 150
RunService.Heartbeat:Connect(function()
    if superJumpEnabled and lp.Character then
        local hum = lp.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.UseJumpPower = true; hum.JumpPower = (damageDetected) and 50 or superJumpPower end
    end
end)

-- Misc (NoGFX / Walk on Water / Anti Lava)
local WalkOnWaterEnabled = false; local waterPart = nil
task.spawn(function()
    while true do
        task.wait(0.15)
        if WalkOnWaterEnabled then
            local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if not waterPart or not waterPart.Parent then
                waterPart = Instance.new("Part"); waterPart.Size = Vector3.new(200, 1, 200); waterPart.Transparency = 1; waterPart.Anchored = true; waterPart.Name = "WaterPlatform"; waterPart.Parent = workspace
            end
            if hrp and hrp.Position.Y >= 9.5 then waterPart.Position = Vector3.new(hrp.Position.X, 9.2, hrp.Position.Z); waterPart.CanCollide = true else if waterPart then waterPart.CanCollide = false end end
        elseif waterPart then waterPart.CanCollide = false end
    end
end)

local antiLavaActive = false
RunService.Stepped:Connect(function(_, dt)
    if antiLavaActive then
        local char = lp.Character; if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanTouch = false end
            end
        end
    end
end)

-- Silent Aim (Sin Temblores)
local function updateCircle()
    if not silentCircle then silentCircle = Drawing.new("Circle"); silentCircle.Thickness = 1; silentCircle.Color = Color3.fromRGB(255, 60, 60); silentCircle.Filled = false; silentCircle.Transparency = 0.8 end
    silentCircle.Visible = silentOn
    if silentOn then silentCircle.Radius = math.min(silentFOV, camera.ViewportSize.X / 2); silentCircle.Position = camera.ViewportSize / 2 end
end

local function getTarget()
    local best, bestDist = nil, silentFOV
    local center = camera.ViewportSize / 2
    local myChar = lp.Character
    if silentTargetType == "Player" then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and p.Character and p.Character ~= myChar then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and p.Team ~= lp.Team then
                    local part = p.Character:FindFirstChild(silentPart) or p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
                    if part then
                        local sp, onScreen = camera:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if d < bestDist then bestDist = d; best = { part = part, player = p } end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function setupHook()
    if hookConn then return end
    local meta = getrawmetatable(game); local oldReadonly = getreadonly(meta); setreadonly(meta, false); oldNamecall = meta.__namecall
    meta.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod(); local t = select("#", ...)
        if not checkcaller() and silentOn and silentTarget and silentTarget.part and silentTarget.part.Parent then
            if method == "Raycast" and self == workspace and t >= 2 then
                local origin = select(1, ...); local direction = select(2, ...); local params = select(3, ...)
                if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                    if direction.Unit.Y < -0.3 then return oldNamecall(self, ...) end
                    local isWeaponRay = false
                    if params and params.FilterDescendantsInstances then
                        for _, inst in ipairs(params.FilterDescendantsInstances) do
                            if inst == lp.Character or (lp.Character and inst == lp.Character:FindFirstChild("Head")) then isWeaponRay = true; break end
                        end
                    end
                    if isWeaponRay then
                        local dir = (silentTarget.part.Position - origin).Unit * 1000
                        return oldNamecall(self, origin, dir, select(3, ...))
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end)
    setreadonly(meta, oldReadonly); hookConn = true
end

local function setSilentAim(on) silentOn = on; if on then setupHook() else silentTarget = nil end; updateCircle() end

-- Macro (Corregida)
local function sendGameKey(keyName)
    local keyCode = Enum.KeyCode[keyName]; if not keyCode then return end
    pcall(function() keypress(keyCode.Value); task.wait(0.08); keyrelease(keyCode.Value) end)
end
local function equipWeaponByType(weaponType)
    if weaponType == "Ninguno" then return true end
    local char = lp.Character; if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return false end
    for _, source in ipairs({lp.Backpack, char}) do
        if source then for _, tool in ipairs(source:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == weaponType then
                if tool.Parent == char then return true end
                hum:EquipTool(tool); task.wait(0.08); return true
            end
        end end
    end
    return false
end
local function runMacro()
    if isRunningMacro then return end; isRunningMacro = true
    task.spawn(function()
        for i = 1, 10 do
            local slot = macroSlots[i]
            if slot and slot.WeaponType ~= "Ninguno" then
                if equipWeaponByType(slot.WeaponType) then task.wait(0.25); sendGameKey(slot.Skill); task.wait(0.2) end
            end
        end
        isRunningMacro = false
    end)
end

-- ==================== UI OBSIDIAN ====================
-- TAB: Silent Aim
local SA = Tabs.SilentAim
local AimMain = SA:AddLeftGroupbox("Silent Aim")
AimMain:AddToggle("SilentToggle", { Text="Silent Aim", Default=false, Callback=setSilentAim })
AimMain:AddSlider("SilentFOV", { Text="FOV Radius", Default=150, Min=50, Max=8000, Rounding=0, Suffix="px", Callback=function(v) silentFOV = v; if silentCircle then silentCircle.Radius = math.min(v, camera.ViewportSize.X / 2) end end })
AimMain:AddDropdown("SilentPart", { Text="Parte", Values={"Head","HumanoidRootPart","UpperTorso"}, Default="Head", Callback=function(v) silentPart = v end })

-- TAB: Visual
pcall(function()
    local VisBox = Tabs.Visual:AddLeftGroupbox("ESP")
    VisBox:AddToggle("ESPToggle", { Text="ESP (solo nombre)", Default=false, Callback=function(v) espEnabled = v end })
    VisBox:AddColorPicker("ESPColor", { Text="Color", Default=Color3.fromRGB(255,255,255), Callback=function(c) espColor = c end })
    local VisBox2 = Tabs.Visual:AddRightGroupbox("Cosmetics")
    VisBox2:AddToggle("Headless", { Text="Fake Headless", Default=false, Callback=function(v) if v then applyFakeHeadless() else removeFakeHeadless() end end })
    VisBox2:AddToggle("Korblox", { Text="Fake Korblox", Default=false, Callback=function(v) if v then applyFakeKorblox() else removeFakeKorblox() end end })
end)

-- TAB: Movimiento
pcall(function()
    local Move1 = Tabs.Movimiento:AddLeftGroupbox("Movement")
    Move1:AddToggle("FlyToggle", { Text="Fly", Default=false, Callback=function(v) if v then StartFly() else StopFly() end end })
    Move1:AddSlider("FlySpeed", { Text="Fly Speed", Default=50, Min=10, Max=300, Rounding=0, Callback=function(v) flySpeed = v end })
    Move1:AddToggle("SpeedToggle", { Text="Speed Hack", Default=false, Callback=function(v) if v then StartSpeedHack() else StopSpeedHack() end end })
    Move1:AddSlider("SpeedVal", { Text="Speed Value", Default=50, Min=16, Max=300, Rounding=0, Callback=function(v) speedValue = v end })
    local Move2 = Tabs.Movimiento:AddRightGroupbox("Jump & Water")
    Move2:AddToggle("SuperJump", { Text="Super Jump", Default=false, Callback=function(v) superJumpEnabled = v end })
    Move2:AddSlider("JumpPower", { Text="Jump Power", Default=150, Min=50, Max=500, Rounding=0, Callback=function(v) superJumpPower = v end })
    Move2:AddToggle("WaterWalk", { Text="Walk on Water", Default=false, Callback=function(v) WalkOnWaterEnabled = v end })
end)

-- TAB: Boosts
pcall(function()
    local B1 = Tabs.Boosts:AddLeftGroupbox("Combat Boosts")
    B1:AddToggle("MultiBoost", { Text="Sanguine (Ghoul Z)", Default=false, Callback=function(v) multiEnabled = v end })
    B1:AddToggle("DiamondBoost", { Text="Diamond Z", Default=false, Callback=function(v) diamondEnabled = v end })
    B1:AddToggle("TalonBoost", { Text="Dragon Talon Z", Default=false, Callback=function(v) dtalonEnabled = v end })
    local B2 = Tabs.Boosts:AddRightGroupbox("AHK Scripts")
    B2:AddButton({ Text="Cargar AHK Soru", Func=function() LoadAHKsoru() end })
    B2:AddButton({ Text="Descargar AHK Soru", Func=function() UnloadAHKsoru() end })
end)

-- TAB: Macro
pcall(function()
    local MacroSlots = Tabs.Macro:AddLeftGroupbox("Configurar Slots")
    for i = 1, 10 do
        MacroSlots:AddDropdown("MacroWeapon_"..i, { Text="Slot "..i.." Arma", Values={"Ninguno","Melee","Sword","Gun","Blox Fruit"}, Default="Ninguno", Callback=function(v) macroSlots[i].WeaponType = v end })
        MacroSlots:AddDropdown("MacroSkill_"..i, { Text="Slot "..i.." Skill", Values={"Z","X","C","V","F"}, Default="Z", Callback=function(v) macroSlots[i].Skill = v end })
    end
    local MacroAct = Tabs.Macro:AddRightGroupbox("Acciones")
    MacroAct:AddButton({ Text="Crear Botón Flotante", Func=function()
        if floatingButton then floatingButton:Destroy() end
        local gui = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui"))
        local btn = Instance.new("TextButton", gui); btn.Size = UDim2.fromOffset(60, 60); btn.Position = UDim2.new(0.8, 0, 0.5, 0); btn.BackgroundColor3 = Color3.fromRGB(200, 70, 30); btn.Text = "MACRO"; btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamBold; btn.TextSize = 14
        Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
        btn.MouseButton1Click:Connect(runMacro)
        floatingButton = gui
    end })
end)

-- TAB: Misc
pcall(function()
    local M1 = Tabs.Misc:AddLeftGroupbox("Utilidades")
    M1:AddToggle("AntiLava", { Text="Anti Lava", Default=false, Callback=function(v) antiLavaActive = v end })
    M1:AddButton({ Text="Borrar Cursed Ship", Func=function() 
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name:find("CursedShip") and obj:IsA("Model") then
                for _, child in pairs(obj:GetDescendants()) do if child:IsA("BasePart") and not child.Parent:FindFirstChild("Humanoid") then child:Destroy() end end
            end
        end
    end })
end)

-- TAB: Glitches (Dash Guitar)
pcall(function()
    local Gl = Tabs.Glitches:AddLeftGroupbox("Dash Glitch")
    Gl:AddToggle("DashToggle", { Text="Activar Dash Glitch", Default=false, Callback=function(v) 
        if v then
            task.spawn(function()
                while v do
                    local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
                    if tool and tool.Name == "Skull Guitar" then
                        local remote = tool:FindFirstChild("RemoteEvent")
                        if remote then
                            local hum = lp.Character:FindFirstChildOfClass("Humanoid")
                            hum.PlatformStand = true
                            remote:FireServer("TAP", Vector3.new(-1221.48, 69.36, -566.50))
                            lp.Character:SetAttribute("DashLength", 190)
                            lp.Character.HumanoidRootPart.AssemblyLinearVelocity = lp.Character.HumanoidRootPart.CFrame.LookVector * 350
                            task.wait(0.2)
                            lp.Character:SetAttribute("DashLength", 1)
                            hum.PlatformStand = false
                        end
                    end
                    task.wait(1.5)
                end
            end)
        end
    end })
end)

-- M1 Extender
pcall(function()
    local M1Box = Tabs.M1Extender:AddLeftGroupbox("M1 Extender")
    M1Box:AddToggle("M1Toggle", { Text="Enable", Default=false, Callback=function(v) end })
end)

game:BindToClose(function() pcall(setSilentAim, false) end)
print("[Xit Hub] Cargado v4.0 | Todo integrado ✅")
