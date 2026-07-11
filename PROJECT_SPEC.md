# LiftLine Project Specification

## 1. Product Definition

LiftLine is a minimalist, iPhone-first elevator dispatch game. Passengers
appear on floors with visible destinations. The player acts as a dispatcher by
selecting the next target floor for one elevator.

The simulation, rather than the player, controls movement, arrival, doors, and
passenger exchange. The experience is intentionally focused on operating one
small transportation system rather than managing a business simulation.

## 2. Current Core Loop

1. Passengers appear automatically on floors 1 through 8.
2. Each waiting passenger displays a destination floor.
3. The player selects one target floor while the elevator is idle.
4. The elevator moves one floor at a time to that target.
5. Intermediate floors are passed without stopping.
6. At the target, the elevator opens its doors automatically.
7. Destination passengers exit before eligible waiting passengers board.
8. The doors close automatically and the elevator becomes idle at that floor.
9. The player selects the next target.

## 3. Current Product Scope

- iPhone, portrait orientation.
- SwiftUI interface and pure Swift simulation core.
- Floors 1 through 8.
- One elevator with capacity four.
- One active player-selected target.
- Automatic movement and door lifecycle.
- Automatic passenger generation.
- Waiting, riding, and delivered passenger states.
- Delivered count, waiting count, average waiting time, and elevator load.
- Deterministic random and simulation-time testing.
- No network or third-party dependencies.

## 4. Architecture

The application uses one authoritative `GameState`.

```text
User input
  -> GameViewModel
  -> SimulationEngine
  -> GameState
  -> SwiftUI rendering
```

- `SimulationEngine` validates commands and owns explicit state transitions.
- SwiftUI Views send floor selections and render authoritative state.
- Core simulation files do not import SwiftUI.
- Simulation delta time drives movement, doors, spawning, and waiting time.
- Animation never determines gameplay state.
- `RandomSource` is injectable for deterministic tests.
- Invalid or rejected commands leave the complete state unchanged.

## 5. Current Rules

1. A destination is accepted only while the elevator is idle and running.
2. Requests for the current floor, invalid floors, or a busy elevator are rejected.
3. Only one target may be active.
4. The elevator advances exactly one floor per configured movement interval.
5. The elevator stops only at the selected target.
6. Opening, open-hold, and closing phases use configured simulation durations.
7. Passenger exchange occurs once when the door becomes fully open.
8. Exiting occurs before boarding.
9. Elevator occupancy cannot exceed capacity.
10. Passenger origins and destinations must differ.
11. Waiting time accumulates only while a passenger is waiting.
12. Paused simulation time does not advance.
13. The elevator remains at its final floor after completing service.

## 6. Completed Milestones

### Step 1: Static Interface

- Added the portrait SwiftUI building, shaft, elevator, passenger placeholders,
  HUD, and initial controls.

### Step 2: Pure Swift Simulation Core

- Added `GameState`, `BuildingState`, `ElevatorState`, `PlayerCommand`,
  `SimulationEngine`, and deterministic command handling.
- Established complete-state immutability for rejected commands.

### Step 3: Interface and Core Integration

- Added `GameViewModel`, command forwarding, state-driven rendering, HUD
  updates, and SwiftUI animation.

### Step 4: Passenger Lifecycle

- Added `Passenger` with waiting, riding, and delivered states.
- Added deterministic debug spawning, capacity enforcement, boarding, delivery,
  and exit-before-board behavior.

### Step 4.1: Waiting Passenger Visualization

- Limited individually rendered waiting passengers per floor.
- Added `+N` overflow display without removing passengers from `GameState`.
- Added the deterministic debug route from floor 6 to floor 2.

### Step 5: Autonomous Simulation Timeline

- Added automatic passenger generation and injectable `RandomSource`.
- Added deterministic random coverage, delta-time advancement, waiting-time
  accumulation, and pause/resume behavior.

### Step 5.1: Elevator Passenger Visualization

- Added `ElevatorPassengerManifest` derived from authoritative state.
- Added riding-passenger destinations inside the car and load accessibility information.

### Step 6A: Single Elevator Autonomous Dispatch

- Replaced manual movement and door controls with floor selection.
- Added target-floor state and moving-up/moving-down phases.
- Added timed automatic movement, arrival, opening, open-hold, and closing phases.
- Added automatic passenger exchange at fully open doors.
- Established single-target, no-intermediate-stop behavior.
- Kept the elevator at its final floor after service completes.

## 7. Future Roadmap

The following systems are not implemented:

- Hall calls and passenger-generated floor requests.
- Elevator service direction and direction-aware boarding.
- Destination queues and multiple simultaneous targets.
- Multiple elevators.
- Scoring and level systems.
- Passenger impatience and abandonment.
- Progression and persistence.

Future work must be introduced as explicit milestones and must preserve the
authoritative-state, deterministic-simulation architecture.

## 8. Technical Constraints

- Swift and SwiftUI on iPhone.
- iOS 17.6 deployment target and Swift 5 language mode.
- Portrait-first interface.
- Swift Testing for simulation coverage.
- Apple frameworks only unless a dependency is explicitly approved.
- No SwiftData, SpriteKit, backend, networking, analytics, accounts, ads, or
  in-app purchases in the current implementation.
