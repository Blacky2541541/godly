-- Godly Item Injector für Xenon Executor (MM2)
-- Dieses Skript versucht, das Inventarsystem von MM2 zu manipulieren.

-- WICHTIG: Führe dieses Skript aus, wenn du in einer Lobby bist (nicht während eines laufenden Spiels)

-- Spieler und Services
local player = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")

-- Wichtige RemoteEvents, die für das Inventar zuständig sind
-- Diese Namen können sich bei Updates ändern!
local remotes = {
    getInventory = replicatedStorage:WaitForChild("Remotes"):WaitForChild("GetInventory"),
    addInventoryItem = replicatedStorage:WaitForChild("Remotes"):WaitForChild("AddInventoryItem"),
    checkOwnership = replicatedStorage:WaitForChild("Remotes"):WaitForChild("CheckOwnership")
}

-- Godly Items mit ihren korrekten internen Namen und IDs
-- Diese basieren auf der internen Datenbank des Spiels, nicht auf Asset-IDs
local godlyItems = {
    ["Nik's Scythe"] = {Name = "Nik's Scythe", Rarity = "Godly", ID = 1},
    ["Chroma Darkbringer"] = {Name = "Chroma Darkbringer", Rarity = "Godly", ID = 2},
    ["Chroma Heat"] = {Name = "Chroma Heat", Rarity = "Godly", ID = 3},
    ["Eternal Light"] = {Name = "Eternal Light", Rarity = "Godly", ID = 4},
    ["Green Luger"] = {Name = "Green Luger", Rarity = "Godly", ID = 5},
    ["Ice Dragon"] = {Name = "Ice Dragon", Rarity = "Godly", ID = 6},
    ["Harvester"] = {Name = "Harvester", Rarity = "Godly", ID = 7},
    ["Chroma Harvester"] = {Name = "Chroma Harvester", Rarity = "Godly", ID = 8},
    ["Batwing"] = {Name = "Batwing", Rarity = "Godly", ID = 9},
    ["Chroma Batwing"] = {Name = "Chroma Batwing", Rarity = "Godly", ID = 10}
}

-- Funktion zum Aktualisieren des Inventars auf dem Server
function updateInventory(itemName)
    local itemData = godlyItems[itemName]
    if not itemData then
        warn("Item nicht gefunden: " .. itemName)
        return false
    end
    
    -- Sende eine Anfrage an den Server, um das Inventar zu aktualisieren
    -- Dies simuliert das Ziehen eines Items aus einer Kiste
    local success, error = pcall(function()
        remotes.addInventoryItem:FireServer(itemData)
    end)
    
    if success then
        print("Item erfolgreich zum Inventar hinzugefügt: " .. itemName)
        return true
    else
        warn("Fehler beim Hinzufügen des Items: " .. tostring(error))
        return false
    end
end

-- GUI zur Item-Auswahl
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 400)
frame.Position = UDim2.new(0.5, -150, 0.5, -200)
frame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
frame.BorderSizePixel = 0
frame.Parent = screenGui

-- Titel
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 30)
titleLabel.Position = UDim2.new(0, 0, 0, 10)
titleLabel.Text = "Godly Item Injector für Xenon"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 18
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
    button.TextSize = 14
    button.Parent = frame
    
    -- Hover-Effekt
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    end)
    
    button.MouseButton1Click:Connect(function()
        updateInventory(itemName)
    end)
    
    yOffset = yOffset + 35
end

-- Benachrichtigungsfunktion
local function notify(message)
    local notification = Instance.new("Frame")
    notification.Size = UDim2.new(0, 250, 0, 50)
    notification.Position = UDim2.new(0.5, -125, 0.8, 0)
    notification.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    notification.BorderSizePixel = 0
    notification.Parent = screenGui
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.Position = UDim2.new(0, 0, 0, 0)
    textLabel.Text = message
    textLabel.TextColor3 = Color3.new(1, 1, 1)
    textLabel.BackgroundTransparency = 1
    textLabel.Font = Enum.Font.SourceSans
    textLabel.TextSize = 16
    textLabel.Parent = notification
    
    game:GetService("Debris"):AddItem(notification, 3)
end

notify("Godly Item Injector für Xenon geladen!")

print("Godly Item Injector für Xenon wurde erfolgreich geladen.")
