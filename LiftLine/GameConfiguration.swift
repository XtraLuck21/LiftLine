//
//  GameConfiguration.swift
//  LiftLine
//

struct GameConfiguration: Equatable {
    let minimumFloor: Int
    let maximumFloor: Int
    let initialElevatorFloor: Int
    let initialDoorState: DoorState
    let initialMotionState: ElevatorMotionState
    let elevatorCapacity: Int
    let simulationUpdatesPerSecond: Double
    let minimumPassengerSpawnInterval: Double
    let maximumPassengerSpawnInterval: Double
    let maximumDeltaTime: Double
    let elevatorMovementDurationPerFloor: Double
    let doorOpeningDuration: Double
    let doorOpenDuration: Double
    let doorClosingDuration: Double

    static let standard = GameConfiguration()
    static let debugPassengerOriginFloor = 1
    static let debugPassengerDestinationFloor = 4
    static let debugDownwardPassengerOriginFloor = 6
    static let debugDownwardPassengerDestinationFloor = 2

    init(
        minimumFloor: Int = 1,
        maximumFloor: Int = 8,
        initialElevatorFloor: Int = 1,
        initialDoorState: DoorState = .closed,
        initialMotionState: ElevatorMotionState = .idle,
        elevatorCapacity: Int = 4,
        simulationUpdatesPerSecond: Double = 10,
        minimumPassengerSpawnInterval: Double = 3,
        maximumPassengerSpawnInterval: Double = 6,
        maximumDeltaTime: Double = 0.25,
        elevatorMovementDurationPerFloor: Double = 0.5,
        doorOpeningDuration: Double = 1,
        doorOpenDuration: Double = 1,
        doorClosingDuration: Double = 1
    ) {
        precondition(minimumFloor < maximumFloor)
        precondition((minimumFloor...maximumFloor).contains(initialElevatorFloor))
        precondition(elevatorCapacity > 0)
        precondition(simulationUpdatesPerSecond > 0)
        precondition(minimumPassengerSpawnInterval > 0)
        precondition(minimumPassengerSpawnInterval <= maximumPassengerSpawnInterval)
        precondition(maximumDeltaTime > 0)
        precondition(elevatorMovementDurationPerFloor > 0)
        precondition(doorOpeningDuration > 0)
        precondition(doorOpenDuration > 0)
        precondition(doorClosingDuration > 0)

        self.minimumFloor = minimumFloor
        self.maximumFloor = maximumFloor
        self.initialElevatorFloor = initialElevatorFloor
        self.initialDoorState = initialDoorState
        self.initialMotionState = initialMotionState
        self.elevatorCapacity = elevatorCapacity
        self.simulationUpdatesPerSecond = simulationUpdatesPerSecond
        self.minimumPassengerSpawnInterval = minimumPassengerSpawnInterval
        self.maximumPassengerSpawnInterval = maximumPassengerSpawnInterval
        self.maximumDeltaTime = maximumDeltaTime
        self.elevatorMovementDurationPerFloor = elevatorMovementDurationPerFloor
        self.doorOpeningDuration = doorOpeningDuration
        self.doorOpenDuration = doorOpenDuration
        self.doorClosingDuration = doorClosingDuration
    }
}
