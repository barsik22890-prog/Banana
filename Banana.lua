-- KING LEGACY - ТОЛЬКО ЭПИЧЕСКИЕ/ЛЕГЕНДАРНЫЕ ФРУКТЫ + СВЕРТЫВАЕМОЕ МЕНЮ

local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Список эпических и легендарных фруктов
local allowedFruits = {
    -- Легендарные
    "Gura", "Ope", "Pika", "Yami", "Mera", "Zushi", "Goro", "Magu", "Tori",
    "Phoenix", "Dragon", "Soul", "Dark", "Light", "Flame", "Ice", "Rumble",
    "Venom", "Shadow", "Spirit", "Dough", "Buddha", "Gravity", "String", "Law",
    "Whitebeard", "Kaido", "BigMom", "Shanks"
}

-- Перехват удачи и фильтрация
local active = true
local menuVisible = true

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FruitFilterGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Основное меню
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 280, 0, 200)
mainFrame.Position = UDim2.new(0.5, -140, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 1
mainFrame.BorderColor3 = Color3.fromRGB(255, 200, 0)
mainFrame.Parent = screenGui

-- Заголовок с кнопкой закрытия
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
titleBar.BackgroundTransparency = 0.2
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Text = "🍍 FRUIT FILTER x20"
titleText.Size = UDim2.new(1, -40, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.BackgroundTransparency = 1
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

-- Кнопка свернуть/развернуть
local toggleMenuBtn = Instance.new("TextButton")
toggleMenuBtn.Text = "▼"
toggleMenuBtn.Size = UDim2.new(0, 30, 1, 0)
toggleMenuBtn.Position = UDim2.new(1, -35, 0, 0)
toggleMenuBtn.BackgroundTransparency = 1
toggleMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleMenuBtn.TextSize = 18
toggleMenuBtn.Parent = titleBar

-- Контейнер содержимого (для сворачивания)
local contentContainer = Instance.new("Frame")
contentContainer.Size = UDim2.new(1, 0, 1, -30)
contentContainer.Position = UDim2.new(0, 0, 0, 30)
contentContainer.BackgroundTransparency = 1
contentContainer.Parent = mainFrame

-- Статус
local statusLabel = Instance.new("TextLabel")
statusLabel.Text = "✅ Статус: АКТИВЕН (x20 удача)"
statusLabel.Size = UDim2.new(1, -20, 0, 30)
statusLabel.Position = UDim2.new(0, 10, 0, 10)
statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.TextSize = 14
statusLabel.Parent = contentContainer

-- Информация о фильтре
local filterLabel = Instance.new("TextLabel")
filterLabel.Text = "🎯 Только эпические/легендарные"
filterLabel.Size = UDim2.new(1, -20, 0, 25)
filterLabel.Position = UDim2.new(0, 10, 0, 45)
filterLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
filterLabel.BackgroundTransparency = 1
filterLabel.TextSize = 13
filterLabel.Parent = contentContainer

-- Кнопка вкл/выкл
local toggleBtn = Instance.new("TextButton")
toggleBtn.Text = "ВЫКЛЮЧИТЬ"
toggleBtn.Size = UDim2.new(0, 120, 0, 35)
toggleBtn.Position = UDim2.new(0.5, -60, 0, 80)
toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 13
toggleBtn.Parent = contentContainer

-- Функция сворачивания
toggleMenuBtn.MouseButton1Click:Connect(function()
    menuVisible = not menuVisible
    contentContainer.Visible = menuVisible
    toggleMenuBtn.Text = menuVisible and "▼" or "▶"
    mainFrame.Size = menuVisible and UDim2.new(0, 280, 0, 200) or UDim2.new(0, 280, 0, 30)
end)

-- Основная функция фильтрации
local function modifyLuck()
    local oldIndex = hookmetamethod(game, "__index", function(self, key)
        if active and (key == "LuckMultiplier" or key == "FruitChance" or key == "RarityChance") then
            return 20
        end
        return oldIndex(self, key)
    end)
    
    -- Перехват удаленного события
    local rollRemote = ReplicatedStorage:FindFirstChild("RollFruit") or 
                       ReplicatedStorage:FindFirstChild("GetFruit") or
                       ReplicatedStorage:FindFirstChild("FruitGacha")
    
    if rollRemote and rollRemote:IsA("RemoteEvent") then
        local oldFire = rollRemote.FireServer
        rollRemote.FireServer = function(...)
            if not active then return oldFire(rollRemote, ...) end
            local args = {...}
            local fruitName = args[1] or args["FruitName"]
            if fruitName and not table.find(allowedFruits, fruitName) then
                -- Если фрукт не из разрешенного списка, заменяем на случайный из списка
                local newFruit = allowedFruits[math.random(1, #allowedFruits)]
                if type(args) == "table" then
                    if args[1] then args[1] = newFruit end
                    if args["FruitName"] then args["FruitName"] = newFruit end
                end
                return oldFire(rollRemote, unpack(args))
            end
            return oldFire(rollRemote, ...)
        end
    end
end

-- Вкл/выкл скрипта
local function toggleScript()
    active = not active
    if active then
        statusLabel.Text = "✅ Статус: АКТИВЕН (x20 удача)"
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        toggleBtn.Text = "ВЫКЛЮЧИТЬ"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        filterLabel.Text = "🎯 Только эпические/легендарные"
    else
        statusLabel.Text = "❌ Статус: ОТКЛЮЧЕН"
        statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
        toggleBtn.Text = "ВКЛЮЧИТЬ"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        filterLabel.Text = "⏸ Фильтр отключен"
    end
end

toggleBtn.MouseButton1Click:Connect(toggleScript)

-- Запуск
modifyLuck()

-- Уведомление
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "King Legacy Fruit Filter",
    Text = "Активирован! Только эпические/легендарные фрукты + x20 удача",
    Duration = 5
})

print("King Legacy Fruit Filter загружен!")
