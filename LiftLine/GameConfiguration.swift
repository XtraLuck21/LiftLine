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
        maximumDeltaTime: Double = 0.25
    ) {
        precondition(minimumFloor < maximumFloor)
        precondition((minimumFloor...maximumFloor).contains(initialElevatorFloor))
        precondition(elevatorCapacity > 0)
        precondition(simulationUpdatesPerSecond > 0)
        precondition(minimumPassengerSpawnInterval > 0)
        precondition(minimumPassengerSpawnInterval <= maximumPassengerSpawnInterval)
        precondition(maximumDeltaTime > 0)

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
    }
}
