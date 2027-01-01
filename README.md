![0PB Labs – Roblox Hitbox Visualizer](./hitbox-banner.jpg)
# Roblox Hitbox Visualizer

![Language](https://img.shields.io/badge/Language-Luau-00A2FF)
![Platform](https://img.shields.io/badge/Platform-Roblox-red)
![License](https://img.shields.io/badge/License-MIT-green)
![Status](https://img.shields.io/badge/Status-Experimental-orange)
![Modules](https://img.shields.io/badge/Modules-3-blueviolet)
![Tests](https://img.shields.io/badge/Test%20Cases-25-blue)
![Contributions](https://img.shields.io/badge/Contributions-Welcome-brightgreen)

An open-source Roblox Studio debugging toolkit for
visualising hitboxes, projectile trajectories,
collision events and moving gameplay objects.

Developed and maintained by [0PB Labs](https://github.com/0PB-Labs).

[Source Code](src) •
[Installation](#installation) •
[Interactive Demo](#interactive-demonstration) •
[Test Suite](tests) •
[Report Issues](https://github.com/0PB-Labs/Roblox-Hitbox-Visualizer/issues)

---

> [!IMPORTANT]
> This project is currently experimental.
> Three core modules, an interactive demonstration
> and 25 automated test cases have been written.
> Runtime verification and performance testing
> remain pending.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Use Cases](#use-cases)
- [Modules](#modules)
- [Repository Structure](#repository-structure)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Usage Examples](#usage-examples)
- [Visual Indicators](#visual-indicators)
- [Configuration](#configuration)
- [Interactive Demonstration](#interactive-demonstration)
- [API Reference](#api-reference)
- [Architecture](#architecture)
- [Testing](#testing)
- [Performance Considerations](#performance-considerations)
- [Known Limitations](#known-limitations)
- [Development Roadmap](#development-roadmap)
- [Contributing](#contributing)
- [Related Projects](#related-projects)
- [License](#license)

---

## Overview

Debugging hit detection can be challenging when
collision boundaries remain invisible during gameplay.

Roblox Hitbox Visualizer provides developers with
tools to inspect geometric hitboxes, track moving
objects and review previously recorded collision
events within Roblox Studio.

The toolkit aims to make gameplay debugging more
accessible through configurable visual feedback
and reusable debugging utilities.

It is designed for:

- Roblox game developers
- Gameplay programmers
- Combat system developers
- Multiplayer development teams
- Physics and projectile system developers
- Developers learning collision detection

---

## Features

### Hitbox Visualisation

- Spherical hitbox rendering
- Rotated box visualisation
- Configurable transparency
- Custom colour support
- Temporary debugging geometry
- Automatic visual cleanup
- Non-collidable visual objects

### Projectile Debugging

- Trajectory line rendering
- Sampled projectile path visualisation
- Configurable line thickness
- Directional positioning
- Vertical trajectory handling

### Collision History

- Timestamped event recording
- Unique collision identifiers
- Individual player filtering
- Successful and unsuccessful hit filtering
- Hit accuracy calculations
- Visual replay of recorded hitboxes
- Configurable storage limits

### Live Tracking

- Moving object tracking
- Rotation synchronisation
- Configurable local offsets
- Multiple simultaneous trackers
- Dynamic colour updates
- Runtime transparency controls
- Automatic target removal cleanup

### Developer Experience

- Modular architecture
- Strict Luau type annotations
- Studio-only rendering
- Interactive demonstration
- Automated test suite
- No external package dependencies

---

## Use Cases

| Application | Example |
|---|---|
| Combat systems | Inspect melee attack boundaries |
| Sports games | Visualise racket collision areas |
| Projectile systems | Review projectile movement paths |
| Ability systems | Inspect area-of-effect boundaries |
| Racing games | Debug checkpoint detection |
| Multiplayer games | Compare recorded collision events |
| NPC systems | Visualise detection ranges |
| Movement systems | Inspect dash and lunge boundaries |
| Physics systems | Investigate geometric intersections |

---

## Modules

| Module | Responsibility |
|---|---|
| [HitboxVisualizer](src/HitboxVisualizer.luau) | Geometric rendering |
| [CollisionHistory](src/CollisionHistory.luau) | Event recording and replay |
| [LiveTracker](src/LiveTracker.luau) | Moving hitbox tracking |

### HitboxVisualizer

The core rendering module provides temporary
debugging geometry for hitbox inspection.

Supported visualisations include:

- Spheres
- Oriented boxes
- Straight lines
- Sampled trajectories

Visual elements are anchored and configured
to avoid physical collisions, touch events
and spatial queries.

[View source](src/HitboxVisualizer.luau)

### CollisionHistory

Records developer-supplied collision events
for later inspection.

Each retained record includes:

- Unique event identifier
- Timestamp
- Player identifier
- Event label
- Hitbox shape
- Position and orientation
- Dimensions
- Collision result

The default history limit is 250 events.

Developers can replay individual hitbox snapshots
and calculate accuracy statistics across retained
records.

[View source](src/CollisionHistory.luau)

### LiveTracker

Provides continuous hitbox position updates for
objects moving inside Workspace.

The module uses a shared Heartbeat connection
to synchronise active tracking instances.

Tracking automatically ends when a tracked
target or its visual is removed.

[View source](src/LiveTracker.luau)

---

## Repository Structure

```text
Roblox-Hitbox-Visualizer/
├── src/
│   ├── HitboxVisualizer.luau
│   ├── CollisionHistory.luau
│   └── LiveTracker.luau
├── examples/
│   └── InteractiveDemo.server.luau
├── tests/
│   └── VisualizerTests.server.luau
├── .gitignore
├── LICENSE
└── README.md
```

| Directory | Description |
|---|---|
| `src/` | Core debugging modules |
| `examples/` | Interactive demonstration |
| `tests/` | Automated test cases |
| `LICENSE` | MIT License |
| `README.md` | Project documentation |

---

## Installation

### Requirements

- Roblox Studio
- Luau
- Basic understanding of ModuleScripts
- Access to ServerScriptService

### Clone Repository

```bash
git clone https://github.com/0PB-Labs/Roblox-Hitbox-Visualizer.git
```

### Download Repository

[Download ZIP](https://github.com/0PB-Labs/Roblox-Hitbox-Visualizer/archive/refs/heads/main.zip)

### Manual Installation

1. Download or clone this repository.
2. Open Roblox Studio.
3. Create a folder inside ServerScriptService.
4. Name the folder `HitboxToolkit`.
5. Create three ModuleScripts inside the folder.
6. Copy the corresponding source code into each ModuleScript.
7. Remove the `.luau` extension from ModuleScript names.

### Required Studio Structure

```text
ServerScriptService
└── HitboxToolkit
    ├── HitboxVisualizer
    ├── CollisionHistory
    └── LiveTracker
```

CollisionHistory and LiveTracker require
HitboxVisualizer to exist in the same folder.

---

## Quick Start

Create a server Script inside ServerScriptService.

```lua
local Toolkit =
    game.ServerScriptService.HitboxToolkit

local Visualizer = require(
    Toolkit.HitboxVisualizer
)

Visualizer.Sphere(
    Vector3.new(0, 5, 0),
    4,
    {
        Duration = 5,
        Transparency = 0.5,
        Hit = true,
    }
)
```

Expected behaviour:

- A green sphere appears at the specified position.
- The sphere has a radius of four studs.
- The sphere is removed automatically after five seconds.

Examples are pending runtime verification.

---

## Usage Examples

### Spherical Hitbox

```lua
local Visualizer = require(
    game.ServerScriptService
        .HitboxToolkit.HitboxVisualizer
)

Visualizer.Sphere(
    Vector3.new(0, 5, 0),
    5,
    {
        Duration = 3,
        Hit = true,
    }
)
```

### Rotated Box Hitbox

```lua
local Visualizer = require(
    game.ServerScriptService
        .HitboxToolkit.HitboxVisualizer
)

local transform =
    CFrame.new(0, 5, 0)
    * CFrame.Angles(0, math.rad(45), 0)

Visualizer.Box(
    transform,
    Vector3.new(8, 5, 4),
    {
        Duration = 5,
        Transparency = 0.6,
        Hit = false,
    }
)
```

### Projectile Trajectory

```lua
local Visualizer = require(
    game.ServerScriptService
        .HitboxToolkit.HitboxVisualizer
)

local points = {
    Vector3.new(0, 5, 0),
    Vector3.new(5, 9, 0),
    Vector3.new(10, 11, 0),
    Vector3.new(15, 9, 0),
    Vector3.new(20, 5, 0),
}

Visualizer.Trajectory(
    points,
    0.15,
    {
        Duration = 5,
        Color = Color3.fromRGB(55, 170, 255),
        Transparency = 0.2,
    }
)
```

### Recording Collision Events

```lua
local History = require(
    game.ServerScriptService
        .HitboxToolkit.CollisionHistory
)

local recordId = History.RecordSphere(
    12345,
    "MeleeAttack",
    Vector3.new(0, 5, 0),
    4,
    true
)

if recordId then
    print("Recorded collision:", recordId)
end
```

### Replaying Collision Events

```lua
local History = require(
    game.ServerScriptService
        .HitboxToolkit.CollisionHistory
)

local record = History.GetLatest()

if record then
    History.Replay(record.Id, 5)
end
```

### Monitoring Accuracy

```lua
local History = require(
    game.ServerScriptService
        .HitboxToolkit.CollisionHistory
)

local stats = History.GetStatistics()

print("Total:", stats.Total)
print("Hits:", stats.Hits)
print("Misses:", stats.Misses)
print("Accuracy:", stats.Accuracy)
```

### Tracking Moving Objects

Create a BasePart named `TestTarget` inside Workspace.

```lua
local Tracker = require(
    game.ServerScriptService
        .HitboxToolkit.LiveTracker
)

local target = workspace:WaitForChild("TestTarget")

if target:IsA("BasePart") then

    local id = Tracker.TrackBox(
        target,
        Vector3.new(6, 6, 6),
        {
            Duration = 30,
            Transparency = 0.5,
            Offset = CFrame.new(0, 2, 0),
        }
    )

    if id then
        print("Tracking ID:", id)
    end
end
```

### Updating Tracking Colours

```lua
local Tracker = require(
    game.ServerScriptService
        .HitboxToolkit.LiveTracker
)

local target = workspace:WaitForChild("TestTarget")

if target:IsA("BasePart") then

    local id = Tracker.TrackSphere(
        target,
        3,
        {Duration = 15}
    )

    if id then
        Tracker.SetResult(id, true)

        task.wait(2)

        Tracker.SetResult(id, false)

        task.wait(2)

        Tracker.Stop(id)
    end
end
```

---

## Visual Indicators

| Colour | Purpose | RGB |
|---|---|---|
| 🟢 Green | Successful collision | 45, 230, 120 |
| 🔴 Red | Unsuccessful collision | 255, 65, 65 |
| 🟠 Orange | Neutral hitbox | 255, 95, 25 |
| 🔵 Blue | Demonstration projectile | 55, 170, 255 |

Custom colours can be supplied through the
visualisation configuration.

The toolkit displays collision results supplied
by the integrating developer.

---

## Configuration

### Visualisation Settings

| Parameter | Type | Default |
|---|---|---|
| Duration | number | 0.5 seconds |
| Transparency | number | 0.65 |
| Color | Color3 | Automatic |
| Hit | boolean | Neutral |

### Live Tracking Settings

| Parameter | Type | Default |
|---|---|---|
| Duration | number | 60 seconds |
| Transparency | number | 0.65 |
| Offset | CFrame | Identity |
| Color | Color3 | Automatic |
| Hit | boolean | Neutral |

### Collision History Settings

| Parameter | Value |
|---|---|
| Default capacity | 250 records |
| Minimum capacity | 1 record |
| Maximum capacity | 10,000 records |
| Default replay duration | 2 seconds |

### Custom History Capacity

```lua
local History = require(
    game.ServerScriptService
        .HitboxToolkit.CollisionHistory
)

History.SetLimit(500)
```

### Disabling Debugging

```lua
local Toolkit =
    game.ServerScriptService.HitboxToolkit

local Visualizer = require(Toolkit.HitboxVisualizer)
local History = require(Toolkit.CollisionHistory)
local Tracker = require(Toolkit.LiveTracker)

Tracker.SetEnabled(false)
Visualizer.SetEnabled(false)
History.SetEnabled(false)
```

---

## Interactive Demonstration

The repository includes a standalone demonstration
designed for an isolated Roblox Studio experience.

[View demonstration script](examples/InteractiveDemo.server.luau)

### Demonstration Features

- Interactive testing station
- Animated projectile movement
- Alternating hit and miss scenarios
- Geometric collision calculations
- Live projectile tracking
- Recorded hitbox replay
- Floating accuracy statistics
- Colour-coded visual feedback

### Installation

1. Create a blank Baseplate experience.
2. Install all three core modules.
3. Create a server Script inside ServerScriptService.
4. Name it `InteractiveDemo`.
5. Copy the demonstration source into the Script.
6. Start a Studio play session.
7. Approach the testing station.

### Intended Controls

| Platform | Interaction |
|---|---|
| Keyboard | E |
| Gamepad | Button X |
| Mobile | Touch interaction prompt |

### Expected Behaviour

The demonstration alternates between successful
and unsuccessful projectile collision scenarios.

Each test should update:

- Target colour
- Projectile visualisation
- Collision history
- Successful hit count
- Missed hit count
- Accuracy percentage

Runtime and device validation remain pending.

---

## API Reference

### HitboxVisualizer

| Method | Description |
|---|---|
| `Sphere()` | Creates spherical debugging geometry |
| `Box()` | Creates oriented box geometry |
| `Line()` | Draws a line between positions |
| `Trajectory()` | Connects sampled trajectory points |
| `Clear()` | Removes active visualisations |
| `SetEnabled()` | Enables or disables rendering |
| `IsEnabled()` | Returns rendering availability |

### CollisionHistory

| Method | Description |
|---|---|
| `RecordSphere()` | Records a sphere event |
| `RecordBox()` | Records a box event |
| `GetAll()` | Returns retained records |
| `GetByPlayer()` | Filters records by player |
| `GetById()` | Retrieves a specific event |
| `FilterByResult()` | Filters hits or misses |
| `GetLatest()` | Retrieves the newest event |
| `GetStatistics()` | Calculates retained statistics |
| `Replay()` | Redraws a recorded hitbox |
| `SetLimit()` | Configures storage capacity |
| `Count()` | Returns retained event count |
| `SetEnabled()` | Controls recording |
| `ClearPlayer()` | Removes individual player records |
| `Clear()` | Removes all records |

### LiveTracker

| Method | Description |
|---|---|
| `TrackSphere()` | Creates a tracked sphere |
| `TrackBox()` | Creates a tracked box |
| `SetOffset()` | Updates the local offset |
| `SetColor()` | Changes tracking colour |
| `SetResult()` | Updates collision indication |
| `SetTransparency()` | Changes transparency |
| `IsTracking()` | Checks tracker availability |
| `Count()` | Returns active tracker count |
| `Stop()` | Stops an individual tracker |
| `StopTarget()` | Stops trackers for one target |
| `StopAll()` | Removes all trackers |
| `SetEnabled()` | Controls live tracking |
| `IsEnabled()` | Returns tracking availability |

---

## Architecture

### Module Dependencies

```mermaid
flowchart TD
    A[Developer Scripts] --> B[HitboxVisualizer]
    A --> C[CollisionHistory]
    A --> D[LiveTracker]
    C --> B
    D --> B
    B --> E[Workspace Debug Geometry]
    D --> F[RunService Heartbeat]
    B --> G[Debris Cleanup]
```

### Design Principles

#### Modularity

The rendering module can be integrated independently.
History and live tracking extend its functionality.

#### Maintainability

Descriptive function names and type annotations
support future development and maintenance.

#### Configurability

Developers can customise visual appearance,
recording limits, tracking offsets and lifetimes.

#### Debugging Isolation

Rendering and recording operations are restricted
to Roblox Studio through runtime checks.

---

## Testing

The repository includes 25 automated test cases
covering all three core modules.

[View automated test suite](tests/VisualizerTests.server.luau)

### Test Coverage Overview

| Module | Test Cases | Execution Status |
|---|---:|---|
| HitboxVisualizer | 10 | Pending |
| CollisionHistory | 8 | Pending |
| LiveTracker | 7 | Pending |
| **Total** | **25** | **Pending** |

### HitboxVisualizer Tests

- Rendering availability
- Sphere creation
- Box creation
- Collision isolation
- Custom colours
- Custom transparency
- Invalid radius rejection
- Zero-length line handling
- Vertical trajectory handling
- Automatic cleanup

### CollisionHistory Tests

- Empty history handling
- Sphere recording
- Box recording
- Individual player filtering
- Accuracy calculations
- Storage capacity limits
- Collision replay
- Disabled recording

### LiveTracker Tests

- Sphere tracking
- Box tracking
- Simultaneous tracking
- Position synchronisation
- Result colour updates
- Tracking cleanup
- Removed target cleanup

### Running Tests

1. Create an isolated Roblox Studio experience.
2. Install the core modules.
3. Disable any interactive demonstration scripts.
4. Create a server Script inside ServerScriptService.
5. Copy the automated test suite into the Script.
6. Start a Studio play session.
7. Review the Output window.

The test runner reports individual assertions,
total tests, passed tests, failures and pass rate.

> [!NOTE]
> These figures represent written test cases.
> Successful execution and measured code coverage
> have yet to be established.

---

## Performance Considerations

The toolkit incorporates several measures intended
to manage debugging overhead.

- Shared update connection for live trackers
- Automatic removal of expired geometry
- Configurable collision history limits
- Disabled physical collision behaviour
- Cleanup of removed tracking targets
- Studio-only rendering restrictions

Developers should consider the number of active
visualisations, trajectory segments and retained
collision events when configuring debugging sessions.

Large numbers of temporary objects may affect
simulation performance.

Performance benchmarks remain pending.

---

## Known Limitations

- Runtime verification remains pending.
- Physical device testing remains pending.
- Performance measurements are unavailable.
- Collision results must be supplied by developers.
- Trajectory rendering requires sampled positions.
- Live tracking currently supports BasePart targets.
- Replay displays recorded geometric snapshots.
- Full gameplay replay is not included.
- History is stored in memory.
- History does not persist between sessions.
- Large history limits may increase processing costs.
- A standalone Studio plugin interface is not included.

---

## Development Roadmap

### Phase 1 — Core Implementation

- [x] Sphere visualisation
- [x] Oriented box visualisation
- [x] Projectile trajectory rendering
- [x] Configurable visual settings
- [x] Collision history
- [x] Hitbox replay
- [x] Live object tracking
- [x] Automatic cleanup
- [x] Interactive demonstration
- [x] Initial documentation

### Phase 2 — Quality Assurance

- [x] Initial automated test suite
- [x] Rendering test cases
- [x] Collision history test cases
- [x] Live tracking test cases
- [ ] Runtime verification
- [ ] Multiplayer integration testing
- [ ] Mobile device testing
- [ ] Console testing
- [ ] Performance benchmarking
- [ ] Memory usage analysis

### Phase 3 — Developer Experience

- [ ] Contribution guidelines
- [ ] Bug reporting templates
- [ ] Feature request templates
- [ ] Demonstration recordings
- [ ] Installation improvements
- [ ] Continuous integration
- [ ] Versioned releases

### Phase 4 — Potential Extensions

- [ ] Roblox Studio plugin interface
- [ ] Wireframe hitbox rendering
- [ ] Capsule hitbox visualisation
- [ ] Collision timeline
- [ ] Interactive replay controls
- [ ] Collision data export
- [ ] Real-time debugging dashboard
- [ ] Custom visualisation presets
- [ ] Model and attachment tracking
- [ ] Performance monitoring tools

Development priorities may change based on
testing and community feedback.

---

## Contributing

Community contributions are welcome.

Developers can contribute by:

- Reporting unexpected behaviour.
- Improving documentation.
- Expanding automated test coverage.
- Suggesting additional visualisation tools.
- Improving rendering performance.
- Testing different development environments.
- Providing reproducible bug reports.

### Getting Started

1. Fork the repository.
2. Create a dedicated branch.
3. Implement your changes.
4. Test relevant functionality.
5. Update documentation.
6. Submit a pull request.

Please maintain consistent formatting, descriptive
function names and appropriate type annotations.

[Report an Issue](https://github.com/0PB-Labs/Roblox-Hitbox-Visualizer/issues)

[View Pull Requests](https://github.com/0PB-Labs/Roblox-Hitbox-Visualizer/pulls)

---

## Related Projects

### Luau Multiplayer Toolkit

A complementary collection of multiplayer gameplay
modules developed by 0PB Labs.

Includes:

- Ability management
- Cooldown tracking
- Geometric hit detection
- Movement and stamina systems
- Cross-platform input handling

Developers can combine geometric collision results
from Luau Multiplayer Toolkit with the debugging
visualisations provided by this repository.

[Explore Luau Multiplayer Toolkit](https://github.com/0PB-Labs/Luau-Multiplayer-Toolkit)

---

## License

Distributed under the MIT License.

The license permits use, modification and
distribution, including commercial use,
subject to its terms.

See [LICENSE](LICENSE) for complete details.

---

## Maintainer

### 0PB Labs

Independent software development focused on reusable
gameplay systems, debugging utilities and open-source
developer resources.

- **GitHub:** [@0PB-Labs](https://github.com/0PB-Labs)
- **Repository:** [Roblox Hitbox Visualizer](https://github.com/0PB-Labs/Roblox-Hitbox-Visualizer)
- **Primary Language:** Luau
- **Development Platform:** Roblox Studio
- **License:** MIT

---

## Support the Project

If you find this toolkit useful, consider:

- Starring the repository.
- Sharing it with other developers.
- Reporting unexpected behaviour.
- Suggesting improvements.
- Contributing code or documentation.

---

**Developed and maintained by 0PB Labs.**

Built for the Roblox development community.
