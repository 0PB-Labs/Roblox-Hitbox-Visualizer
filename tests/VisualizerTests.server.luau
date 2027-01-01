--!strict
-- 0PB Labs
-- Roblox Hitbox Visualizer
-- Automated Test Suite
-- Run in an isolated Roblox Studio test environment.

local RunService = game:GetService("RunService")
local ServerScriptService =
    game:GetService("ServerScriptService")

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

local passed = 0
local failed = 0

local function test(
    name: string,
    callback: () -> ()
)
    local success, message = pcall(callback)

    if success then
        passed += 1
        print("[PASS]", name)
    else
        failed += 1
        warn("[FAIL]", name, message)
    end
end

local origin = Vector3.new(0, 10, 0)

-- Prepare isolated test state.
Visualizer.SetEnabled(true)
History.SetEnabled(true)
Tracker.SetEnabled(true)

Tracker.StopAll()
Visualizer.Clear()
History.Clear()
History.SetLimit(250)

-- Create a temporary tracking target.
local target = Instance.new("Part")
target.Name = "VisualizerTestTarget"
target.Size = Vector3.new(2, 2, 2)
target.Position = origin
target.Anchored = true
target.CanCollide = false
target.Transparency = 1
target.Parent = workspace

-- ==========================================
-- HITBOX VISUALIZER TESTS
-- ==========================================

test("01 - Visualizer enabled", function()
    assert(Visualizer.IsEnabled())
end)

test("02 - Sphere creation", function()
    local sphere = Visualizer.Sphere(origin, 3)

    assert(sphere ~= nil)
    assert(sphere.Shape == Enum.PartType.Ball)
    assert(sphere.Size == Vector3.new(6, 6, 6))
end)

test("03 - Box creation", function()
    local size = Vector3.new(4, 5, 6)

    local box = Visualizer.Box(
        CFrame.new(origin),
        size
    )

    assert(box ~= nil)
    assert(box.Size == size)
end)

test("04 - Collision isolation", function()
    local part = Visualizer.Sphere(origin, 2)

    assert(part ~= nil)
    assert(part.Anchored)
    assert(not part.CanCollide)
    assert(not part.CanTouch)
    assert(not part.CanQuery)
end)

test("05 - Custom colour", function()
    local color = Color3.fromRGB(255, 100, 25)

    local part = Visualizer.Sphere(
        origin,
        2,
        {Color = color}
    )

    assert(part ~= nil)
    assert(part.Color == color)
end)

test("06 - Custom transparency", function()
    local part = Visualizer.Sphere(
        origin,
        2,
        {Transparency = 0.5}
    )

    assert(part ~= nil)
    assert(part.Transparency == 0.5)
end)

test("07 - Invalid radius rejection", function()
    local success = pcall(function()
        Visualizer.Sphere(origin, -5)
    end)

    assert(not success)
end)

test("08 - Zero-length line rejection", function()
    local line = Visualizer.Line(
        origin,
        origin,
        0.1
    )

    assert(line == nil)
end)

test("09 - Vertical trajectory line", function()
    local line = Visualizer.Line(
        origin,
        origin + Vector3.new(0, 10, 0),
        0.1
    )

    assert(line ~= nil)
    assert(math.abs(line.Size.Z - 10) < 0.001)
end)

test("10 - Automatic visual cleanup", function()
    local part = Visualizer.Sphere(
        origin,
        2,
        {Duration = 0.1}
    )

    assert(part ~= nil)

    task.wait(0.5)

    assert(part.Parent == nil)
end)

-- ==========================================
-- COLLISION HISTORY TESTS
-- ==========================================

test("11 - Empty history", function()
    History.Clear()

    assert(History.Count() == 0)
    assert(History.GetLatest() == nil)
end)

test("12 - Sphere recording", function()
    History.Clear()

    local id = History.RecordSphere(
        101,
        "TestSphere",
        origin,
        3,
        true
    )

    assert(id ~= nil)
    assert(History.Count() == 1)

    local record = History.GetById(id)

    assert(record ~= nil)
    assert(record.Shape == "Sphere")
    assert(record.Hit == true)
end)

test("13 - Box recording", function()
    History.Clear()

    local id = History.RecordBox(
        102,
        "TestBox",
        CFrame.new(origin),
        Vector3.new(5, 5, 5),
        false
    )

    assert(id ~= nil)

    local record = History.GetById(id)

    assert(record ~= nil)
    assert(record.Shape == "Box")
    assert(record.Hit == false)
end)

