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
    case invalidPassengerFloor
    case passengerOriginMatchesDestination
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

    mutating func spawnDebugPassenger() -> SimulationResult {
        spawnPassenger(
            originFloor: GameConfiguration.debugPassengerOriginFloor,
            destinationFloor: GameConfiguration.debugPassengerDestinationFloor
        )
    }

    mutating func spawnDebugDownwardPassenger() -> SimulationResult {
        spawnPassenger(
            originFloor: GameConfiguration.debugDownwardPassengerOriginFloor,
            destinationFloor: GameConfiguration.debugDownwardPassengerDestinationFloor
        )
    }

    mutating func spawnPassenger(
        originFloor: Int,
        destinationFloor: Int
    ) -> SimulationResult {
        guard state.building.contains(originFloor),
              state.building.contains(destinationFloor) else {
            return .rejected(.invalidPassengerFloor)
        }
        guard originFloor != destinationFloor else {
            return .rejected(.passengerOriginMatchesDestination)
        }

        let passenger = Passenger(
            id: state.nextPassengerID,
            originFloor: originFloor,
            destinationFloor: destinationFloor
        )
        state.nextPassengerID += 1
        state.passengers.append(passenger)
        return .accepted(state)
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
            processPassengerFlowAfterOpeningDoor()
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

    private mutating func processPassengerFlowAfterOpeningDoor() {
        processExitingPassengers()
        processBoardingPassengers()
    }

    private mutating func processExitingPassengers() {
        let currentFloor = state.elevator.currentFloor
        let exitingPassengerIDs = state.elevator.passengerIDs.filter { passengerID in
            guard let passenger = state.passengers.first(where: { $0.id == passengerID }),
                  passenger.state == .riding else {
                return false
            }
            return passenger.destinationFloor == currentFloor
        }

        guard !exitingPassengerIDs.isEmpty else {
            return
        }

        for index in state.passengers.indices
        where exitingPassengerIDs.contains(state.passengers[index].id) {
            state.passengers[index].state = .delivered
        }

        state.elevator.passengerIDs.removeAll { passengerID in
            exitingPassengerIDs.contains(passengerID)
        }
        state.deliveredPassengerCount += exitingPassengerIDs.count
        state.passengers.removeAll { $0.state == .delivered }
    }

    private mutating func processBoardingPassengers() {
        let currentFloor = state.elevator.currentFloor
        var availableCapacity = state.elevator.capacity - state.elevator.occupancy

        guard availableCapacity > 0 else {
            return
        }

        for index in state.passengers.indices {
            guard availableCapacity > 0 else {
                break
            }
            guard case .waiting(let passengerFloor) = state.passengers[index].state,
                  passengerFloor == currentFloor else {
                continue
            }

            state.passengers[index].state = .riding
            state.elevator.passengerIDs.append(state.passengers[index].id)
            availableCapacity -= 1
        }
    }
}
