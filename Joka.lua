-- TSUM Beta Phantom Menu v5 - Fixed Mobile Buttons
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local ESP_ENABLED = false
local SHOW_NAMES = true
local SHOW_RARITY = true
local MAX_DISTANCE = 10000

local RARITY_FILTER = {
    Common = true,
    Rare = true,
    Epic = true,
    Legendary = true
}

local ESP_COLORS = {
    Common = Color3.fromRGB(255, 255, 255),
    Rare = Color3.fromRGB(0, 255, 0),
    Epic = Color3.fromRGB(0, 0, 255),
    Legendary = Color3.fromRGB(255, 0, 255)
}

local espDrawings = {}

local function getRarityAndName(item)
    local name = item.Name or "Unknown"
    local lower = string.lower(name)
    if lower:find("legendary") or lower:find("leg") then return "Legendary", name
    elseif lower:find("epic") then return "Epic", name
    elseif lower:find("rare") then return "Rare", name
    else return "Common", name end
end

local function createESP(item)
    if espDrawings[item] then return end
    local text = Drawing.new("Text")
    text.Size = 16
    text.Center = true
    text.Outline = true
    text.OutlineColor = Color3.new(0,0,0)
    text.Visible = false
    espDrawings[item] = text
end

local function updateESP()
    if not ESP_ENABLED then
        for _, v in pairs(espDrawings) do v.Visible = false end
        return
    end

    for _, item in ipairs(Workspace:GetDescendants()) do
        if (item:IsA("Model") or item:IsA("Part")) and not item:FindFirstChild("Humanoid") then
            local root = item:FindFirstChildWhichIsA("BasePart") or item.PrimaryPart
            if root and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (root.Position - player.Character.HumanoidRootPart.Position).Magnitude
                if dist < MAX_DISTANCE then
                    local rarity, itemName = getRarityAndName(item)
                    if not RARITY_FILTER[rarity] then continue end

                    createESP(item)
                    local draw = espDrawings[item]
                    local color = ESP_COLORS[rarity] or Color3.new(1,1,1)

                    local screenPos, onScreen = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2, 0))
                    if onScreen then
                        draw.Position = Vector2.new(screenPos.X, screenPos.Y)
                        draw.Text = (SHOW_RARITY and rarity .. " | " or "") .. itemName
                        draw.Color = color
                        draw.Visible = SHOW_NAMES
                    else
                        draw.Visible = false
                    end
                end
            end
        end
    end
end

-- ==================== МЕНЮ С ИСПРАВЛЕННЫМИ КНОПКАМИ ====================
local menuGui = nil
local function createMenu()
    if menuGui then menuGui:Destroy() end
    
    menuGui = Instance.new("ScreenGui")
    menuGui.Name = "TSUMPhantomMenu"
    menuGui.ResetOnSpawn = false
    menuGui.IgnoreGuiInset = true
    menuGui.DisplayOrder = 999999
    pcall(function() menuGui.Parent = player:WaitForChild("PlayerGui") end)
    pcall(function() if not menuGui.Parent then menuGui.Parent = CoreGui end end)

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 460)
    frame.Position = UDim2.new(0.5, -150, 0.5, -230)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BackgroundTransparency = 0.35
    frame.BorderSizePixel = 0
    frame.Parent = menuGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundTransparency = 1
    title.Text = "TSUM Beta Phantom Menu"
    title.TextColor3 = Color3.new(1,1,1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = frame

    local function addBtn(text, posY, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.9, 0, 0, 48)
        btn.Position = UDim2.new(0.05, 0, 0, posY)
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        btn.BackgroundTransparency = 0.2
        btn.Text = text
        btn.TextColor3 = Color3.new(1,1,1)
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamSemibold
        btn.AutoButtonColor = true
        btn.Active = true
        btn.Selectable = true
        btn.Parent = frame
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = btn

        -- Используем Activated — лучше работает на мобильном Delta
        btn.Activated:Connect(callback)
        return btn
    end

    -- Кнопки
    addBtn("ESP: OFF", 60, function()
        ESP_ENABLED = not ESP_ENABLED
        -- Обновляем текст кнопки (найдём её позже)
        print("ESP:", ESP_ENABLED and "ON" or "OFF")
    end)

    addBtn("Show Names: ON", 118, function()
        SHOW_NAMES = not SHOW_NAMES
        print("Names:", SHOW_NAMES and "ON" or "OFF")
    end)

    addBtn("Show Rarity: ON", 176, function()
        SHOW_RARITY = not SHOW_RARITY
        print("Rarity:", SHOW_RARITY and "ON" or "OFF")
    end)

    -- Rarity Filters
    local y = 240
    for rarity, _ in pairs(RARITY_FILTER) do
        addBtn(rarity .. ": ON", y, function()
            RARITY_FILTER[rarity] = not RARITY_FILTER[rarity]
            print(rarity, RARITY_FILTER[rarity] and "ON" or "OFF")
        end)
        y = y + 58
    end

    print("Menu created with mobile fix!")
end

-- Hotkeys
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.F then
        if menuGui then
            menuGui.Enabled = not menuGui.Enabled
            print("Menu", menuGui.Enabled and "OPEN" or "CLOSED")
        end
    end
end)

createMenu()
print("TSUM Beta Phantom Menu v5 loaded!")
print("Press INSERT or F to open/close")

RunService.RenderStepped:Connect(updateESP)
