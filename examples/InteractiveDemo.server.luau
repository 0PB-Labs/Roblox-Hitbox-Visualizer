--!strict
-- 0PB Labs
-- Roblox Hitbox Visualizer
-- Interactive Demonstration
-- Intended for an isolated Studio test environment.

local RunService = game:GetService("RunService")
local ServerScriptService =
    game:GetService("ServerScriptService")

local Workspace = game:GetService("Workspace")

if not RunService:IsStudio() then
    return
end

local Toolkit = ServerScriptService:WaitForChild(
    "HitboxToolkit"
)

local Visualizer = require(
    Toolkit:WaitForChild("HitboxVisualizer")
)

local History = require(
    Toolkit:WaitForChild("CollisionHistory")
)

local Tracker = require(
    Toolkit:WaitForChild("LiveTracker")
)

local COLORS = {
    Orange = Color3.fromRGB(255, 95, 25),
    Green = Color3.fromRGB(45, 230, 120),
    Red = Color3.fromRGB(255, 65, 65),
    Blue = Color3.fromRGB(55, 170, 255),
    White = Color3.fromRGB(240, 240, 240),
    Dark = Color3.fromRGB(30, 32, 38),
}

local TARGET_RADIUS = 2.5
local PROJECTILE_RADIUS = 0.5
local TRAVEL_DURATION = 1.5

local spawnPart =
    Workspace:FindFirstChildWhichIsA("SpawnLocation", true)

local origin = if spawnPart
    then spawnPart.Position
    else Vector3.zero

local targetPosition =
    origin + Vector3.new(0, 5, -15)

local busy = false
local nextShotHits = true

-- Create demonstration container.
local folder = Instance.new("Folder")
folder.Name = "0PB_VisualizerDemo"
folder.Parent = Workspace

-- Create interactive testing station.
local station = Instance.new("Part")
station.Name = "TestingStation"
station.Size = Vector3.new(4, 2, 3)
station.Position = origin + Vector3.new(0, 2, -5)
station.Anchored = true
station.Material = Enum.Material.Metal
station.Color = COLORS.Dark
station.Parent = folder

-- Station lighting.
local strip = Instance.new("Part")
strip.Name = "StatusLight"
strip.Size = Vector3.new(3.8, 0.15, 2.8)
strip.Position = station.Position
    + Vector3.new(0, 1.08, 0)
strip.Anchored = true
strip.CanCollide = false
strip.Material = Enum.Material.Neon
strip.Color = COLORS.Orange
strip.Parent = folder

-- Interactive controls.
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Launch Test"
prompt.ObjectText = "0PB Labs"
prompt.KeyboardKeyCode = Enum.KeyCode.E
prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
prompt.MaxActivationDistance = 15
prompt.HoldDuration = 0
prompt.RequiresLineOfSight = false
prompt.Parent = station

-- Visible target.
local target = Instance.new("Part")
target.Name = "CollisionTarget"
target.Shape = Enum.PartType.Ball
target.Size = Vector3.new(5, 5, 5)
target.Position = targetPosition
target.Anchored = true
target.CanCollide = false
target.CanTouch = false
target.CanQuery = false
target.Material = Enum.Material.ForceField
target.Color = COLORS.Orange
target.Transparency = 0.35
target.Parent = folder

-- Floating information display.
local display = Instance.new("BillboardGui")
display.Name = "StatisticsDisplay"
display.Size = UDim2.fromOffset(320, 100)
display.StudsOffset = Vector3.new(0, 5, 0)
display.AlwaysOnTop = true
display.Parent = target

local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundColor3 = COLORS.Dark
label.BackgroundTransparency = 0.15
label.TextColor3 = COLORS.White
label.Font = Enum.Font.GothamBold
label.TextSize = 16
label.TextWrapped = true
label.Text = "0PB LABS\nHitbox Visualizer\nReady"
label.Parent = display

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = label

-- Shows retained collision statistics.
local function updateDisplay(
    result: string,
    color: Color3
)
    local stats = History.GetStatistics()

    label.TextColor3 = color

    label.Text = string.format(
        "%s\nHits: %d | Misses: %d\nAccuracy: %.1f%%",
        result,
        stats.Hits,
        stats.Misses,
        stats.Accuracy
    )
end

