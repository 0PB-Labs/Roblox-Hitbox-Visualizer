--!strict
-- 0PB Labs
-- Roblox Hitbox Visualizer
-- MIT License

local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local Visualizer = {}

export type Options = {
    Duration: number?,
    Transparency: number?,
    Color: Color3?,
    Hit: boolean?,
}

local enabled = true
local container: Folder? = nil

local COLORS = {
    Hit = Color3.fromRGB(45, 230, 120),
    Miss = Color3.fromRGB(255, 65, 65),
    Neutral = Color3.fromRGB(255, 95, 25),
}

local function canRender(): boolean
    return enabled and RunService:IsStudio()
end

local function getContainer(): Folder
    local current = container

    if current and current.Parent == Workspace then
        return current
    end

    local folder = Instance.new("Folder")
    folder.Name = "_0PB_HitboxVisualizer"
    folder.Parent = Workspace

    container = folder

    return folder
end

local function resolveColor(
    options: Options
): Color3
    if options.Color then
        return options.Color
    end

    if options.Hit == true then
        return COLORS.Hit
    end

    if options.Hit == false then
        return COLORS.Miss
    end

    return COLORS.Neutral
end

local function createVisual(
    name: string,
    shape: Enum.PartType,
    transform: CFrame,
    size: Vector3,
    options: Options?
): Part?

    if not canRender() then
        return nil
    end

    local settings: Options = options or {}

    local duration = settings.Duration or 0.5
    local transparency = settings.Transparency or 0.65

    assert(
        duration > 0 and duration < math.huge,
        "Duration must be positive and finite"
    )

    assert(
        transparency >= 0 and transparency <= 1,
        "Transparency must be between 0 and 1"
    )

    assert(
        size.X > 0 and size.X < math.huge
        and size.Y > 0 and size.Y < math.huge
        and size.Z > 0 and size.Z < math.huge,
        "Dimensions must be positive and finite"
    )

    local part = Instance.new("Part")

    part.Name = name
    part.Shape = shape
    part.Size = size
    part.CFrame = transform

    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false

    part.Material = Enum.Material.Neon
    part.Color = resolveColor(settings)
    part.Transparency = transparency

    part.Parent = getContainer()

    Debris:AddItem(part, duration)

    return part
end

-- Draws a spherical hitbox.
function Visualizer.Sphere(
    position: Vector3,
    radius: number,
    options: Options?
): Part?

    local diameter = radius * 2

    return createVisual(
        "SphereHitbox",
        Enum.PartType.Ball,
        CFrame.new(position),
        Vector3.new(diameter, diameter, diameter),
        options
    )
end

-- Draws a box using its position and rotation.
function Visualizer.Box(
    transform: CFrame,
    size: Vector3,
    options: Options?
): Part?

    return createVisual(
        "BoxHitbox",
        Enum.PartType.Block,
        transform,
        size,
        options
    )
end

-- Draws a line between two world positions.
function Visualizer.Line(
    startPosition: Vector3,
    endPosition: Vector3,
    thickness: number,
    options: Options?
): Part?

    if not canRender() then
        return nil
    end

    local distance =
        (endPosition - startPosition).Magnitude

    if distance < 0.001 then
        return nil
    end

    local midpoint =
        (startPosition + endPosition) * 0.5

    local direction =
        (endPosition - startPosition).Unit

    local up = Vector3.yAxis

    if math.abs(direction:Dot(up)) > 0.999 then
        up = Vector3.xAxis
    end

    local transform = CFrame.lookAt(
        midpoint,
        endPosition,
        up
    )

    return createVisual(
        "TrajectoryLine",
        Enum.PartType.Block,
        transform,
        Vector3.new(thickness, thickness, distance),
        options
    )
end

-- Connects sampled projectile positions.
function Visualizer.Trajectory(
    points: {Vector3},
    thickness: number,
    options: Options?
)
    if not canRender() then
        return
    end

    for index = 1, #points - 1 do
        Visualizer.Line(
            points[index],
            points[index + 1],
            thickness,
            options
        )
    end
end

-- Removes all currently displayed visuals.
function Visualizer.Clear()
    local current = container

    if current then
        current:Destroy()
        container = nil
    end
end

-- Enables or disables visualisation.
function Visualizer.SetEnabled(value: boolean)
    enabled = value

    if not enabled then
        Visualizer.Clear()
    end
end

-- Returns current rendering availability.
function Visualizer.IsEnabled(): boolean
    return canRender()
end

return table.freeze(Visualizer)
