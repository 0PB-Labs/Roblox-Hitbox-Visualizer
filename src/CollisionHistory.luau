--!strict
-- 0PB Labs
-- Roblox Hitbox Visualizer
-- CollisionHistory
-- MIT License

local RunService = game:GetService("RunService")

local Visualizer = require(
    script.Parent.HitboxVisualizer
)

local History = {}

export type CollisionRecord = {
    Id: number,
    Timestamp: number,
    UserId: number,
    Label: string,
    Shape: "Sphere" | "Box",
    Transform: CFrame,
    Size: Vector3,
    Hit: boolean,
}

export type Statistics = {
    Total: number,
    Hits: number,
    Misses: number,
    Accuracy: number,
}

local records: {CollisionRecord} = {}

local maxRecords = 250
local nextId = 0
local enabled = true

-- Restricts recording to Studio.
local function canRecord(): boolean
    return enabled and RunService:IsStudio()
end

-- Removes records exceeding the configured limit.
local function trimHistory()
    while #records > maxRecords do
        table.remove(records, 1)
    end
end

-- Stores a collision event.
local function addRecord(
    userId: number,
    label: string,
    shape: "Sphere" | "Box",
    transform: CFrame,
    size: Vector3,
    hit: boolean
): number?

    if not canRecord() then
        return nil
    end

    assert(#label > 0, "Label cannot be empty")

    assert(
        size.X > 0 and size.X < math.huge
        and size.Y > 0 and size.Y < math.huge
        and size.Z > 0 and size.Z < math.huge,
        "Invalid hitbox dimensions"
    )

    nextId += 1

    local record: CollisionRecord = {
        Id = nextId,
        Timestamp = os.clock(),
        UserId = userId,
        Label = label,
        Shape = shape,
        Transform = transform,
        Size = size,
        Hit = hit,
    }

    table.insert(records, table.freeze(record))

    trimHistory()

    return nextId
end

-- Records a spherical collision.
function History.RecordSphere(
    userId: number,
    label: string,
    position: Vector3,
    radius: number,
    hit: boolean
): number?

    local diameter = radius * 2

    return addRecord(
        userId,
        label,
        "Sphere",
        CFrame.new(position),
        Vector3.new(diameter, diameter, diameter),
        hit
    )
end

-- Records an oriented box collision.
function History.RecordBox(
    userId: number,
    label: string,
    transform: CFrame,
    size: Vector3,
    hit: boolean
): number?

    return addRecord(
        userId,
        label,
        "Box",
        transform,
        size,
        hit
    )
end

-- Returns all retained collision records.
function History.GetAll(): {CollisionRecord}
    return table.clone(records)
end

-- Retrieves collisions for a specific player.
function History.GetByPlayer(
    userId: number
): {CollisionRecord}

    local results: {CollisionRecord} = {}

    for _, record in ipairs(records) do
        if record.UserId == userId then
            table.insert(results, record)
        end
    end

    return results
end

-- Retrieves a record using its unique ID.
function History.GetById(
    id: number
): CollisionRecord?

    for _, record in ipairs(records) do
        if record.Id == id then
            return record
        end
    end

    return nil
end

-- Retrieves successful or unsuccessful hits.
function History.FilterByResult(
    hit: boolean
): {CollisionRecord}

    local results: {CollisionRecord} = {}

    for _, record in ipairs(records) do
        if record.Hit == hit then
            table.insert(results, record)
        end
    end

    return results
end

-- Returns the latest recorded collision.
function History.GetLatest(): CollisionRecord?
    return records[#records]
end

-- Calculates retained collision statistics.
function History.GetStatistics(
    userId: number?
): Statistics

    local total = 0
    local hits = 0

    for _, record in ipairs(records) do
        if userId == nil or record.UserId == userId then
            total += 1

            if record.Hit then
                hits += 1
            end
        end
    end

    local accuracy = 0

    if total > 0 then
        accuracy = (hits / total) * 100
    end

    return {
        Total = total,
        Hits = hits,
        Misses = total - hits,
        Accuracy = accuracy,
    }
end

-- Redraws a previously recorded hitbox.
function History.Replay(
    id: number,
    duration: number?
): boolean

    if not Visualizer.IsEnabled() then
        return false
    end

    local record = History.GetById(id)

    if not record then
        return false
    end

    local options = {
        Duration = duration or 2,
        Transparency = 0.5,
        Hit = record.Hit,
    }

    if record.Shape == "Sphere" then
        return Visualizer.Sphere(
            record.Transform.Position,
            record.Size.X / 2,
            options
        ) ~= nil
    end

    return Visualizer.Box(
        record.Transform,
        record.Size,
        options
    ) ~= nil
end

-- Configures the maximum retained history.
function History.SetLimit(limit: number)
    assert(
        limit >= 1
        and limit <= 10000
        and limit % 1 == 0,
        "History limit must be an integer from 1 to 10000"
    )

    maxRecords = limit
    trimHistory()
end

-- Returns the number of stored records.
function History.Count(): number
    return #records
end

-- Enables or pauses collision recording.
function History.SetEnabled(value: boolean)
    enabled = value
end

-- Removes records associated with one player.
function History.ClearPlayer(userId: number)
    for index = #records, 1, -1 do
        if records[index].UserId == userId then
            table.remove(records, index)
        end
    end
end

-- Clears all collision history.
function History.Clear()
    table.clear(records)
end

return table.freeze(History)
