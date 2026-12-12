
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local BODY_NAMES = {
    Head = true, UpperTorso = true, LowerTorso = true,
    LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
    RightUpperArm = true, RightLowerArm = true, RightHand = true,
    LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
    RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
}

local function bounds(dummy)
    local anchor = dummy:FindFirstChild("HumanoidRootPart")
    if not anchor or not anchor:IsA("BasePart") then return end

    local low = Vector3.new(math.huge, math.huge, math.huge)
    local high = Vector3.new(-math.huge, -math.huge, -math.huge)
    local count = 0

    for _, part in ipairs(dummy:GetChildren()) do
        if part:IsA("BasePart") and BODY_NAMES[part.Name] then
            count += 1
            local half = part.Size * 0.5

            for x = -1, 1, 2 do
                for y = -1, 1, 2 do
                    for z = -1, 1, 2 do
                        local p = part.CFrame:PointToWorldSpace(
                            Vector3.new(half.X*x, half.Y*y, half.Z*z)
                        )

                        low = Vector3.new(
                            math.min(low.X,p.X),
                            math.min(low.Y,p.Y),
                            math.min(low.Z,p.Z)
                        )

                        high = Vector3.new(
                            math.max(high.X,p.X),
                            math.max(high.Y,p.Y),
                            math.max(high.Z,p.Z)
                        )
                    end
                end
            end
        end
    end

    if count == 0 then return end
    return anchor, (low+high)*0.5, high-low
end

local function createMarker(parent)
    local gui = Instance.new("BillboardGui")
    gui.Name = "CryatwareTestR15Box"
    gui.AlwaysOnTop = true
    gui.MaxDistance = 300
    gui.ResetOnSpawn = false

    local frame = Instance.new("Frame")
    frame.AnchorPoint = Vector2.new(0.5,0.5)
    frame.Position = UDim2.fromScale(0.5,0.5)
    frame.Size = UDim2.fromScale(0.96,0.96)
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.new(1,1,1)
    stroke.Thickness = 2
    stroke.LineJoinMode = Enum.LineJoinMode.Miter
    stroke.Parent = frame

    gui.Parent = parent
    return gui
end

local markers = {}

local old = PlayerGui:FindFirstChild("CryatwareTestR15Box")
if old then old:Destroy() end

local running = true

local connection = RunService.Heartbeat:Connect(function()
    if not running then return end

    local folder = workspace:FindFirstChild("DebugDummies")
    local active = {}

    if folder and folder:IsA("Folder") then
        for _, dummy in ipairs(folder:GetChildren()) do
            if dummy:IsA("Model")
                and dummy:GetAttribute("DebugDummy") == true
                and not Players:GetPlayerFromCharacter(dummy) then

                local anchor, center, size = bounds(dummy)

                if anchor then
                    active[dummy] = true

                    local gui = markers[dummy]

                    if not gui or gui.Parent ~= PlayerGui then
                        if gui then gui:Destroy() end
                        gui = createMarker(PlayerGui)
                        markers[dummy] = gui
                    end

                    gui.Adornee = anchor
                    gui.StudsOffsetWorldSpace = center - anchor.Position
                    gui.Size = UDim2.fromScale(
                        math.max(size.X, size.Z),
                        size.Y
                    )
                end
            end
        end
    end

    for dummy, gui in pairs(markers) do
        if not active[dummy] then
            gui:Destroy()
            markers[dummy] = nil
        end
    end
end)

-- Очистка при повторном запуске
getgenv().CryatwareR15Stop = function()
    running = false
    connection:Disconnect()

    for _, gui in pairs(markers) do
        gui:Destroy()
    end

    table.clear(markers)
end
