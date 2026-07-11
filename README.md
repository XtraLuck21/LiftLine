# LiftLine

LiftLine is a minimalist iPhone elevator dispatch game built with Swift and
SwiftUI. The player selects a destination floor for one elevator; the pure
Swift simulation controls movement, doors, and passenger exchange.

## Current Features

- Portrait interface with floors 1 through 8 and one elevator shaft.
- Floor-selection controls for single-target autonomous dispatch.
- Timed floor-by-floor movement and automatic door lifecycle.
- Automatic passenger generation with deterministic random testing.
- Waiting, riding, and delivered passenger states.
- Exit-before-board exchange with an elevator capacity of four.
- Waiting-passenger overflow display and riding-passenger manifest.
- Delivered, waiting, average-wait, current-floor, target, status, and load HUD values.
- Pause/resume and deterministic passenger spawns in debug builds.

The elevator does not stop at intermediate floors. It services only the
player-selected target, then remains at that floor after its doors close.

## Architecture

LiftLine maintains one authoritative `GameState`:

```text
SwiftUI input -> GameViewModel -> SimulationEngine -> GameState -> SwiftUI rendering
```

The simulation core is independent from SwiftUI. Movement, door transitions,
passenger spawning, waiting time, and passenger exchange advance through
simulation delta time. SwiftUI animation visualizes state but does not control it.

## Requirements

- macOS
- Xcode 26 or later
- iOS 17.6 or later simulator
- Swift 5 language mode

## Run the App

1. Open `LiftLine.xcodeproj`.
2. Select the `LiftLine` scheme and an iPhone Simulator.
3. Press `Command + R`.

## Run Tests

Press `Command + U` in Xcode, or run:

```bash
xcodebuild -project LiftLine.xcodeproj -scheme LiftLine \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

Core gameplay tests use Swift Testing. UI launch coverage uses XCTest.

## Documentation

- `PROJECT_SPEC.md`: current product scope, completed milestones, and roadmap.
- `AGENTS.md`: engineering and scope constraints for coding agents.
- `Docs/DECISIONS.md`: accepted architecture and product decisions.

## Not Implemented

Hall calls, passenger-generated requests, service direction, destination
queues, multiple elevators, scoring, levels, passenger impatience or
abandonment, and persistence are outside the current implementation.
