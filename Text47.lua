local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

-- Verificar juego correcto
if game.PlaceId ~= 80692223709267 then
    return
end

local TOOL_NAME = "GravityCoil"
local gravityConnection

-- Función para dar GravityCoil
local function giveGravityCoil()
    local backpack = player:WaitForChild("Backpack")
    local char = player.Character or player.CharacterAdded:Wait()
    local humanoid = char:WaitForChild("Humanoid")
    local hrp = char:WaitForChild("HumanoidRootPart")

    local toolFolder = ReplicatedStorage:FindFirstChild("TemporaryToolFolder") or ReplicatedStorage.Tools
    local tool = toolFolder:FindFirstChild(TOOL_NAME)
    if not tool then return end

    -- Evitar duplicado
    if backpack:FindFirstChild(TOOL_NAME) then
        backpack:FindFirstChild(TOOL_NAME):Destroy()
    end

    local clone = tool:Clone()
    clone.Parent = backpack

    -- Activar efecto
    clone.Equipped:Connect(function()
        humanoid.UseJumpPower = true
        humanoid.JumpPower = 100

        gravityConnection = RunService.Stepped:Connect(function()
            local vel = hrp.Velocity
            if humanoid:GetState() == Enum.HumanoidStateType.Freefall and vel.Y < 0 then
                hrp.Velocity = Vector3.new(vel.X, vel.Y * 0.9, vel.Z)
            end
        end)
    end)

    -- Desactivar efecto
    clone.Unequipped:Connect(function()
        if gravityConnection then
            gravityConnection:Disconnect()
            gravityConnection = nil
        end
        humanoid.JumpPower = 50
    end)
end

-- Dar GravityCoil
giveGravityCoil()

-- Volver a dar al respawn
player.CharacterAdded:Connect(function()
    task.wait(0.01)
    giveGravityCoil()
end)
