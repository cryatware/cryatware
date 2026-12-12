local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

if not RunService:IsStudio() then return end

local TAG = "CombatNPC"
local Boxes = {}

local Gui = Instance.new("ScreenGui")
Gui.Name = "NPCBoxESP"
Gui.IgnoreGuiInset = true
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 999
Gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function CreateBox()
    local Box = Instance.new("Frame")
    Box.BackgroundTransparency = 1
    Box.BorderSizePixel = 0
    Box.Visible = false
    Box.Parent = Gui

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(255, 255, 255)
    Stroke.Thickness = 1
    Stroke.Parent = Box

    return Box
end

RunService.RenderStepped:Connect(function()
    local Camera = workspace.CurrentCamera
    if not Camera then return end

    for _, NPC in ipairs(CollectionService:GetTagged(TAG)) do
        if not NPC:IsDescendantOf(workspace) then
            continue
        end

        local CF, Size

        if NPC:IsA("Model") then
            CF, Size = NPC:GetBoundingBox()
        elseif NPC:IsA("BasePart") then
            CF, Size = NPC.CFrame, NPC.Size
        else
            continue
        end

        if not Boxes[NPC] then
            Boxes[NPC] = CreateBox()
        end

        local Box = Boxes[NPC]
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

                    local P = Camera:WorldToViewportPoint(Corner)

                    if P.Z <= 0 then
                        Valid = false
                    else
                        MinX = math.min(MinX, P.X)
                        MinY = math.min(MinY, P.Y)
                        MaxX = math.max(MaxX, P.X)
                        MaxY = math.max(MaxY, P.Y)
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

    for NPC, Box in pairs(Boxes) do
        if not NPC:IsDescendantOf(workspace)
            or not CollectionService:HasTag(NPC, TAG) then
            Box:Destroy()
            Boxes[NPC] = nil
        end
    end
end)
