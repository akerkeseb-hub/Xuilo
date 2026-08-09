local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Root = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

local NoclipActive = true
local FlySpeed = 40

-- ОТКЛЮЧАЕМ ВСЕ КОЛЛИЗИИ
local function ToggleNoclip(state)
    NoclipActive = state
    Root.CanCollide = not state
    for _, v in pairs(Character:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = not state
        end
    end
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
end

-- ОСНОВНОЙ ЦИКЛ
RunService.Heartbeat:Connect(function()
    if NoclipActive then
        Root.CanCollide = false
        for _, v in pairs(Character:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
end)

-- ТЕЛЕПОРТ ПО ТАПУ (ДВОЙНОЙ КЛИК)
local lastTap = 0
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        local currentTime = tick()
        if currentTime - lastTap < 0.3 and NoclipActive then
            -- телепорт вперед по направлению камеры
            local cam = workspace.CurrentCamera
            local forward = cam.CFrame.LookVector * 15
            Root.CFrame = Root.CFrame + forward
        end
        lastTap = currentTime
    end
end)

-- ВКЛ/ВЫКЛ ПО ДВОЙНОМУ ТАПУ ТРЕМЯ ПАЛЬЦАМИ
local touchCount = 0
UserInputService.TouchStarted:Connect(function(touch)
    touchCount = touchCount + 1
    task.wait(0.1)
    touchCount = touchCount - 1
    if touchCount >= 3 then
        ToggleNoclip(not NoclipActive)
        print("🔘 NOCLIP: " .. tostring(NoclipActive))
    end
end)

-- УПРАВЛЕНИЕ: СВАЙП ВВЕРХ/ВНИЗ ДЛЯ ПОЛЕТА
local gyro = nil
if game:GetService("UserInputService").TouchEnabled then
    gyro = Instance.new("BodyGyro")
    gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    gyro.P = 1e4
    gyro.Parent = Root
    
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Parent = Root
    
    UserInputService.TouchMoved:Connect(function(touch)
        if NoclipActive then
            local cam = workspace.CurrentCamera
            local delta = touch.DeltaPosition
            -- свайп вверх = лететь вверх
            if delta.Y < -10 then
                bv.Velocity = Vector3.new(0, FlySpeed, 0)
            elseif delta.Y > 10 then
                bv.Velocity = Vector3.new(0, -FlySpeed, 0)
            else
                bv.Velocity = Vector3.new(0, 0, 0)
            end
        end
    end)
end

ToggleNoclip(true)
print("✅ NOCLIP MOBILE ЗАГРУЖЕН")
print("📱 Двойной тап = телепорт вперед")
print("👆 Три пальца = вкл/выкл")
print("⬆️⬇️ Свайп = полет вверх/вниз")
