if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Me = Players.LocalPlayer

local old = game.CoreGui:FindFirstChild("BlacktraxWH")
if old then old:Destroy() end

local folder = Instance.new("Folder")
folder.Name = "BlacktraxWH"
folder.Parent = game.CoreGui

local tracked = {}

local function add(model, isPlayer)
    if not model or model == Me.Character or tracked[model] then return end
    if not model:IsA("Model") then return end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local h = Instance.new("Highlight")
    h.Name = "WH"
    h.Adornee = model
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.FillColor = isPlayer and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 190, 0)
    h.OutlineColor = Color3.new(1, 1, 1)
    h.FillTransparency = 0.45
    h.OutlineTransparency = 0
    h.Parent = folder

    tracked[model] = h
end

local function scan()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Me then
            add(p.Character, true)
        end
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
            if not Players:GetPlayerFromCharacter(obj) then
                add(obj, false)
            end
        end
    end
end

scan()

local timer = 0
local connection
connection = RunService.Heartbeat:Connect(function(dt)
    timer += dt
    if timer >= 2 then
        timer = 0
        scan()
    end

    for model, highlight in pairs(tracked) do
        if not model.Parent then
            highlight:Destroy()
            tracked[model] = nil
        end
    end
end)

function StopWH()
    if connection then connection:Disconnect() end
    folder:Destroy()
    tracked = {}
end

print("Blacktrax WH loaded | StopWH() to disable")
