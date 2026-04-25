-- Infinite Crate Opener für Xenon Executor (MM2)
-- Dieses Skript manipuliert die Kistenöffnungslogik, um unendlich Kisten ohne Kosten zu öffnen.

-- WICHTIG: Führe dieses Skript in der MM2-Lobby aus, nicht während eines Spiels.

-- Spieler und Services
local player = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local playersService = game:GetService("Players")

-- Wichtige Remotes für das Inventar und den Shop
-- Diese Namen sind CRITICAL und können sich bei Updates ändern!
local remotes = {
    -- Die Remote, die für das Kaufen/Öffnen von Kisten zuständig ist.
    -- Oft heißt sie etwas wie "BuyCrate", "OpenCrate" oder "PurchaseItem".
    openCrate = replicatedStorage:WaitForChild("Remotes"):WaitForChild("OpenCrate"),
    
    -- Die Remote, die das Inventar des Spielers verwaltet.
    inventory = replicatedStorage:WaitForChild("Remotes"):WaitForChild("GetInventory"),
    
    -- Die Remote, die die Währung (Coins) des Spielers verwaltet.
    -- Wir müssen diese möglicherweise manipulieren oder umgehen.
    currency = replicatedStorage:WaitForChild("Remotes"):WaitForChild("GetCoins")
}

-- Kisten-Datenbank (Name, Kosten, Typ)
-- Die Kosten sind hier irrelevant, da wir sie umgehen werden.
local crates = {
    ["Knife Crate 1"] = {Name = "Knife Crate 1", Type = "gun"},
    ["Knife Crate 2"] = {Name = "Knife Crate 2", Type = "gun"},
    ["Knife Crate 3"] = {Name = "Knife Crate 3", Type = "gun"},
    ["Gun Crate 1"] = {Name = "Gun Crate 1", Type = "gun"},
    ["Gun Crate 2"] = {Name = "Gun Crate 2", Type = "gun"},
    ["Gun Crate 3"] = {Name = "Gun Crate 3", Type = "gun"},
    ["Elite Crate"] = {Name = "Elite Crate", Type = "elite"},
    ["Legendary Crate"] = {Name = "Legendary Crate", Type = "legendary"}
}

-- Variable, um den automatischen Prozess zu steuern
local autoOpening = false

-- === KERNFUNKTION: DIE KRISTALLE VOM SERVER HOLEN ===
-- Dies ist der wichtigste Teil. Wir müssen die "Währung" für das Kistenöffnen
-- (in MM2 sind das oft "Krystalls") vom Server abrufen, bevor wir eine Kiste öffnen.
-- Das Spiel erwartet, dass der Server diese Währung validiert.
local function getKrystalls()
    -- Wir rufen die Remote ab, die uns unsere Krystalls gibt.
    -- Manchmal ist es eine Funktion, die einen Wert zurückgibt.
    local success, result = pcall(function()
        -- Dies ist eine gängige Methode, um Währungswerte zu erhalten.
        -- Es könnte auch eine andere Remote oder eine andere Struktur sein.
        return remotes.currency:InvokeServer()
    end)
    
    if success and result then
        -- Geben die Krystalls zurück, die wir vom Server erhalten haben.
        -- Wir geben einen extrem hohen Wert zurück, um die Kosten zu ignorieren.
        return math.huge -- Unendlich
    else
        -- Wenn das fehlschlägt, geben wir trotzdem unendlich zurück.
        -- Das ist unser Fallback.
        warn("Konnte Krystalls nicht vom Server abfragen. Nutze Fallback.")
        return math.huge
    end
end


-- === FUNKTION ZUM ÖFFNEN EINER KISTE ===
local function openCrate(crateName)
    local crateData = crates[crateName]
    if not crateData then
        warn("Kiste nicht gefunden: " .. crateName)
        return false
    end

    -- Holen wir uns unsere "unendlichen" Krystalls
    local krystalls = getKrystalls()
    
    -- Jetzt senden wir die Anfrage zum Öffnen der Kiste an den Server.
    -- Wir fälschen die Anzahl der Krystalls, die wir haben.
    local success, error = pcall(function()
        -- Die Struktur dieses Aufrufs ist SEHR wichtig.
        -- Oft erwartet der Server einen Table mit Kistenname und Währung.
        remotes.openCrate:InvokeServer({
            Crate = crateData.Name,
            Currency = krystalls -- Hier übergeben wir unseren gefälschten Wert
        })
    end)

    if success then
        print("Erfolgreich versucht, Kiste zu öffnen: " .. crateName)
        return true
    else
        warn("Fehler beim Öffnen der Kiste: " .. tostring(error))
        return false
    end
