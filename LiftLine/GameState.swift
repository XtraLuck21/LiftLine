//
//  GameState.swift
//  LiftLine
//

enum DoorState: Equatable {
    case closed
    case opening
    case open
    case closing
}

enum ElevatorMotionState: Equatable {
    case idle
    case movingUp
    case movingDown
    case openingDoor
    case doorOpen
    case closingDoor
}

enum SimulationRunState: Equatable {
    case running
    case paused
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
    var targetFloor: Int?
    var timeUntilNextTransition: Double?
    let capacity: Int
    var passengerIDs: [Passenger.ID]

    var occupancy: Int {
        passengerIDs.count
    }

    init(
        currentFloor: Int,
        doorState: DoorState,
        motionState: ElevatorMotionState,
        targetFloor: Int? = nil,
        timeUntilNextTransition: Double? = nil,
        capacity: Int,
        passengerIDs: [Passenger.ID] = []
    ) {
        precondition(capacity > 0)
        self.currentFloor = currentFloor
        self.doorState = doorState
        self.motionState = motionState
        self.targetFloor = targetFloor
        self.timeUntilNextTransition = timeUntilNextTransition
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
    var simulationElapsedTime: Double
    var simulationRunState: SimulationRunState
    var timeUntilNextPassengerSpawn: Double

    var isPaused: Bool {
        simulationRunState == .paused
    }

    var waitingPassengerCount: Int {
        passengers.reduce(into: 0) { count, passenger in
            if case .waiting = passenger.state {
                count += 1
            }
        }
    }

    var averageCurrentWaitingTime: Double {
        let waitingTimes = passengers.compactMap { passenger -> Double? in
            guard case .waiting = passenger.state else {
                return nil
            }
            return passenger.waitingTime
        }

        guard !waitingTimes.isEmpty else {
            return 0
        }
        return waitingTimes.reduce(0, +) / Double(waitingTimes.count)
    }

    init(
        configuration: GameConfiguration = .standard,
        timeUntilNextPassengerSpawn: Double? = nil
    ) {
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
        self.simulationElapsedTime = 0
        self.simulationRunState = .running
        self.timeUntilNextPassengerSpawn = timeUntilNextPassengerSpawn
            ?? configuration.minimumPassengerSpawnInterval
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
