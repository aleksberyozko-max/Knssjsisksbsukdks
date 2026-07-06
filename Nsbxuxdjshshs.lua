-- ============================================================
-- GOOD SNIFFER V2 — РАБОЧИЙ (перехват RemoteEvent/RemoteFunction)
-- ============================================================

-- Очистка старых GUI
for _, gui in ipairs(game.Players.LocalPlayer.PlayerGui:GetChildren()) do
    if gui.Name:find("Sniffer") then gui:Destroy() end
end

local player = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local replicatedFirst = game:GetService("ReplicatedFirst")
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")

-- ===== ХРАНИЛИЩЕ =====
local logs = {}
local maxLogs = 100

-- ===== ФУНКЦИЯ ПЕРЕХВАТА =====
local function hookRemote(remote)
    if not remote:IsA("RemoteEvent") and not remote:IsA("RemoteFunction") then return end
    
    local oldFire = remote.FireServer
    remote.FireServer = function(self, ...)
        local args = {...}
        local entry = self.Name .. " | " .. table.concat(args, ", ")
        table.insert(logs, 1, entry)
        if #logs > maxLogs then table.remove(logs) end
        updateUI()
        return oldFire(self, unpack(args))
    end
end

-- ===== СКАНИРОВАНИЕ =====
local function scan(container)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
            hookRemote(child)
        end
        if child:IsA("Folder") or child:IsA("Model") then
            scan(child)
        end
    end
end

scan(replicatedStorage)
scan(replicatedFirst)
scan(workspace)

print("[SNIFFER] Запущен. Соверши действие в игре.")

-- ===== ИНТЕРФЕЙС =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SnifferGUI"
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local w, h = 150, 200

local main = Instance.new("Frame")
main.Size = UDim2.new(0, w, 0, h)
main.Position = UDim2.new(0.5, -w/2, 0.5, -h/2)
main.BackgroundColor3 = Color3.fromRGB(10, 0, 25)
main.BackgroundTransparency = 0.05
main.BorderSizePixel = 0
main.Parent = screenGui

local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 10) corner.Parent = main

local border = Instance.new("Frame")
border.Size = UDim2.new(1, 2, 1, 2)
border.Position = UDim2.new(0, -1, 0, -1)
border.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
border.BackgroundTransparency = 0.5
border.BorderSizePixel = 0
border.Parent = main
local bcorner = Instance.new("UICorner") bcorner.CornerRadius = UDim.new(0, 10) bcorner.Parent = border

-- Заголовок
local title = Instance.new("Frame")
title.Size = UDim2.new(1, 0, 0, 25)
title.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
title.BackgroundTransparency = 0.2
title.Parent = main
local tcorner = Instance.new("UICorner") tcorner.CornerRadius = UDim.new(0, 10) tcorner.Parent = title

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -50, 1, 0)
titleText.Position = UDim2.new(0, 5, 0, 0)
titleText.Text = "🔍 SNIFFER"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.TextScaled = true
titleText.BackgroundTransparency = 1
titleText.Font = Enum.Font.GothamBold
titleText.Parent = title

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(0, 20, 0, 20)
clearBtn.Position = UDim2.new(1, -25, 0, 2)
clearBtn.Text = "✕"
clearBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
clearBtn.TextScaled = true
clearBtn.BackgroundColor3 = Color3.fromRGB(80, 0, 0)
clearBtn.BackgroundTransparency = 0.5
clearBtn.Parent = title
local ccorner = Instance.new("UICorner") ccorner.CornerRadius = UDim.new(1, 0) ccorner.Parent = clearBtn

-- Список
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -4, 1, -30)
list.Position = UDim2.new(0, 2, 0, 28)
list.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
list.BackgroundTransparency = 0.3
list.Parent = main
local lcorner = Instance.new("UICorner") lcorner.CornerRadius = UDim.new(0, 6) lcorner.Parent = list
list.CanvasSize = UDim2.new(0, 0, 0, 10)

-- ===== UI ОБНОВЛЕНИЕ =====
local labels = {}

