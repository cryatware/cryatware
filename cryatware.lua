if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local OldGui = PlayerGui:FindFirstChild("CryatwareESP")
if OldGui then
    OldGui:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "CryatwareESP"
Gui.IgnoreGuiInset = true
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 9999
Gui.Parent = PlayerGui

local Boxes = {}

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

    if CollectionService:HasTag(Model, "CombatNPC") then
        return true
    end

    return Model:FindFirstChildOfClass("Humanoid") ~= nil
        or Model:FindFirstChildOfClass("AnimationController") ~= nil
end

local function AddBox(Model)
    if Boxes[Model] then return end

    local Box = Instance.new("Frame")
    Box.BackgroundTransparency = 1
    Box.BorderSizePixel = 0
    Box.Visible = false
    Box.Parent = Gui

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(255, 255, 255)
    Stroke.Thickness = 1
    Stroke.Transparency = 0
    Stroke.LineJoinMode = Enum.LineJoinMode.Miter
    Stroke.Parent = Box

    Boxes[Model] = Box
end

local function Scan()
    local Count = 0

    for _, Object in ipairs(workspace:GetDescendants()) do
        if IsNPC(Object) then
            AddBox(Object)
            Count += 1
        end
    end

    return Count
end

print("[cryatware] Loaded")
print("[cryatware] NPC found:", Scan())

task.spawn(function()
    while Gui.Parent do
        Scan()
        task.wait(1)
    end
end)

local Connection

Connection = RunService.RenderStepped:Connect(function()
    if not Gui.Parent then
        Connection:Disconnect()
        return
    end

    local Camera = workspace.CurrentCamera
    if not Camera then return end

    for Model, Box in pairs(Boxes) do
        if not Model:IsDescendantOf(workspace) then
            Box:Destroy()
            Boxes[Model] = nil
            continue
        end

        local CF, Size = Model:GetBoundingBox()

        local MinX, MinY = math.huge, math.huge
        local MaxX, MaxY = -math.huge, -math.huge
        local Valid = true

        for X = -1, 1, 2 do
            for Y = -1, 1, 2 do
                for Z = -1, 1, 2 do
                    local Corner = CF:PointToWorldSpace(
                        Vector3.new(
                            Size.X * X / 2,
                            Size.Y * Y / 2,
                            Size.Z * Z / 2
                        )
                    )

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
