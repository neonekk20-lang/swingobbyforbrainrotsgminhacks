-- Prosty skrypt z GUI
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")

local Player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Zmienne
local flyEnabled = false
local noclipEnabled = false

-- ==================== PROSTE GUI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 200, 0, 350) -- Zwiększona wysokość na nowy przycisk
MainFrame.Position = UDim2.new(0, 100, 0, 100)
MainFrame.BackgroundColor3 = Color3.new(0, 0, 0)
MainFrame.BackgroundTransparency = 0.3
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
Title.Text = "SWING OBBY FOR BRAINROTS"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Parent = MainFrame

-- Funkcja do tworzenia przycisków
local function createButton(name, pos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, pos)
    btn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    btn.Text = name .. " [OFF]"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Parent = MainFrame
    
    btn.MouseButton1Click:Connect(function()
        callback()
        if btn.Text:find("OFF") then
            btn.Text = name .. " [ON]"
            btn.BackgroundColor3 = Color3.new(0, 1, 0)
        else
            btn.Text = name .. " [OFF]"
            btn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
        end
    end)
    
    return btn
end

-- Funkcja do tworzenia przycisków akcji (bez przełączania)
local function createActionButton(name, pos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, pos)
    btn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    btn.Text = name
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Parent = MainFrame
    
    btn.MouseButton1Click:Connect(callback)
    
    return btn
end

-- ==================== PROSTE FUNKCJE ====================
-- Fly
local function toggleFly()
    flyEnabled = not flyEnabled
    
    local char = Player.Character
    if not char then return end
    
    local humanoid = char:FindFirstChild("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not root then return end
    
    if flyEnabled then
        humanoid.PlatformStand = true
        
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(10000, 10000, 10000)
        bv.Parent = root
        
        spawn(function()
            while flyEnabled do
                wait()
                local move = Vector3.new(0, 0, 0)
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    move = move + Camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    move = move - Camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    move = move - Camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    move = move + Camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    move = move + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                    move = move - Vector3.new(0, 1, 0)
                end
                
                bv.Velocity = move * 50
            end
        end)
    else
        humanoid.PlatformStand = false
        if root:FindFirstChild("BodyVelocity") then
            root.BodyVelocity:Destroy()
        end
    end
end

-- Noclip
local function toggleNoclip()
    noclipEnabled = not noclipEnabled
    
    spawn(function()
        while noclipEnabled do
            wait()
            local char = Player.Character
            if char then
                for _, part in pairs(char:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end
    end)
end

-- ==================== TELEPORT DO SPAWN ====================
local function teleportToSpawn()
    -- Szukamy spawnu w workspace
    local spawnLocation = nil
    
    -- Sprawdź czy jest część o nazwie "Spawn" lub "SpawnLocation"
    for _, obj in pairs(Workspace:GetChildren()) do
        if obj:IsA("SpawnLocation") or obj.Name == "Spawn" or obj.Name == "SpawnLocation" then
            spawnLocation = obj
            break
        end
    end
    
    -- Jeśli nie znaleziono spawnu, spróbuj znaleźć część z tagiem "SpawnLocation"
    if not spawnLocation then
        local spawns = Workspace:FindFirstChild("SpawnLocation")
        if spawns then
            spawnLocation = spawns
        end
    end
    
    -- Jeśli nadal nie ma spawnu, użyj pozycji startowej (0, 5, 0)
    local targetPosition = spawnLocation and spawnLocation.Position or Vector3.new(0, 5, 0)
    
    local char = Player.Character
    if not char then return end
    
    local humanoid = char:FindFirstChild("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not root then return end
    
    -- Wyłącz fly jeśli jest włączony
    if flyEnabled then
        toggleFly()
        -- Zaktualizuj przycisk fly
        for _, btn in pairs(MainFrame:GetChildren()) do
            if btn:IsA("TextButton") and btn.Text:find("STOP SWING/FLY") then
                btn.Text = "STOP SWING/FLY [OFF]"
                btn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
                break
            end
        end
    end
    
    -- Teleportuj
    root.CFrame = CFrame.new(targetPosition + Vector3.new(0, 3, 0))
    
    -- Opcjonalnie: dodaj efekt wizualny
    local part = Instance.new("Part")
    part.Size = Vector3.new(5, 1, 5)
    part.Position = targetPosition
    part.Anchored = true
    part.CanCollide = false
    part.BrickColor = BrickColor.new("Bright green")
    part.Transparency = 0.5
    part.Parent = Workspace
    
    -- Usuń efekt po 1 sekundzie
    spawn(function()
        wait(1)
        part:Destroy()
    end)
    
    -- Powiadomienie
    local notification = Instance.new("TextLabel")
    notification.Size = UDim2.new(0, 200, 0, 30)
    notification.Position = UDim2.new(0.5, -100, 0.8, 0)
    notification.BackgroundColor3 = Color3.new(0, 1, 0)
    notification.BackgroundTransparency = 0.5
    notification.Text = "Teleported to spawn!"
    notification.TextColor3 = Color3.new(1, 1, 1)
    notification.Parent = Player.PlayerGui
    
    spawn(function()
        wait(2)
        notification:Destroy()
    end)
end

-- ==================== TWORZENIE PRZYCISKÓW ====================
createButton("STOP SWING/FLY", 90, toggleFly)
createButton("NOCLIP", 140, toggleNoclip)

-- Przycisk teleportacji do spawnu
createActionButton("TELEPORT TO SPAWN", 190, teleportToSpawn)

-- Przycisk zamykania
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.9, 0, 0, 40)
closeBtn.Position = UDim2.new(0.05, 0, 0, 250)
closeBtn.BackgroundColor3 = Color3.new(1, 0, 0)
closeBtn.Text = "Close"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Parent = MainFrame

closeBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Klawisz Insert do pokazywania/ukrywania
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

print("GUI loaded! Press Insert to hide/show")
