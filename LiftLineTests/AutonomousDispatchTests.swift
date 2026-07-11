import Testing
@testable import LiftLine

@MainActor
struct AutonomousDispatchTests {
    @Test func idleElevatorAcceptsValidDestination() {
        var engine = makeEngine()

        let result = engine.apply(.selectFloor(4))

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.targetFloor == 4)
        #expect(engine.state.elevator.motionState == .movingUp)
    }

    @Test func selectingCurrentFloorIsRejectedWithoutMutation() {
        var engine = makeEngine()
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(1))

        #expect(result == .rejected(.destinationIsCurrentFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func selectingDestinationWhileMovingIsRejectedWithoutMutation() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(6))
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(8))

        #expect(result == .rejected(.elevatorBusy))
        #expect(engine.state == stateBefore)
    }

    @Test func invalidDestinationIsRejectedWithoutMutation() {
        var engine = makeEngine()
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(9))

        #expect(result == .rejected(.invalidDestinationFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func movingUpwardReachesTargetFloor() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(4))

        engine.advanceUnclamped(by: 3)

        #expect(engine.state.elevator.currentFloor == 4)
        #expect(engine.state.elevator.motionState == .openingDoor)
    }

    @Test func movingDownwardReachesTargetFloor() {
        var engine = makeEngine(initialFloor: 6)
        _ = engine.apply(.selectFloor(2))

        engine.advanceUnclamped(by: 4)

        #expect(engine.state.elevator.currentFloor == 2)
        #expect(engine.state.elevator.motionState == .openingDoor)
    }

    @Test func movementTakesConfiguredTimeAndAdvancesFloorByFloor() {
        var engine = makeEngine(movementDuration: 1)
        _ = engine.apply(.selectFloor(4))

        engine.advanceUnclamped(by: 0.75)
        #expect(engine.state.elevator.currentFloor == 1)
        engine.advanceUnclamped(by: 0.25)
        #expect(engine.state.elevator.currentFloor == 2)
        engine.advanceUnclamped(by: 1)
        #expect(engine.state.elevator.currentFloor == 3)
        engine.advanceUnclamped(by: 1)
        #expect(engine.state.elevator.currentFloor == 4)
    }

    @Test func simulationAndWaitingTimeContinueDuringMovement() {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 6, destinationFloor: 2)
        _ = engine.apply(.selectFloor(4))

        engine.advanceUnclamped(by: 2)

        #expect(engine.state.simulationElapsedTime == 2)
        #expect(engine.state.passengers.first?.waitingTime == 2)
    }

    @Test func passengerSpawningContinuesDuringMovement() {
        var engine = SimulationEngine(
            configuration: dispatchTestConfiguration(
                spawnInterval: 1,
                maximumDeltaTime: 1
            ),
            randomSource: SequenceRandomSource(
                integers: [1, 2],
                doubles: [1, 1]
            )
        )
        _ = engine.apply(.selectFloor(4))

        engine.advance(by: 1)

        #expect(engine.state.passengers.count == 1)
        #expect(engine.state.elevator.currentFloor == 2)
    }

    @Test func pauseStopsAndResumeContinuesMovement() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(3))
        engine.advanceUnclamped(by: 0.5)
        _ = engine.apply(.pauseSimulation)
        let stateWhilePaused = engine.state

        engine.advance(by: 10)
        #expect(engine.state == stateWhilePaused)

        _ = engine.apply(.resumeSimulation)
        engine.advanceUnclamped(by: 0.5)
        #expect(engine.state.elevator.currentFloor == 2)
    }

    @Test func arrivalStartsDoorOpening() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(2))

        engine.advanceUnclamped(by: 1)

        #expect(engine.state.elevator.motionState == .openingDoor)
        #expect(engine.state.elevator.doorState == .opening)
    }

    @Test func openingDurationIsRespectedAndExchangeWaitsForFullyOpenDoor() {
        var engine = makeEngine(openingDuration: 2)
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)
        _ = engine.apply(.selectFloor(2))
        engine.advanceUnclamped(by: 2.5)

        #expect(engine.state.elevator.motionState == .openingDoor)
        #expect(engine.state.elevator.passengerIDs.isEmpty)

        engine.advanceUnclamped(by: 0.5)
        #expect(engine.state.elevator.motionState == .doorOpen)
        #expect(engine.state.elevator.passengerIDs == [1])
    }

    @Test func passengerExchangeConsumesNoAdditionalSimulationTime() {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)
        _ = engine.apply(.selectFloor(2))

        engine.advanceUnclamped(by: 2)

        #expect(engine.state.simulationElapsedTime == 2)
        #expect(engine.state.elevator.passengerIDs == [1])
    }

    @Test func openAndClosingDurationsAreRespected() {
        var engine = makeEngine(openDuration: 2, closingDuration: 3)
        _ = engine.apply(.selectFloor(2))
        engine.advanceUnclamped(by: 2)

        engine.advanceUnclamped(by: 1.75)
        #expect(engine.state.elevator.motionState == .doorOpen)
        engine.advanceUnclamped(by: 0.25)
        #expect(engine.state.elevator.motionState == .closingDoor)
        engine.advanceUnclamped(by: 2.75)
        #expect(engine.state.elevator.motionState == .closingDoor)
        engine.advanceUnclamped(by: 0.25)
        #expect(engine.state.elevator.motionState == .idle)
    }

    @Test func elevatorReturnsToIdleAtFinalFloorAndClearsTarget() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(3))

        engine.completeDispatch()

        #expect(engine.state.elevator.currentFloor == 3)
        #expect(engine.state.elevator.motionState == .idle)
        #expect(engine.state.elevator.targetFloor == nil)
    }

    @Test func exitingOccursBeforeBoardingAndCapacityRemainsAuthoritative() {
        var engine = makeEngine(capacity: 1)
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)
        engine.dispatch(to: 2)
        _ = engine.spawnPassenger(originFloor: 4, destinationFloor: 6)

        engine.dispatch(to: 4)

        #expect(engine.state.deliveredPassengerCount == 1)
        #expect(engine.state.elevator.passengerIDs == [2])
        #expect(engine.state.passengers.first?.state == .riding)
    }

    @Test func passengersOnIntermediateFloorsAreIgnored() {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 6)
        _ = engine.apply(.selectFloor(4))

        engine.advanceUnclamped(by: 1)
        #expect(engine.state.elevator.currentFloor == 2)
        #expect(engine.state.elevator.passengerIDs.isEmpty)

        engine.completeDispatch()
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 2))
    }

    @Test func viewModelForwardsFloorSelectionAndAdvancement() {
        let viewModel = GameViewModel(
            configuration: dispatchTestConfiguration(),
            randomSource: SequenceRandomSource(doubles: [100])
        )

        viewModel.selectFloor(3)
        viewModel.advanceSimulation(by: 0.25)

        #expect(viewModel.gameState.elevator.targetFloor == 3)
        #expect(viewModel.gameState.elevator.motionState == .movingUp)
        #expect(viewModel.gameState.elevator.timeUntilNextTransition == 0.75)
    }

    @Test func viewModelRejectsFloorSelectionWhileBusyWithoutMutation() {
        let viewModel = GameViewModel(
            configuration: dispatchTestConfiguration(),
            randomSource: SequenceRandomSource(doubles: [100])
        )
        viewModel.selectFloor(3)
        let stateBefore = viewModel.gameState

        viewModel.selectFloor(6)

        #expect(viewModel.lastResult == .rejected(.elevatorBusy))
        #expect(viewModel.gameState == stateBefore)
    }

    private func makeEngine(
        initialFloor: Int = 1,
        capacity: Int = 4,
        movementDuration: Double = 1,
        openingDuration: Double = 1,
        openDuration: Double = 1,
        closingDuration: Double = 1
    ) -> SimulationEngine {
        SimulationEngine(
            configuration: dispatchTestConfiguration(
                initialFloor: initialFloor,
                capacity: capacity,
                movementDuration: movementDuration,
                openingDuration: openingDuration,
                openDuration: openDuration,
                closingDuration: closingDuration
            ),
            randomSource: SequenceRandomSource(doubles: [100])
        )
    }
}
