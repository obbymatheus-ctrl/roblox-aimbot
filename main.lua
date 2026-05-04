-- Aimbot Script para Roblox
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Configurações do Aimbot
local aimbotEnabled = false
local aimKey = Enum.KeyCode.E -- Tecla para ativar/desativar o aimbot
local teamCheck = false -- Verificar se está mirando em aliados
local smoothness = 0.2 -- Suavidade do movimento (0 = instantâneo, 1 = muito lento)
local aimPart = "Head" -- Parte do corpo para mirar (Head, HumanoidRootPart, etc.)

-- Função para encontrar o alvo mais próximo
local function findClosestTarget()
    local closestTarget = nil
    local shortestDistance = math.huge
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            -- Verificação de time (se ativada)
            if teamCheck and player.Team == LocalPlayer.Team then
                continue
            end
            
            local character = player.Character
            if character and character:FindFirstChild(aimPart) then
                local targetPos = character[aimPart].Position
                local screenPos, onScreen = Camera:WorldToScreenPoint(targetPos)
                
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                    
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closestTarget = player
                    end
                end
            end
        end
    end
    
    return closestTarget
end

-- Função para mirar no alvo
local function aimAtTarget(target)
    if not target or not target.Character then return end
    
    local targetPart = target.Character:FindFirstChild(aimPart)
    if not targetPart then return end
    
    local targetPos = targetPart.Position
    local currentPos = Camera.CFrame.Position
    
    -- Calcula a direção para o alvo
    local direction = (targetPos - currentPos).Unit
    
    -- Aplica suavidade ao movimento
    local newCFrame = CFrame.new(currentPos, currentPos + direction)
    Camera.CFrame = Camera.CFrame:Lerp(newCFrame, 1 - smoothness)
end

-- Conecta a função de entrada para ativar/desativar o aimbot
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == aimKey and not gameProcessed then
        aimbotEnabled = not aimbotEnabled
        
        -- Notificação na tela
        local status = aimbotEnabled and "Aimbot ATIVADO" or "Aimbot DESATIVADO"
        local notification = Instance.new("ScreenGui")
        local frame = Instance.new("Frame")
        local label = Instance.new("TextLabel")
        
        notification.Parent = LocalPlayer.PlayerGui
        frame.Parent = notification
        frame.BackgroundColor3 = Color3.new(0, 0, 0)
        frame.BackgroundTransparency = 0.5
        frame.BorderSizePixel = 0
        frame.Position = UDim2.new(0.5, -100, 0.5, -25)
        frame.Size = UDim2.new(0, 200, 0, 50)
        
        label.Parent = frame
        label.BackgroundColor3 = Color3.new(1, 1, 1)
        label.BackgroundTransparency = 1
        label.Position = UDim2.new(0, 0, 0, 0)
        label.Size = UDim2.new(1, 0, 1, 0)
        label.Font = Enum.Font.SourceSansBold
        label.Text = status
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 20
        
        -- Remove a notificação após 2 segundos
        game:GetService("Debris"):AddItem(notification, 2)
    end
end)

-- Loop principal do aimbot
RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local target = findClosestTarget()
        if target then
            aimAtTarget(target)
        end
    end
end)