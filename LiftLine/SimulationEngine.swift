//
//  SimulationEngine.swift
//  LiftLine
//

enum PlayerCommand: Equatable {
    case moveUp
    case moveDown
    case openDoor
    case closeDoor
}

enum CommandRejectionReason: Equatable {
    case atMinimumFloor
    case atMaximumFloor
    case doorOpen
    case elevatorNotAlignedWithValidFloor
    case doorAlreadyOpen
    case doorAlreadyClosed
}

enum SimulationResult: Equatable {
    case accepted(GameState)
    case rejected(CommandRejectionReason)
}

struct SimulationEngine {
    private(set) var state: GameState

    init(configuration: GameConfiguration = .standard) {
        state = GameState(configuration: configuration)
    }

    mutating func apply(_ command: PlayerCommand) -> SimulationResult {
        switch command {
        case .moveUp:
            guard state.elevator.doorState == .closed else {
                return .rejected(.doorOpen)
            }
            guard state.building.contains(state.elevator.currentFloor + 1) else {
                return .rejected(.atMaximumFloor)
            }

            state.elevator.currentFloor += 1
            state.elevator.motionState = .idle
            return .accepted(state)

        case .moveDown:
            guard state.elevator.doorState == .closed else {
                return .rejected(.doorOpen)
            }
            guard state.building.contains(state.elevator.currentFloor - 1) else {
                return .rejected(.atMinimumFloor)
            }

            state.elevator.currentFloor -= 1
            state.elevator.motionState = .idle
            return .accepted(state)

        case .openDoor:
            guard state.elevator.doorState == .closed else {
                return .rejected(.doorAlreadyOpen)
            }
            guard state.building.contains(state.elevator.currentFloor) else {
                return .rejected(.elevatorNotAlignedWithValidFloor)
            }

            state.elevator.doorState = .open
            state.elevator.motionState = .idle
            return .accepted(state)

        case .closeDoor:
            guard state.elevator.doorState == .open else {
                return .rejected(.doorAlreadyClosed)
            }

            state.elevator.doorState = .closed
            state.elevator.motionState = .idle
            return .accepted(state)
        }
    }
}
