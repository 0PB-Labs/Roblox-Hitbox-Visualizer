--!strict
-- 0PB Labs
-- Roblox Hitbox Visualizer
-- LiveTracker
-- MIT License

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Visualizer = require(
    script.Parent.HitboxVisualizer
)

local Tracker = {}

export type TrackingOptions = {
    Offset: CFrame?,
    Duration: number?,
    Transparency: number?,
    Color: Color3?,
    Hit: boolean?,
}

type TrackingData = {
    Target: BasePart,
    Visual: Part,
    Offset: CFrame,
}

local active: {[number]: TrackingData} = {}

local nextId = 0
local enabled = true

local connection: RBXScriptConnection? = nil

local COLORS = {
    Hit = Color3.fromRGB(45, 230, 120),
    Miss = Color3.fromRGB(255, 65, 65),
    Neutral = Color3.fromRGB(255, 95, 25),
}

-- Checks whether tracking is permitted.
local function canTrack(): boolean
    return enabled
        and RunService:IsStudio()
        and Visualizer.IsEnabled()
end

-- Disconnects the update loop when unused.
local function disconnectIfIdle()
    if next(active) == nil and connection then
        connection:Disconnect()
        connection = nil
    end
end

-- Removes an individual tracker.
local function removeTracker(id: number)
    local data = active[id]

    if not data then
        return
    end

    active[id] = nil
    data.Visual:Destroy()
end

-- Updates all active hitbox positions.
local function updateTrackers()
    local permitted = canTrack()

    for id, data in pairs(active) do
        if not permitted
            or not data.Target:IsDescendantOf(Workspace)
            or not data.Visual:IsDescendantOf(Workspace) then

            removeTracker(id)
        else
            data.Visual.CFrame =
                data.Target.CFrame * data.Offset
        end
    end

    disconnectIfIdle()
end

-- Starts a shared update loop.
local function ensureConnection()
    if connection then
        return
    end

    connection = RunService.Heartbeat:Connect(
        updateTrackers
    )
end

-- Registers a new tracking instance.
local function register(
    target: BasePart,
    visual: Part,
    offset: CFrame
): number

    nextId += 1

    active[nextId] = {
        Target = target,
        Visual = visual,
        Offset = offset,
    }

    ensureConnection()

    return nextId
end

-- Tracks a spherical hitbox.
function Tracker.TrackSphere(
    target: BasePart,
    radius: number,
    options: TrackingOptions?
): number?

    if not canTrack() then
        return nil
    end

    if not target:IsDescendantOf(Workspace) then
        return nil
    end

    local settings: TrackingOptions = options or {}
    local offset = settings.Offset or CFrame.new()

    local visual = Visualizer.Sphere(
        (target.CFrame * offset).Position,
        radius,
        {
            Duration = settings.Duration or 60,
            Transparency = settings.Transparency,
            Color = settings.Color,
            Hit = settings.Hit,
        }
    )

    if not visual then
        return nil
    end

    visual.Name = "TrackedSphere"

    return register(target, visual, offset)
end

-- Tracks a rotating box hitbox.
function Tracker.TrackBox(
    target: BasePart,
    size: Vector3,
    options: TrackingOptions?
): number?

    if not canTrack() then
        return nil
    end

    if not target:IsDescendantOf(Workspace) then
        return nil
    end

    local settings: TrackingOptions = options or {}
    local offset = settings.Offset or CFrame.new()

    local visual = Visualizer.Box(
        target.CFrame * offset,
        size,
        {
            Duration = settings.Duration or 60,
            Transparency = settings.Transparency,
            Color = settings.Color,
            Hit = settings.Hit,
        }
    )

    if not visual then
        return nil
    end

    visual.Name = "TrackedBox"

    return register(target, visual, offset)
end

-- Changes the tracking offset.
function Tracker.SetOffset(
    id: number,
    offset: CFrame
): boolean

    local data = active[id]

    if not data then
        return false
    end

    data.Offset = offset

    return true
end

-- Updates the visual colour.
function Tracker.SetColor(
    id: number,
    color: Color3
): boolean

    local data = active[id]

    if not data or not data.Visual.Parent then
        return false
    end

    data.Visual.Color = color

    return true
end

-- Updates the collision result colour.
function Tracker.SetResult(
    id: number,
    hit: boolean?
): boolean

    if hit == true then
        return Tracker.SetColor(id, COLORS.Hit)
    end

    if hit == false then
        return Tracker.SetColor(id, COLORS.Miss)
    end

    return Tracker.SetColor(id, COLORS.Neutral)
end

-- Updates visual transparency.
function Tracker.SetTransparency(
    id: number,
    transparency: number
): boolean

    assert(
        transparency >= 0 and transparency <= 1,
        "Transparency must be between 0 and 1"
    )

    local data = active[id]

    if not data or not data.Visual.Parent then
        return false
    end

    data.Visual.Transparency = transparency

    return true
end

-- Checks whether a tracker exists.
function Tracker.IsTracking(id: number): boolean
    local data = active[id]

    if not data then
        return false
    end

    return data.Visual:IsDescendantOf(Workspace)
        and data.Target:IsDescendantOf(Workspace)
end

-- Returns the active tracker count.
function Tracker.Count(): number
    local count = 0

    for id in pairs(active) do
        if Tracker.IsTracking(id) then
            count += 1
        end
    end

    return count
end

-- Stops an individual tracker.
function Tracker.Stop(id: number)
    removeTracker(id)
    disconnectIfIdle()
end

-- Stops every tracker following a target.
function Tracker.StopTarget(target: BasePart)
    for id, data in pairs(active) do
        if data.Target == target then
            removeTracker(id)
        end
    end

    disconnectIfIdle()
end

-- Stops all tracking instances.
function Tracker.StopAll()
    for id in pairs(active) do
        removeTracker(id)
    end

    disconnectIfIdle()
end

-- Enables or disables tracking.
function Tracker.SetEnabled(value: boolean)
    enabled = value

    if not enabled then
        Tracker.StopAll()
    end
end

-- Returns tracking availability.
function Tracker.IsEnabled(): boolean
    return canTrack()
end

return table.freeze(Tracker)
