local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local folder = Instance.new("Folder", game.CoreGui)
folder.Name = "SimpleWH"

local esp = {}

local function add(model)
    if esp[model] then return end

    local h = Instance.new("Highlight")
    h.FillTransparency = 1
    h.OutlineColor = Color3.fromRGB(255,255,255)
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = model
    h.Parent = folder

    esp[model] = h
end

local function remove(model)
    if esp[model] then
        esp[model]:Destroy()
        esp[model] = nil
    end
end

local function update()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid")
        and obj ~= Players.LocalPlayer.Character then
            add(obj)
        end
    end

    for model in pairs(esp) do
        if not model.Parent then remove(model) end
    end
end

update()

local connection = RunService.Heartbeat:Connect(update)

getgenv().StopWH = function()
    connection:Disconnect()
    folder:Destroy()
    table.clear(esp)
end