function updateUI()
    for _, lbl in ipairs(labels) do lbl:Destroy() end
    labels = {}

    if #logs == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 20)
        empty.Position = UDim2.new(0, 0, 0, 5)
        empty.Text = "⏳ Ожидание..."
        empty.TextColor3 = Color3.fromRGB(150, 150, 200)
        empty.TextScaled = true
        empty.BackgroundTransparency = 1
        empty.Parent = list
        table.insert(labels, empty)
        return
    end

    local y = 2
    local h = 16

    for _, text in ipairs(logs) do
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -4, 0, h)
        lbl.Position = UDim2.new(0, 2, 0, y)
        lbl.Text = text
        lbl.TextColor3 = Color3.fromRGB(200, 200, 255)
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.BackgroundColor3 = Color3.fromRGB(20, 0, 40)
        lbl.BackgroundTransparency = 0.4
        lbl.Parent = list
        local lcorner2 = Instance.new("UICorner") lcorner2.CornerRadius = UDim.new(0, 4) lcorner2.Parent = lbl
        table.insert(labels, lbl)
        y = y + h + 2
    end

    list.CanvasSize = UDim2.new(0, 0, 0, y + 10)
    list.CanvasPosition = Vector2.new(0, 0)
end

updateUI()

clearBtn.MouseButton1Click:Connect(function()
    logs = {}
    updateUI()
end)

-- ===== ПЕРЕМЕЩЕНИЕ =====
local dragging = false
local startPos = Vector2.new(0,0)
local framePos = Vector2.new(0,0)

title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        if not clearBtn:IsHovering() then
            dragging = true
            startPos = Vector2.new(i.Position.X, i.Position.Y)
            framePos = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)
        end
    end
end)

title.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
        local delta = Vector2.new(i.Position.X, i.Position.Y) - startPos
        main.Position = UDim2.new(0, framePos.X + delta.X, 0, framePos.Y + delta.Y)
    end
end)

title.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- ===== ПОЛЗУНОК РАЗМЕРА =====
local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(0, 60, 0, 4)
sliderTrack.Position = UDim2.new(0.5, -30, 1, -8)
sliderTrack.BackgroundColor3 = Color3.fromRGB(50, 0, 80)
sliderTrack.Parent = main
local stcorner = Instance.new("UICorner") stcorner.CornerRadius = UDim.new(0, 2) stcorner.Parent = sliderTrack

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
sliderFill.Parent = sliderTrack
local sfcorner = Instance.new("UICorner") sfcorner.CornerRadius = UDim.new(0, 2) sfcorner.Parent = sliderFill

local sliderKnob = Instance.new("TextButton")
sliderKnob.Size = UDim2.new(0, 10, 0, 14)
sliderKnob.Position = UDim2.new(0.5, -5, 0, -5)
sliderKnob.Text = ""
sliderKnob.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
sliderKnob.Parent = sliderTrack
local skcorner = Instance.new("UICorner") skcorner.CornerRadius = UDim.new(1, 0) skcorner.Parent = sliderKnob

local sizeText = Instance.new("TextLabel")
sizeText.Size = UDim2.new(0, 25, 0, 12)
sizeText.Position = UDim2.new(1, -30, 1, -12)
sizeText.Text = "150"
sizeText.TextColor3 = Color3.fromRGB(200, 200, 255)
sizeText.TextScaled = true
sizeText.BackgroundTransparency = 1
sizeText.Parent = main

local isSliding = false

sliderKnob.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        isSliding = true
    end
end)

sliderKnob.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        isSliding = false
    end
end)

userInput.InputChanged:Connect(function(i)
    if isSliding and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
        local trackPos = sliderTrack.AbsolutePosition.X
        local trackSize = sliderTrack.AbsoluteSize.X
        local mousePos = i.Position.X
        local percent = math.clamp((mousePos - trackPos) / trackSize, 0, 1)
        local newSize = math.floor(100 + percent * 200)
        w = newSize
        h = math.floor(newSize * 1.3)
        main.Size = UDim2.new(0, w, 0, h)
        main.Position = UDim2.new(0.5, -w/2, 0.5, -h/2)
        sliderFill.Size = UDim2.new(percent, 0, 1, 0)
        sliderKnob.Position = UDim2.new(percent, -5, 0, -5)
        sizeText.Text = tostring(newSize)
    end
end)

print("[SNIFFER] ✅ Готов. Окно 150px. Соверши действие.")
