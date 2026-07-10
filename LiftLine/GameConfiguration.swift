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

    static let standard = GameConfiguration()

    init(
        minimumFloor: Int = 1,
        maximumFloor: Int = 8,
        initialElevatorFloor: Int = 1,
        initialDoorState: DoorState = .closed,
        initialMotionState: ElevatorMotionState = .idle,
        elevatorCapacity: Int = 4
    ) {
        precondition(minimumFloor <= maximumFloor)
        precondition((minimumFloor...maximumFloor).contains(initialElevatorFloor))
        precondition(elevatorCapacity > 0)

        self.minimumFloor = minimumFloor
        self.maximumFloor = maximumFloor
        self.initialElevatorFloor = initialElevatorFloor
        self.initialDoorState = initialDoorState
        self.initialMotionState = initialMotionState
        self.elevatorCapacity = elevatorCapacity
    }
}