test("14 - Player filtering", function()
    History.Clear()

    History.RecordSphere(101, "A", origin, 2, true)
    History.RecordSphere(102, "B", origin, 2, false)

    local results = History.GetByPlayer(101)

    assert(#results == 1)
    assert(results[1].UserId == 101)
end)

test("15 - Accuracy calculation", function()
    History.Clear()

    History.RecordSphere(101, "A", origin, 2, true)
    History.RecordSphere(101, "B", origin, 2, false)

    local stats = History.GetStatistics()

    assert(stats.Total == 2)
    assert(stats.Hits == 1)
    assert(stats.Misses == 1)
    assert(stats.Accuracy == 50)
end)

test("16 - History capacity limit", function()
    History.Clear()
    History.SetLimit(3)

    for index = 1, 10 do
        History.RecordSphere(
            index,
            "CapacityTest",
            origin,
            2,
            true
        )
    end

    local results = History.GetAll()

    History.SetLimit(250)

    assert(#results == 3)
    assert(results[1].UserId == 8)
    assert(results[3].UserId == 10)
end)

test("17 - Collision replay", function()
    History.Clear()

    local id = History.RecordSphere(
        101,
        "ReplayTest",
        origin,
        3,
        true
    )

    assert(id ~= nil)
    assert(History.Replay(id, 0.5))
end)

test("18 - Disabled recording", function()
    History.Clear()
    History.SetEnabled(false)

    local id = History.RecordSphere(
        101,
        "Disabled",
        origin,
        2,
        true
    )

    History.SetEnabled(true)

    assert(id == nil)
    assert(History.Count() == 0)
end)

-- ==========================================
-- LIVE TRACKER TESTS
-- ==========================================

test("19 - Sphere tracking", function()
    Tracker.StopAll()

    local id = Tracker.TrackSphere(target, 3)

    assert(id ~= nil)
    assert(Tracker.IsTracking(id))

    Tracker.Stop(id)
end)

test("20 - Box tracking", function()
    Tracker.StopAll()

    local id = Tracker.TrackBox(
        target,
        Vector3.new(4, 4, 4)
    )

    assert(id ~= nil)
    assert(Tracker.IsTracking(id))

    Tracker.Stop(id)
end)

test("21 - Simultaneous tracking", function()
    Tracker.StopAll()

    Tracker.TrackSphere(target, 2)
    Tracker.TrackSphere(target, 3)
    Tracker.TrackBox(target, Vector3.new(4, 4, 4))

    assert(Tracker.Count() == 3)

    Tracker.StopAll()
end)

test("22 - Position synchronisation", function()
    Tracker.StopAll()
    Visualizer.Clear()

    local id = Tracker.TrackBox(
        target,
        Vector3.new(2, 2, 2)
    )

    assert(id ~= nil)

    target.Position = Vector3.new(10, 15, 5)

    RunService.Heartbeat:Wait()
    RunService.Heartbeat:Wait()

    local folder = workspace:FindFirstChild(
        "_0PB_HitboxVisualizer"
    )

    assert(folder ~= nil)

    local visual = folder:FindFirstChild("TrackedBox")

    assert(visual ~= nil and visual:IsA("BasePart"))
    assert((visual.Position - target.Position).Magnitude < 0.01)

    Tracker.StopAll()
end)

test("23 - Result colour updates", function()
    Tracker.StopAll()
    Visualizer.Clear()

    local id = Tracker.TrackSphere(target, 2)

    assert(id ~= nil)
    assert(Tracker.SetResult(id, true))

    local folder = workspace:FindFirstChild(
        "_0PB_HitboxVisualizer"
    )

    assert(folder ~= nil)

    local visual = folder:FindFirstChild("TrackedSphere")

    assert(visual ~= nil and visual:IsA("BasePart"))
    assert(visual.Color == Color3.fromRGB(45, 230, 120))

    assert(Tracker.SetResult(id, false))
    assert(visual.Color == Color3.fromRGB(255, 65, 65))

    Tracker.StopAll()
end)

test("24 - Tracking cleanup", function()
    Tracker.StopAll()

    local id = Tracker.TrackSphere(target, 2)

    assert(id ~= nil)

    Tracker.Stop(id)

    assert(not Tracker.IsTracking(id))
    assert(Tracker.Count() == 0)
end)

test("25 - Removed target cleanup", function()
    Tracker.StopAll()

    local temporary = target:Clone()
    temporary.Parent = workspace

    local id = Tracker.TrackSphere(temporary, 2)

    assert(id ~= nil)

    temporary:Destroy()

    RunService.Heartbeat:Wait()
    RunService.Heartbeat:Wait()

    assert(Tracker.Count() == 0)
    assert(not Tracker.IsTracking(id))
end)

-- ==========================================
-- FINAL CLEANUP
-- ==========================================

Tracker.StopAll()
Visualizer.Clear()
History.Clear()
History.SetLimit(250)
History.SetEnabled(true)

target:Destroy()

-- ==========================================
-- TEST RESULTS
-- ==========================================

local total = passed + failed

print("====================================")
print("0PB LABS - VISUALIZER TEST RESULTS")
print("====================================")
print("Total tests:", total)
print("Passed:", passed)
print("Failed:", failed)

if total > 0 then
    print(
        "Pass rate:",
        string.format("%.1f%%", passed / total * 100)
    )
end

print("====================================")

if failed > 0 then
    error("One or more visualizer tests failed")
end

print("All scheduled tests passed.")
