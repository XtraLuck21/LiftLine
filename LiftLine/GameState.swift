//
//  GameState.swift
//  LiftLine
//

enum DoorState: Equatable {
    case closed
    case open
}

enum ElevatorMotionState: Equatable {
    case idle
    case movingUp
    case movingDown
}

struct BuildingState: Equatable {
    let minimumFloor: Int
    let maximumFloor: Int

    init(minimumFloor: Int, maximumFloor: Int) {
        precondition(minimumFloor <= maximumFloor)
        self.minimumFloor = minimumFloor
        self.maximumFloor = maximumFloor
    }

    func contains(_ floor: Int) -> Bool {
        (minimumFloor...maximumFloor).contains(floor)
    }
}

struct ElevatorState: Equatable {
    var currentFloor: Int
    var doorState: DoorState
    var motionState: ElevatorMotionState
    let capacity: Int

    init(
        currentFloor: Int,
        doorState: DoorState,
        motionState: ElevatorMotionState,
        capacity: Int
    ) {
        precondition(capacity > 0)
        self.currentFloor = currentFloor
        self.doorState = doorState
        self.motionState = motionState
        self.capacity = capacity
    }
}

struct GameState: Equatable {
    let building: BuildingState
    var elevator: ElevatorState

    init(configuration: GameConfiguration = .standard) {
        let building = BuildingState(
            minimumFloor: configuration.minimumFloor,
            maximumFloor: configuration.maximumFloor
        )

        self.building = building
        self.elevator = ElevatorState(
            currentFloor: configuration.initialElevatorFloor,
            doorState: configuration.initialDoorState,
            motionState: configuration.initialMotionState,
            capacity: configuration.elevatorCapacity
        )
    }
}
