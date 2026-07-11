# LiftLine Engineering Instructions

## Project Scope

LiftLine is an iPhone-first, portrait SwiftUI elevator dispatch game. The
player acts as a dispatcher for one elevator by selecting its target floor.
The simulation controls movement, arrival, doors, and passenger exchange.

The current implementation supports floors 1 through 8, one elevator with a
capacity of four, automatic passenger generation, and one active elevator
target at a time.

## Current Development Principles

- Implement one milestone at a time.
- Do not silently expand the requested scope.
- Explain the implementation plan before editing files.
- Report assumptions when requirements are ambiguous.
- Keep each change small enough to review and test.
- Do not rewrite unrelated files.
- Do not add speculative future architecture.

## Architecture

- Maintain one authoritative `GameState`.
- Keep `SimulationEngine` and all core simulation types independent from SwiftUI.
- Route player input through `GameViewModel` to `SimulationEngine`.
- Views render state and send destination commands; Views do not contain game rules.
- Prefer pure Swift value types for simulation models.
- Advance movement, doors, spawning, and waiting time through simulation delta time.
- Keep animation separate from simulation truth.
- Do not use animation completion callbacks as gameplay events.
- Use deterministic or injectable randomness for tests.
- Centralize configurable gameplay and timing constants.
- Rejected commands must leave the complete game state unchanged.

## Current Gameplay Model

The player selects a destination floor. The elevator then autonomously:

1. Moves one floor at a time toward the target.
2. Ignores intermediate waiting floors.
3. Opens its doors at the target.
4. Exits passengers before boarding waiting passengers.
5. Closes its doors and returns to idle at the final floor.

Only one destination may be active. Requests for the current floor or while
the elevator is busy are rejected without mutation.

## Technology Constraints

- Platform: iPhone, portrait orientation.
- Deployment target: iOS 17.6.
- Interface: SwiftUI.
- Language: Swift 5 mode with the current Xcode toolchain.
- Unit testing: Swift Testing.
- No third-party dependencies without explicit approval.
- No SwiftData until the persistence milestone.
- No SpriteKit unless explicitly requested.
- No backend, network layer, analytics, login, ads, or in-app purchases.
- No macOS or iPad-specific product support during the initial milestones.

## Testing

- Add focused tests for new core gameplay rules.
- Cover deterministic timing and random behavior where applicable.
- Verify that invalid commands do not mutate state.
- Run relevant builds and the complete test suite after implementation.
- Report all test and build results honestly.
- Preserve existing tests unless a documented requirement changes.

## Git and Repository Hygiene

- Do not commit generated build artifacts or DerivedData.
- Do not modify user-specific Xcode state.
- Do not create commits unless explicitly asked.
- Keep file and directory names clear and consistent.
- Avoid large formatting-only changes.

## Current Milestone Boundary

Until explicitly requested, do not implement:

- Hall calls or passenger-generated floor requests.
- Destination queues or multiple simultaneous targets.
- Elevator service direction or direction-aware boarding.
- Multiple elevators.
- Scoring, levels, progression, upgrades, or passenger impatience.
- Passenger abandonment.
- Persistence, offline simulation, audio, or haptics.
