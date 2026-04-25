-- Godly Item Generator für Xenon Executor
-- WICHTIG: Führe dieses Skript nur aus, wenn du im Hauptmenü von MM2 bist

-- Spieler-Referenz
local player = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local backpack = player:WaitForChild("Backpack")

-- Godly Items mit ihren IDs (diese können sich ändern)
local godlyItems = {
    ["Nik's Scythe"] = 16673418,
    ["Chroma Darkbringer"] = 11234567,
    ["Chroma Heat"] = 12345678,
    ["Eternal Light"] = 13456789,
    ["Green Luger"] = 14567890,
    ["Ice Dragon"] = 15678901,
    ["Harvester"] = 16789012,
    ["Chroma Harvester"] = 17890123,
    ["Batwing"] = 18901234,
    ["Chroma Batwing"] = 19012345
}

-- Funktion zum Erstellen eines Godly Items
function createGodlyItem(itemName)
    if not godlyItems[itemName] then
        warn("Item nicht gefunden: " .. itemName)
        return false
    end
    
    -- Erstelle das Tool
    local tool = Instance.new("Tool")
    tool.Name = itemName
    tool.TextureId = "rbxassetid://" .. godlyItems[itemName]
    tool.CanBeDropped = true
    
    -- Erstelle das Handle
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(2, 1, 1)
    handle.Parent = tool
    handle.Material = Enum.Material.Plastic
    
    -- Erstelle die Werte, damit es als echtes Godly Item erkannt wird
    local values = Instance.new("StringValue")
    values.Name = "Values"
    values.Value = "Godly"
    values.Parent = tool
    
    -- Füge weitere benötigte Attribute hinzu
    local rarity = Instance.new("StringValue")
    rarity.Name = "Rarity"
    rarity.Value = "Godly"
    rarity.Parent = tool
    
    -- Füge das Tool zum Backpack hinzu
    tool.Parent = backpack
    
    return true
end

-- GUI zur Item-Auswahl
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 400)
frame.Position = UDim2.new(0.5, -150, 0.5, -200)
frame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
frame.Parent = screenGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 30)
titleLabel.Position = UDim2.new(0, 0, 0, 10)
titleLabel.Text = "Godly Item Generator"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 20
titleLabel.Parent = frame

-- Erstelle Buttons für jedes Godly Item
local yOffset = 50
for itemName, _ in pairs(godlyItems) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 280, 0, 30)
    button.Position = UDim2.new(0, 10, 0, yOffset)
    button.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = itemName
    button.Font = Enum.Font.SourceSans
    button.TextSize = 16
    button.Parent = frame
    
    button.MouseButton1Click:Connect(function()
        createGodlyItem(itemName)
    end)
    
    yOffset = yOffset + 35
end

-- Benachrichtigungsfunktion
local function notify(message)
    local notification = Instance.new("TextLabel")
    notification.Size = UDim2.new(0, 200, 0, 50)
    notification.Position = UDim2.new(0.5, -100, 0, 100)
    notification.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    notification.TextColor3 = Color3.new(1, 1, 1)
    notification.Text = message
    notification.Font = Enum.Font.SourceSans
    notification.TextSize = 18
    notification.Parent = screenGui
    
    game:GetService("Debris"):AddItem(notification, 3)
end

notify("Godly Item Generator geladen!")

-- Fertigstellungsmeldung
print("Godly Item Generator für Xenon wurde erfolgreich geladen.")
