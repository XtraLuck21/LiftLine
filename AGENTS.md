# LiftLine Engineering Instructions

## Project Scope

LiftLine is an iPhone-first elevator transportation and dispatch game.

The initial product is a portrait SwiftUI app in which the player manually
operates one elevator and transports simple passenger symbols between floors.

## Current Development Principles

- Implement one milestone at a time.
- Do not silently expand the requested scope.
- Explain the implementation plan before editing files.
- Report assumptions when requirements are ambiguous.
- Keep each change small enough to review and test.
- Do not rewrite unrelated files.
- Do not add speculative future architecture.

## Architecture

- Keep core simulation logic independent from SwiftUI.
- Core simulation files must not import SwiftUI.
- Views render state and send commands; Views do not contain game rules.
- Maintain one authoritative GameState.
- Prefer pure Swift value types for simulation models.
- Keep animation separate from simulation truth.
- Do not use animation completion callbacks as the source of gameplay state.
- Use deterministic or injectable randomness for tests.
- Centralize configurable gameplay constants.

## Technology Constraints

- Platform: iPhone.
- Interface: SwiftUI.
- Language: Swift.
- Unit testing: Swift Testing.
- No third-party dependencies without explicit approval.
- Do not add SwiftData until the persistence milestone.
- Do not add SpriteKit until explicitly requested.
- Do not add a backend, network layer, analytics, login, ads, or in-app purchases.
- Do not add macOS or iPad-specific support during the initial milestones.

## Testing

- Add tests for new core gameplay rules.
- Invalid commands must not mutate state.
- Run the relevant build and test commands after implementation.
- Report all test and build results honestly.
- Do not claim success without actually running the available checks.
- Preserve existing tests unless a documented requirement changes.

## Git and Repository Hygiene

- Do not commit generated build artifacts.
- Do not modify user-specific Xcode state.
- Do not commit DerivedData.
- Do not create commits unless explicitly asked.
- Keep file names and directory names clear and consistent.
- Avoid large formatting-only changes.

## Current Milestone Boundary

Until explicitly instructed otherwise:

- Do not implement persistence.
- Do not implement automatic elevator scheduling.
- Do not implement multiple elevators.
- Do not implement progression or upgrades.
- Do not implement offline simulation.
- Do not implement audio or haptics.