    end
end

local function GetScreenBounds(model, camera)
    local cf, size = model:GetBoundingBox()
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local anyInFront = false

    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local corner = cf:PointToWorldSpace(Vector3.new(
                    size.X * x / 2,
                    size.Y * y / 2,
                    size.Z * z / 2
                ))

                local point, onScreen = camera:WorldToViewportPoint(corner)

                if point.Z > 0 then
                    anyInFront = true
                    minX = math.min(minX, point.X)
                    minY = math.min(minY, point.Y)
                    maxX = math.max(maxX, point.X)
                    maxY = math.max(maxY, point.Y)
                end
            end
        end
    end

    if not anyInFront then
        return nil
    end

    return minX, minY, maxX, maxY
end

local function UpdateNPC(model, camera)
    if not model:IsDescendantOf(workspace) or not IsNPC(model) then
        RemoveBox(model)
        return
    end

    local box = Boxes[model]
    if not box then
        box = CreateBox()
        Boxes[model] = box
    end

    local ok, minX, minY, maxX, maxY = pcall(GetScreenBounds, model, camera)
    if not ok or not minX then
        box.Visible = false
        return
    end

    box.Visible = maxX > 0
        and maxY > 0
        and minX < camera.ViewportSize.X
        and minY < camera.ViewportSize.Y

    if box.Visible then
        box.Position = UDim2.fromOffset(minX, minY)
        box.Size = UDim2.fromOffset(
            math.max(1, maxX - minX),
            math.max(1, maxY - minY)
        )
    end
end

RunService.RenderStepped:Connect(function(dt)
    elapsed = elapsed + dt
    if elapsed < UPDATE_INTERVAL then
        return
    end
    elapsed = 0

    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local seen = {}

    for _, instance in ipairs(workspace:GetDescendants()) do
        if instance:IsA("Model") and IsNPC(instance) then
            seen[instance] = true
            UpdateNPC(instance, camera)
        end
    end

    for model in pairs(Boxes) do
        if not seen[model] then
            RemoveBox(model)
        end
    end
end)

-- Clean up if the script is stopped by the executor.
_G.NPCBoxESP_Stop = function()
    for model in pairs(Boxes) do
        RemoveBox(model)
    end
    if Gui then
        Gui:Destroy()
    end
end
