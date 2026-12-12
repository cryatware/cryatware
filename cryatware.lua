
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
while not Player do
    task.wait()
    Player = Players.LocalPlayer
end

local function GetGuiParent()
    if typeof(gethui) == "function" then
        local success, result = pcall(gethui)
        if success and result then
            return result
        end
    end

    local success, result = pcall(function()
        return CoreGui
    end)

    if success and result then
        return result
    end

    return Player:WaitForChild("PlayerGui")
end

local GuiParent = GetGuiParent()

pcall(function()
    local old = GuiParent:FindFirstChild("CryatwareESP")
    if old then
        old:Destroy()
    end
end)

local Gui = Instance.new("ScreenGui")
Gui.Name = "CryatwareESP"
Gui.IgnoreGuiInset = true
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 9999

pcall(function()
    if typeof(syn) == "table"
        and typeof(syn.protect_gui) == "function" then
        syn.protect_gui(Gui)
    end
end)

Gui.Parent = GuiParent

local Boxes = {}
local Running = true

local function IsNPC(Model)
    if not Model:IsA("Model") then
        return false
    end

    if Players:GetPlayerFromCharacter(Model) then
        return false
    end

    local Camera = workspace.CurrentCamera
    if Camera and Model:IsDescendantOf(Camera) then
        return false
    end

    return CollectionService:HasTag(Model, "CombatNPC")
        or Model:FindFirstChildOfClass("Humanoid") ~= nil
        or Model:FindFirstChildOfClass("AnimationController") ~= nil
end

local function AddBox(Model)
    if Boxes[Model] then return end

    local Box = Instance.new("Frame")
    Box.Name = "NPCBox"
    Box.BackgroundTransparency = 1
    Box.BorderSizePixel = 0
    Box.Visible = false
    Box.Parent = Gui

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(255, 255, 255)
    Stroke.Thickness = 1
    Stroke.Transparency = 0
    Stroke.Parent = Box

    Boxes[Model] = Box
end

local function Scan()
    for _, Object in ipairs(workspace:GetDescendants()) do
        if IsNPC(Object) then
            AddBox(Object)
        end
    end
end

local function RemoveBox(Model)
    local Box = Boxes[Model]
    if Box then
        Box:Destroy()
        Boxes[Model] = nil
    end
end

print("[cryatware] ESP loaded")

Scan()

task.spawn(function()
    while Running and Gui.Parent do
        pcall(Scan)
        task.wait(1)
    end
end)

local Connection
Connection = RunService.RenderStepped:Connect(function()
    if not Running or not Gui.Parent then
        Connection:Disconnect()
        return
    end

    local Camera = workspace.CurrentCamera
    if not Camera then return end

    for Model, Box in pairs(Boxes) do
        if not Model:IsDescendantOf(workspace) then
            RemoveBox(Model)
            continue
        end

        local Success, CF, Size = pcall(function()
            return Model:GetBoundingBox()
        end)

        if not Success then
            Box.Visible = false
            continue
        end

        local MinX, MinY = math.huge, math.huge
        local MaxX, MaxY = -math.huge, -math.huge
        local Valid = true

        for X = -1, 1, 2 do
            for Y = -1, 1, 2 do
                for Z = -1, 1, 2 do
                    local Corner = CF:PointToWorldSpace(Vector3.new(
                        Size.X * X / 2,
                        Size.Y * Y / 2,
                        Size.Z * Z / 2
                    ))

                    local Point = Camera:WorldToViewportPoint(Corner)

                    if Point.Z <= 0 then
                        Valid = false
                    else
                        MinX = math.min(MinX, Point.X)
                        MinY = math.min(MinY, Point.Y)
                        MaxX = math.max(MaxX, Point.X)
                        MaxY = math.max(MaxY, Point.Y)
                    end
                end
            end
        end

        Box.Visible = Valid
            and MaxX > 0
            and MaxY > 0
            and MinX < Camera.ViewportSize.X
            and MinY < Camera.ViewportSize.Y

        if Box.Visible then
            Box.Position = UDim2.fromOffset(MinX, MinY)
            Box.Size = UDim2.fromOffset(
                MaxX - MinX,
                MaxY - MinY
            )
        end
    end
end)

_G.CryatwareESP_Stop = function()
    Running = false

    if Connection then
        Connection:Disconnect()
    end

    for Model in pairs(Boxes) do
        RemoveBox(Model)
    end

    Gui:Destroy()
    print("[cryatware] ESP stopped")
end
