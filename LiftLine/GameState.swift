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
    var passengerIDs: [Passenger.ID]

    var occupancy: Int {
        passengerIDs.count
    }

    init(
        currentFloor: Int,
        doorState: DoorState,
        motionState: ElevatorMotionState,
        capacity: Int,
        passengerIDs: [Passenger.ID] = []
    ) {
        precondition(capacity > 0)
        self.currentFloor = currentFloor
        self.doorState = doorState
        self.motionState = motionState
        self.capacity = capacity
        self.passengerIDs = passengerIDs
    }
}

struct GameState: Equatable {
    let building: BuildingState
    var elevator: ElevatorState
    var passengers: [Passenger]
    var deliveredPassengerCount: Int
    var nextPassengerID: Passenger.ID

    var waitingPassengerCount: Int {
        passengers.reduce(into: 0) { count, passenger in
            if case .waiting = passenger.state {
                count += 1
            }
        }
    }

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
        self.passengers = []
        self.deliveredPassengerCount = 0
        self.nextPassengerID = 1
    }

    func waitingPassengers(at floor: Int) -> [Passenger] {
        passengers.filter { passenger in
            guard case .waiting(let currentFloor) = passenger.state else {
                return false
            }
            return currentFloor == floor
        }
    }
}
