# Architecture and Product Decisions

## DEC-001: iPhone-First Portrait Interface

Status: Accepted

LiftLine targets iPhone portrait layouts. The building and elevator naturally
fit a vertical screen, and the limited platform scope keeps layout and testing
focused.

## DEC-002: SwiftUI Rendering

Status: Accepted

The interface uses SwiftUI Views and animations. The current floors, symbols,
HUD, controls, and single elevator do not require SpriteKit.

## DEC-003: Simulation Independent from UI

Status: Accepted

Gameplay rules live in a pure Swift simulation layer. Core behavior must be
testable without SwiftUI, animation timing, View lifecycle, or simulator timing.

## DEC-004: Persistence Deferred

Status: Accepted

The current game state is transient. SwiftData and other persistence mechanisms
remain deferred until persistence is introduced as an explicit milestone.

## DEC-005: Manual Elevator Controls First

Status: Superseded by DEC-010

Early milestones used UP, DOWN, OPEN, and CLOSE controls to validate movement,
doors, and passenger exchange. Step 6A removed those player controls in favor
of destination-floor selection.

## DEC-006: No Third-Party Dependencies

Status: Accepted

The current implementation uses Apple frameworks, Swift, SwiftUI, Observation,
XCTest, and Swift Testing. Additional dependencies require explicit approval.

## DEC-007: One Authoritative Game State

Status: Accepted

`GameState` is the sole authority for elevator, passenger, timing, and delivery
state. The ViewModel forwards input and exposes engine state; Views do not keep
parallel gameplay state.

## DEC-008: Animation Does Not Control Game Logic

Status: Accepted

SwiftUI animation visualizes elevator and door state. Simulation transitions
remain correct if animation is interrupted, delayed, or disabled.

## DEC-009: Deterministic Simulation Testing

Status: Accepted

Passenger generation uses an injectable `RandomSource`, and elapsed behavior is
advanced with explicit delta time. Tests can reproduce random sequences and
timed state transitions without depending on wall-clock timing.

## DEC-010: Player as Single-Elevator Dispatcher

Status: Accepted

The player selects a destination floor. `SimulationEngine` controls movement,
arrival, door operation, and passenger exchange. Manual movement and door
commands are not part of the current player interface.

## DEC-011: One Active Target Without Intermediate Stops

Status: Accepted

The elevator accepts a destination only while idle. It ignores waiting
passengers on intermediate floors, services only the selected target, and
remains there after completing the door cycle. Destination queues, hall calls,
and service direction are not implemented.

## DEC-012: Elevator Operation Uses Simulation Time

Status: Accepted

Movement per floor and opening, open-hold, and closing phases use centralized,
configurable durations. `SimulationEngine.advance(by:)` drives these phases
alongside passenger spawning and waiting-time accumulation. Animation duration
is never the source of gameplay truth.

## DEC-013: Passenger Exchange at Fully Open Doors

Status: Accepted

Passenger exchange is an instantaneous simulation transition when the door
becomes fully open. Destination passengers exit before waiting passengers board,
and elevator capacity remains authoritative.