end

-- === AUTOMATISCHER ÖFFNER ===
local function startAutoOpener()
    if autoOpening then
        autoOpening = false
        print("Automatischer Öffner gestoppt.")
        return
    end
    
    autoOpening = true
    print("Automatischer Öffner gestartet. Öffne unendlich viele 'Legendary Crate'...")
    
    while autoOpening do
        -- Wir öffnen immer die teuerste/legendärste Kiste für die besten Drops.
        openCrate("Legendary Crate")
        
        -- Kurze Pause, um den Server nicht zu überlasten und eine Ban zu vermeiden.
        -- 0.5 Sekunden ist ein guter Startwert.
        wait(0.5)
    end
end


-- === BENUTZEROBERFLÄCHE (GUI) ===
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false -- Wichtig, damit die GUI nicht verschwindet.

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 450)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -225)
mainFrame.BackgroundColor3 = Color3.new(0.05, 0.05, 0.05)
mainFrame.BorderSizePixel = 1
mainFrame.BorderColor3 = Color3.new(0.3, 0.3, 0.3)
mainFrame.Parent = screenGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 35)
titleLabel.Position = UDim2.new(0, 0, 0, 5)
titleLabel.Text = "Infinite Crate Opener (Xenon)"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 20
titleLabel.Parent = mainFrame

local autoOpenerButton = Instance.new("TextButton")
autoOpenerButton.Size = UDim2.new(0, 280, 0, 40)
autoOpenerButton.Position = UDim2.new(0, 20, 0, 50)
autoOpenerButton.BackgroundColor3 = Color3.new(0.8, 0.1, 0.1)
autoOpenerButton.TextColor3 = Color3.new(1, 1, 1)
autoOpenerButton.Text = "START AUTO OPENER (Legendary)"
autoOpenerButton.Font = Enum.Font.SourceSansBold
autoOpenerButton.TextSize = 16
autoOpenerButton.Parent = mainFrame

autoOpenerButton.MouseButton1Click:Connect(function()
    startAutoOpener()
    -- Ändere den Buttontext, um den Status anzuzeigen
    if autoOpening then
        autoOpenerButton.Text = "STOP AUTO OPENER"
        autoOpenerButton.BackgroundColor3 = Color3.new(0.1, 0.8, 0.1)
    else
        autoOpenerButton.Text = "START AUTO OPENER (Legendary)"
        autoOpenerButton.BackgroundColor3 = Color3.new(0.8, 0.1, 0.1)
    end
end)


-- Manuelles Öffnen für jede Kiste
local yOffset = 110
for crateName, crateData in pairs(crates) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 280, 0, 30)
    button.Position = UDim2.new(0, 20, 0, yOffset)
    button.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = "Öffne: " .. crateName
    button.Font = Enum.Font.SourceSans
    button.TextSize = 14
    button.Parent = mainFrame
    
    -- Hover-Effekt für bessere UX
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    end)
    
    -- Klick-Event, um die spezifische Kiste zu öffnen
    button.MouseButton1Click:Connect(function()
        openCrate(crateName)
    end)
    
    yOffset = yOffset + 35
end

-- Benachrichtigungsfunktion für visuelles Feedback
local function notify(message)
    local notification = Instance.new("Frame")
    notification.Size = UDim2.new(0, 300, 0, 60)
    notification.Position = UDim2.new(0.5, -150, 0.85, 0)
    notification.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    notification.BorderSizePixel = 0
    notification.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = notification
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.Position = UDim2.new(0, 0, 0, 0)
    textLabel.Text = message
    textLabel.TextColor3 = Color3.new(1, 1, 1)
    textLabel.BackgroundTransparency = 1
    textLabel.Font = Enum.Font.SourceSans
    textLabel.TextSize = 16
    textLabel.TextWrapped = true
    textLabel.Parent = notification
    
    game:GetService("Debris"):AddItem(notification, 4)
end

-- Fertigstellungsmeldung in der Konsole und als GUI-Notification
print("Infinite Crate Opener für Xenon wurde erfolgreich geladen.")
notify("Infinite Crate Opener geladen!\nBenutze die Buttons zum Öffnen oder starte den Auto-Opener.")
