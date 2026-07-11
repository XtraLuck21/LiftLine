//
//  SimulationEngine.swift
//  LiftLine
//

enum PlayerCommand: Equatable {
    case selectFloor(Int)
    case pauseSimulation
    case resumeSimulation
}

enum CommandRejectionReason: Equatable {
    case invalidDestinationFloor
    case destinationIsCurrentFloor
    case elevatorBusy
    case invalidPassengerFloor
    case passengerOriginMatchesDestination
    case simulationPaused
    case simulationAlreadyRunning
}

enum SimulationResult: Equatable {
    case accepted(GameState)
    case rejected(CommandRejectionReason)
}

struct SimulationEngine {
    private(set) var state: GameState
    private let configuration: GameConfiguration
    private var randomSource: any RandomSource

    init(configuration: GameConfiguration = .standard) {
        self.init(
            configuration: configuration,
            randomSource: SystemRandomSource()
        )
    }

    init(
        configuration: GameConfiguration,
        randomSource: any RandomSource
    ) {
        var randomSource = randomSource
        let firstSpawnInterval = randomSource.nextDouble(
            in: (
                configuration.minimumPassengerSpawnInterval
                    ... configuration.maximumPassengerSpawnInterval
            )
        )

        self.configuration = configuration
        self.randomSource = randomSource
        self.state = GameState(
            configuration: configuration,
            timeUntilNextPassengerSpawn: firstSpawnInterval
        )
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
        guard !state.isPaused else {
            return .rejected(.simulationPaused)
        }
        guard state.building.contains(originFloor),
              state.building.contains(destinationFloor) else {
            return .rejected(.invalidPassengerFloor)
        }
        guard originFloor != destinationFloor else {
            return .rejected(.passengerOriginMatchesDestination)
        }

        insertPassenger(
            originFloor: originFloor,
            destinationFloor: destinationFloor
        )
        return .accepted(state)
    }

    mutating func apply(_ command: PlayerCommand) -> SimulationResult {
        if state.isPaused {
            guard command == .resumeSimulation else {
                return .rejected(.simulationPaused)
            }

            state.simulationRunState = .running
            return .accepted(state)
        }

        switch command {
        case .selectFloor(let floor):
            return requestDestination(floor)

        case .pauseSimulation:
            state.simulationRunState = .paused
            return .accepted(state)

        case .resumeSimulation:
            return .rejected(.simulationAlreadyRunning)
        }
    }

    mutating func advance(by deltaTime: Double) {
        guard !state.isPaused else {
            return
        }

        var remainingTime = min(
            max(deltaTime, 0),
            configuration.maximumDeltaTime
        )

        while remainingTime > 0 {
            let timeToSpawn = state.timeUntilNextPassengerSpawn
            let timeToElevatorTransition =
                state.elevator.timeUntilNextTransition
                ?? .greatestFiniteMagnitude
            let elapsedTime = min(
                remainingTime,
                timeToSpawn,
                timeToElevatorTransition
            )

            advanceActiveTime(by: elapsedTime)
            state.timeUntilNextPassengerSpawn = max(
                0,
                state.timeUntilNextPassengerSpawn - elapsedTime
            )
            if let transitionTime = state.elevator.timeUntilNextTransition {
                state.elevator.timeUntilNextTransition = max(
                    0,
                    transitionTime - elapsedTime
                )
            }
            remainingTime -= elapsedTime

            if state.timeUntilNextPassengerSpawn == 0 {
                spawnAutomaticPassenger()
                state.timeUntilNextPassengerSpawn = nextPassengerSpawnInterval()
            }

            if state.elevator.timeUntilNextTransition == 0 {
                completeElevatorTransition()
            }
        }
    }

    private mutating func requestDestination(_ floor: Int) -> SimulationResult {
        guard state.elevator.motionState == .idle,
              state.elevator.targetFloor == nil,
              state.elevator.doorState == .closed else {
            return .rejected(.elevatorBusy)
        }
        guard state.building.contains(floor) else {
            return .rejected(.invalidDestinationFloor)
        }
        guard floor != state.elevator.currentFloor else {
            return .rejected(.destinationIsCurrentFloor)
        }

        state.elevator.targetFloor = floor
        state.elevator.motionState = floor > state.elevator.currentFloor
            ? .movingUp
            : .movingDown
        state.elevator.timeUntilNextTransition =
            configuration.elevatorMovementDurationPerFloor
        return .accepted(state)
    }

    private mutating func insertPassenger(
        originFloor: Int,
        destinationFloor: Int
    ) {
        let passenger = Passenger(
            id: state.nextPassengerID,
            originFloor: originFloor,
            destinationFloor: destinationFloor
        )
        state.nextPassengerID += 1
        state.passengers.append(passenger)
    }

    private mutating func advanceActiveTime(by deltaTime: Double) {
        state.simulationElapsedTime += deltaTime

        for index in state.passengers.indices {
            guard case .waiting = state.passengers[index].state else {
                continue
            }
            state.passengers[index].waitingTime += deltaTime
        }
    }

    private mutating func completeElevatorTransition() {
        switch state.elevator.motionState {
        case .movingUp:
            state.elevator.currentFloor += 1
            continueMovementOrStartOpening()

        case .movingDown:
            state.elevator.currentFloor -= 1
            continueMovementOrStartOpening()

        case .openingDoor:
            state.elevator.doorState = .open
            state.elevator.motionState = .doorOpen
            processPassengerFlowAfterOpeningDoor()
            state.elevator.timeUntilNextTransition = configuration.doorOpenDuration

        case .doorOpen:
            state.elevator.doorState = .closing
            state.elevator.motionState = .closingDoor
            state.elevator.timeUntilNextTransition = configuration.doorClosingDuration

        case .closingDoor:
            state.elevator.doorState = .closed
            state.elevator.motionState = .idle
            state.elevator.targetFloor = nil
            state.elevator.timeUntilNextTransition = nil

        case .idle:
            state.elevator.timeUntilNextTransition = nil
        }
    }

    private mutating func continueMovementOrStartOpening() {
        guard state.elevator.currentFloor == state.elevator.targetFloor else {
            state.elevator.timeUntilNextTransition =
                configuration.elevatorMovementDurationPerFloor
            return
        }

        state.elevator.doorState = .opening
        state.elevator.motionState = .openingDoor
        state.elevator.timeUntilNextTransition = configuration.doorOpeningDuration
    }

    private mutating func spawnAutomaticPassenger() {
        let floorRange = state.building.minimumFloor...state.building.maximumFloor
        let floorCount = floorRange.count
        let originFloor = randomSource.nextInt(in: floorRange)
        let originOffset = originFloor - state.building.minimumFloor
        let destinationOffsetWithoutOrigin = randomSource.nextInt(
            in: 0...(floorCount - 2)
        )
        let destinationOffset = destinationOffsetWithoutOrigin >= originOffset
            ? destinationOffsetWithoutOrigin + 1
            : destinationOffsetWithoutOrigin
        let destinationFloor = state.building.minimumFloor + destinationOffset

        insertPassenger(
            originFloor: originFloor,
            destinationFloor: destinationFloor
        )
    }

    private mutating func nextPassengerSpawnInterval() -> Double {
        randomSource.nextDouble(
            in: (
                configuration.minimumPassengerSpawnInterval
                    ... configuration.maximumPassengerSpawnInterval
            )
        )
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
