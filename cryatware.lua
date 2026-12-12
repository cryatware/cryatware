-- Potassium Injector

local RunService = game:GetService("RunService")

local folder = workspace:WaitForChild("DebugDummies", 10)
if not folder or not folder:IsA("Folder") then
    warn("[DummyDebug] Create Workspace.DebugDummies (Folder)")
    return
end

local function draw(dummy)
    if not dummy:IsA("Model") or dummy.Parent ~= folder then return end
    if dummy:GetAttribute("DebugDummy") ~= true then return end

    local bounds = dummy:FindFirstChild("DebugBounds")
    if not bounds or not bounds:IsA("BasePart") then
        warn("[DummyDebug] Missing explicit DebugBounds: " .. dummy.Name)
        return
    end

    local previous = bounds:FindFirstChild("DummyDebugBox")
    if previous then previous:Destroy() end

    local box = Instance.new("SelectionBox")
    box.Name = "DummyDebugBox"
    box.Adornee = bounds
    box.Color3 = Color3.new(1, 1, 1)
    box.LineThickness = 0.025
    box.SurfaceTransparency = 1
    box.Parent = bounds

    print("[DummyDebug] " .. dummy.Name .. " bounds: " .. tostring(bounds.Size))
end

for _, dummy in ipairs(folder:GetChildren()) do
    draw(dummy)
end

folder.ChildAdded:Connect(function(dummy)
    task.defer(draw, dummy)
end)