-- Create a moving projectile.
local function createProjectile(
    position: Vector3
): Part

    local projectile = Instance.new("Part")

    projectile.Name = "DemoProjectile"
    projectile.Shape = Enum.PartType.Ball
    projectile.Size = Vector3.new(1, 1, 1)
    projectile.Position = position

    projectile.Anchored = true
    projectile.CanCollide = false
    projectile.CanTouch = false
    projectile.CanQuery = false

    projectile.Material = Enum.Material.Neon
    projectile.Color = COLORS.Blue
    projectile.Parent = folder

    return projectile
end

-- Finds the nearest point along a projectile path.
local function closestPoint(
    startPosition: Vector3,
    endPosition: Vector3,
    point: Vector3
): Vector3

    local direction = endPosition - startPosition
    local lengthSquared = direction:Dot(direction)

    if lengthSquared == 0 then
        return startPosition
    end

    local alpha = math.clamp(
        (point - startPosition):Dot(direction)
            / lengthSquared,
        0,
        1
    )

    return startPosition + direction * alpha
end

-- Runs one interactive collision test.
local function runTest(player: Player)
    local offset = if nextShotHits then 0 else 5

    nextShotHits = not nextShotHits

    local startPosition =
        targetPosition + Vector3.new(-12, offset, 0)

    local endPosition =
        targetPosition + Vector3.new(12, offset, 0)

    target.Color = COLORS.Orange
    strip.Color = COLORS.Blue

    updateDisplay("TEST RUNNING", COLORS.Blue)

    local projectile = createProjectile(startPosition)

    local trackingId = Tracker.TrackSphere(
        projectile,
        PROJECTILE_RADIUS,
        {
            Duration = 5,
            Transparency = 0.4,
            Color = COLORS.Blue,
        }
    )

    Visualizer.Line(
        startPosition,
        endPosition,
        0.08,
        {
            Duration = 3,
            Transparency = 0.3,
            Color = COLORS.Blue,
        }
    )

    -- Animate projectile movement.
    local elapsed = 0

    while elapsed < TRAVEL_DURATION do
        elapsed += RunService.Heartbeat:Wait()

        local alpha = math.clamp(
            elapsed / TRAVEL_DURATION,
            0,
            1
        )

        projectile.Position = startPosition:Lerp(
            endPosition,
            alpha
        )
    end

    -- Calculate geometric collision.
    local nearest = closestPoint(
        startPosition,
        endPosition,
        targetPosition
    )

    local distance =
        (nearest - targetPosition).Magnitude

    local hit =
        distance <= TARGET_RADIUS + PROJECTILE_RADIUS

    local resultColor = if hit
        then COLORS.Green
        else COLORS.Red

    target.Color = resultColor
    strip.Color = resultColor

    -- Store the collision result.
    local recordId = History.RecordSphere(
        player.UserId,
        "DemoProjectile",
        targetPosition,
        TARGET_RADIUS,
        hit
    )

    -- Display the closest projectile position.
    Visualizer.Sphere(
        nearest,
        PROJECTILE_RADIUS,
        {
            Duration = 2,
            Transparency = 0.2,
            Hit = hit,
        }
    )

    -- Replay the recorded target hitbox.
    if recordId then
        History.Replay(recordId, 2)
    end

    if hit then
        updateDisplay("HIT DETECTED", COLORS.Green)
    else
        updateDisplay("MISSED TARGET", COLORS.Red)
    end

    if trackingId then
        Tracker.Stop(trackingId)
    end

    projectile:Destroy()

    task.wait(2)

    target.Color = COLORS.Orange
    strip.Color = COLORS.Orange

    updateDisplay("READY", COLORS.White)
end

-- Prevent overlapping test executions.
prompt.Triggered:Connect(function(player)
    if busy then
        return
    end

    busy = true
    prompt.Enabled = false

    local success, message = pcall(
        runTest,
        player
    )

    if not success then
        warn("[0PB Labs] Demo error:", message)

        updateDisplay("TEST ERROR", COLORS.Red)

        local projectile = folder:FindFirstChild(
            "DemoProjectile"
        )

        if projectile then
            projectile:Destroy()
        end
    end

    busy = false
    prompt.Enabled = true
end)

print("[0PB Labs] Interactive demonstration loaded.")
print("[0PB Labs] Approach the testing station.")
