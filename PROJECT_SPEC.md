# LiftLine Project Specification

## 1. Product Definition

LiftLine is a minimalist iPhone elevator transportation game.

Passengers appear as simple dots or geometric symbols on different floors.
Each passenger has a destination floor. The player operates an elevator,
collects waiting passengers, and delivers them to their destinations.

The first version should feel like operating a small digital machine rather
than managing a large business simulation.

## 2. Initial Core Loop

1. A passenger appears on a floor.
2. The passenger displays a destination floor.
3. The player moves the elevator to the passenger's floor.
4. The player opens the door.
5. Eligible passengers board automatically.
6. The player moves to destination floors.
7. The player opens the door.
8. Matching passengers exit automatically.
9. Delivered passenger count and score increase.

## 3. MVP Scope

- iPhone only
- Portrait orientation
- SwiftUI
- Floors 1 through 8
- One elevator
- Elevator capacity of 4
- Manual controls:
  - Up
  - Down
  - Open
  - Close
- Simple passenger symbols
- Automatic boarding and exiting
- Delivered count
- Waiting count
- Average waiting time
- No network
- No third-party dependencies

## 4. Explicit Non-Goals for Early Milestones

- Multiple elevators
- Automatic dispatch
- Currency or shops
- Upgrade trees
- Offline rewards
- Backend
- Cloud sync
- Accounts
- Ads
- In-app purchases
- SpriteKit
- SwiftData
- Detailed character graphics

## 5. Engineering Principles

- Simulation logic and interface must be separated.
- SwiftUI Views must not own gameplay rules.
- The app must have one authoritative GameState.
- Commands express player intent.
- The simulation engine validates commands and changes state.
- Invalid commands leave state unchanged.
- Animation visualizes state changes but does not define simulation truth.
- Random passenger generation must be testable and reproducible.

## 6. Core Rules

1. The elevator cannot move while its door is open.
2. The elevator cannot move outside the building floor range.
3. The door can open only while aligned with a floor.
4. Elevator occupancy cannot exceed capacity.
5. Passenger origin and destination floors must differ.
6. A passenger boards only from the passenger's current floor.
7. A passenger exits only at the destination floor.
8. A passenger cannot be both waiting and inside the elevator.
9. A delivered passenger can be scored only once.
10. Paused simulation time does not advance.

## 7. Development Milestones

### Step 0: Project Baseline

- Create and run the SwiftUI project.
- Confirm simulator build succeeds.
- Confirm test target succeeds.
- Initialize Git.
- Add project documentation.

### Step 1: Static Interface

- Display floors 1 through 8.
- Display one elevator shaft.
- Display an elevator car at floor 1.
- Display placeholder passengers.
- Display a top HUD.
- Display UP, DOWN, OPEN, and CLOSE controls.
- Buttons do not yet change gameplay state.

### Step 2: Pure Swift Elevator Core

- Add GameState.
- Add BuildingState.
- Add ElevatorState.
- Add DoorState.
- Add PlayerCommand.
- Add SimulationEngine.
- Implement movement and door validation.
- Add Swift Testing coverage.
- Do not connect the engine to the UI yet.

### Step 3: Connect Interface and Core

- Add a GameViewModel.
- Send player commands to the simulation engine.
- Render elevator floor and door state.
- Add basic SwiftUI movement animation.

### Step 4: Passenger Flow

- Add Passenger.
- Add passenger lifecycle states.
- Add manual debug passenger spawning.
- Implement boarding.
- Implement capacity.
- Implement exiting and delivery.

### Step 5: Automatic Passenger Generation

- Add a game loop.
- Add injectable random generation.
- Track waiting time.
- Show waiting and delivered statistics.

### Step 6: Scoring and Pressure

- Add score.
- Add average wait.
- Add efficiency rating.
- Add passenger impatience behavior.

### Step 7: Progression

- Add basic floor unlock progression.
- Keep only one persistent progression metric initially.

### Step 8: Persistence

- Add SwiftData.
- Store stable long-term progression.
- Do not persist transient animation state.

### Step 9: Polish

- Add haptics.
- Add sound.
- Add visual feedback.
- Improve accessibility.

### Step 10: Dispatch Expansion

- Add floor request queues.
- Add automatic movement.
- Add a second elevator.
- Add traffic patterns and dispatch decisions.