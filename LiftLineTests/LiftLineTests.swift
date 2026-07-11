//
//  LiftLineTests.swift
//  LiftLineTests
//

import Testing
@testable import LiftLine

@MainActor
struct LiftLineTests {
    @Test func initialState() {
        let engine = SimulationEngine(
            configuration: .standard,
            randomSource: SequenceRandomSource(doubles: [3])
        )

        #expect(engine.state.building.minimumFloor == 1)
        #expect(engine.state.building.maximumFloor == 8)
        #expect(engine.state.elevator.currentFloor == 1)
        #expect(engine.state.elevator.doorState == .closed)
        #expect(engine.state.elevator.motionState == .idle)
        #expect(engine.state.elevator.targetFloor == nil)
        #expect(engine.state.elevator.timeUntilNextTransition == nil)
        #expect(engine.state.elevator.capacity == 4)
        #expect(engine.state.simulationElapsedTime == 0)
        #expect(engine.state.simulationRunState == .running)
        #expect(engine.state.timeUntilNextPassengerSpawn == 3)
        #expect(engine.state.averageCurrentWaitingTime == 0)
    }

    @Test func movingFromFloor1ToFloor2() {
        var engine = makeEngine()

        let result = engine.apply(.selectFloor(2))
        engine.advanceUnclamped(by: 1)

        #expect(result != .rejected(.elevatorBusy))
        #expect(engine.state.elevator.currentFloor == 2)
    }

    @Test func movingFromFloor2ToFloor1() {
        var engine = makeEngine(initialFloor: 2)

        let result = engine.apply(.selectFloor(1))
        engine.advanceUnclamped(by: 1)

        #expect(result != .rejected(.elevatorBusy))
        #expect(engine.state.elevator.currentFloor == 1)
    }

    @Test func destinationBelowFloor1IsRejectedWithoutMutation() {
        var engine = makeEngine()
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(0))

        #expect(result == .rejected(.invalidDestinationFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func destinationAboveFloor8IsRejectedWithoutMutation() {
        var engine = makeEngine(initialFloor: 8)
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(9))

        #expect(result == .rejected(.invalidDestinationFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func destinationWhileDoorOpenIsRejectedWithoutMutation() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(2))
        engine.advanceUntil(.doorOpen)
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(3))

        #expect(result == .rejected(.elevatorBusy))
        #expect(engine.state == stateBefore)
    }

    @Test func openingTheDoorAfterArrival() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(2))

        engine.advanceUntil(.doorOpen)

        #expect(engine.state.elevator.doorState == .open)
    }

    @Test func closingTheDoorAfterOpenHold() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(2))
        engine.advanceUntil(.closingDoor)

        #expect(engine.state.elevator.doorState == .closing)
    }

    @Test func requestDuringOpeningIsRejected() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(2))
        engine.advanceUntil(.openingDoor)

        #expect(engine.apply(.selectFloor(3)) == .rejected(.elevatorBusy))
    }

    @Test func requestDuringClosingIsRejected() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(2))
        engine.advanceUntil(.closingDoor)

        #expect(engine.apply(.selectFloor(3)) == .rejected(.elevatorBusy))
    }

    @Test func repeatedBusyRequestLeavesEntireStateUnchanged() {
        var engine = makeEngine()
        _ = engine.apply(.selectFloor(4))
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(4))

        #expect(result == .rejected(.elevatorBusy))
        #expect(engine.state == stateBefore)
    }

    @Test func repeatedCurrentFloorRequestLeavesEntireStateUnchanged() {
        var engine = makeEngine()
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(1))

        #expect(result == .rejected(.destinationIsCurrentFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func everyReachableInvalidCommandLeavesEntireStateUnchanged() {
        var engine = makeEngine()

        for command in [PlayerCommand.selectFloor(0), .selectFloor(1), .selectFloor(9)] {
            let stateBefore = engine.state
            _ = engine.apply(command)
            #expect(engine.state == stateBefore)
        }

        _ = engine.apply(.selectFloor(8))
        for command in [PlayerCommand.selectFloor(2), .selectFloor(8)] {
            let stateBefore = engine.state
            #expect(engine.apply(command) == .rejected(.elevatorBusy))
            #expect(engine.state == stateBefore)
        }
    }

    @Test func viewModelForwardsValidCommands() {
        let viewModel = makeViewModel()

        viewModel.selectFloor(2)

        #expect(viewModel.gameState.elevator.targetFloor == 2)
        #expect(viewModel.gameState.elevator.motionState == .movingUp)
        #expect(viewModel.lastResult == .accepted(viewModel.gameState))
    }

    @Test func rejectedViewModelCommandDoesNotChangeState() {
        let viewModel = makeViewModel()
        viewModel.selectFloor(4)
        let stateBefore = viewModel.gameState

        viewModel.selectFloor(6)

        #expect(viewModel.lastResult == .rejected(.elevatorBusy))
        #expect(viewModel.gameState == stateBefore)
    }

    @Test func viewModelForwardsPauseAndResumeCommands() {
        let viewModel = makeViewModel()

        viewModel.send(.pauseSimulation)
        #expect(viewModel.gameState.simulationRunState == .paused)
        #expect(viewModel.lastResult == .accepted(viewModel.gameState))

        viewModel.send(.resumeSimulation)
        #expect(viewModel.gameState.simulationRunState == .running)
        #expect(viewModel.lastResult == .accepted(viewModel.gameState))
    }

    @Test func viewModelAdvancesAutomaticSimulationState() {
        let configuration = dispatchTestConfiguration(
            spawnInterval: 1,
            maximumDeltaTime: 1
        )
        let viewModel = GameViewModel(
            configuration: configuration,
            randomSource: SequenceRandomSource(
                integers: [1, 2],
                doubles: [1, 1]
            )
        )
        viewModel.selectFloor(2)

        viewModel.advanceSimulation(by: 1)

        #expect(viewModel.gameState.simulationElapsedTime == 1)
        #expect(viewModel.gameState.passengers.count == 1)
        #expect(viewModel.gameState.elevator.currentFloor == 2)
    }

    @Test func rejectedViewModelCommandWhilePausedDoesNotMutateState() {
        let viewModel = makeViewModel()
        viewModel.send(.pauseSimulation)
        let stateBefore = viewModel.gameState

        viewModel.selectFloor(2)

        #expect(viewModel.lastResult == .rejected(.simulationPaused))
        #expect(viewModel.gameState == stateBefore)
    }

    private func makeEngine(initialFloor: Int = 1) -> SimulationEngine {
        SimulationEngine(
            configuration: dispatchTestConfiguration(initialFloor: initialFloor),
            randomSource: SequenceRandomSource(doubles: [100])
        )
    }

    private func makeViewModel() -> GameViewModel {
        GameViewModel(
            configuration: dispatchTestConfiguration(),
            randomSource: SequenceRandomSource(doubles: [100])
        )
    }
}
