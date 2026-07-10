# Architecture and Product Decisions

## DEC-001: iPhone-First

Status: Accepted

LiftLine will initially support iPhone portrait layout only.

Reason:

The building and elevator layout naturally fits a vertical phone screen. Limiting the first version to iPhone reduces layout and testing complexity.

## DEC-002: SwiftUI Before SpriteKit

Status: Accepted

The initial implementation will use SwiftUI views and animations.

Reason:

The MVP contains floors, lines, numbers, passenger symbols, and one elevator. SwiftUI is sufficient for this scope.

Reconsider when:

- Passenger count becomes large
- Animation performance becomes difficult to maintain
- Camera movement is required
- Particle effects become important
- Scene rendering becomes too complex for SwiftUI

## DEC-003: Simulation Independent from UI

Status: Accepted

Gameplay rules will live in a pure Swift simulation layer.

Reason:

The simulation must be testable without depending on SwiftUI, animations, view lifecycle, or simulator timing.

## DEC-004: No Persistence During Early Development

Status: Accepted

SwiftData will not be added until the simulation, passenger flow, and scoring systems are stable.

Reason:

Persistence should not increase complexity during early gameplay development.

## DEC-005: Manual Elevator Controls First

Status: Accepted

The first playable version will use four controls:

- Up
- Down
- Open
- Close

Reason:

Manual controls validate the basic mechanical interaction before automatic routing or multi-elevator dispatch is introduced.

## DEC-006: No Third-Party Dependencies

Status: Accepted

The MVP will use Apple frameworks only.

Reason:

Swift, SwiftUI, and Swift Testing provide everything required for the initial version.

## DEC-007: One Authoritative Game State

Status: Accepted

The application will maintain one authoritative `GameState`.

Reason:

The UI and simulation must not maintain separate versions of elevator, passenger, or score data.

## DEC-008: Animation Does Not Control Game Logic

Status: Accepted

Animations will visualize state changes but will not define gameplay state.

Reason:

Game logic must remain correct even when animations are interrupted, disabled, or delayed.

## DEC-009: Deterministic Testing

Status: Accepted

Random passenger generation will use an injectable random source.

Reason:

Tests must be able to reproduce the same passenger sequences and simulation results.