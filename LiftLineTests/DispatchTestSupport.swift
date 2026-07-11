@testable import LiftLine

@MainActor
func dispatchTestConfiguration(
    initialFloor: Int = 1,
    capacity: Int = 4,
    spawnInterval: Double = 100,
    maximumDeltaTime: Double = 0.25,
    movementDuration: Double = 1,
    openingDuration: Double = 1,
    openDuration: Double = 1,
    closingDuration: Double = 1
) -> GameConfiguration {
    GameConfiguration(
        initialElevatorFloor: initialFloor,
        elevatorCapacity: capacity,
        minimumPassengerSpawnInterval: spawnInterval,
        maximumPassengerSpawnInterval: spawnInterval,
        maximumDeltaTime: maximumDeltaTime,
        elevatorMovementDurationPerFloor: movementDuration,
        doorOpeningDuration: openingDuration,
        doorOpenDuration: openDuration,
        doorClosingDuration: closingDuration
    )
}

@MainActor
extension SimulationEngine {
    mutating func advanceUnclamped(by duration: Double, step: Double = 0.25) {
        var remaining = duration
        while remaining > 0 {
            let elapsed = min(step, remaining)
            advance(by: elapsed)
            remaining -= elapsed
        }
    }

    mutating func advanceUntil(_ motionState: ElevatorMotionState) {
        for _ in 0..<1_000 {
            guard state.elevator.motionState != motionState else {
                return
            }
            advance(by: 0.25)
        }
        preconditionFailure("Elevator did not reach \(motionState)")
    }

    mutating func completeDispatch() {
        advanceUntil(.idle)
    }

    mutating func dispatch(to floor: Int) {
        _ = apply(.selectFloor(floor))
        completeDispatch()
    }

    mutating func serviceFloor(_ floor: Int) {
        if state.elevator.currentFloor == floor {
            let stagingFloor = floor == state.building.maximumFloor
                ? floor - 1
                : floor + 1
            dispatch(to: stagingFloor)
        }
        dispatch(to: floor)
    }
}
