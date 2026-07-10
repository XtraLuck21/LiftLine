//
//  LiftLineTests.swift
//  LiftLineTests
//

import Testing
@testable import LiftLine

struct LiftLineTests {

    @Test
    @MainActor
    func initialState() {
        let engine = SimulationEngine(
            configuration: .standard,
            randomSource: SequenceRandomSource(doubles: [3])
        )

        #expect(engine.state.building.minimumFloor == 1)
        #expect(engine.state.building.maximumFloor == 8)
        #expect(engine.state.elevator.currentFloor == 1)
        #expect(engine.state.elevator.doorState == .closed)
        #expect(engine.state.elevator.motionState == .idle)
        #expect(engine.state.elevator.capacity == 4)
        #expect(engine.state.simulationElapsedTime == 0)
        #expect(engine.state.simulationRunState == .running)
        #expect(engine.state.timeUntilNextPassengerSpawn == 3)
        #expect(engine.state.averageCurrentWaitingTime == 0)
    }

    @Test func movingFromFloor1ToFloor2() {
        var engine = SimulationEngine()

        let result = engine.apply(.moveUp)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.currentFloor == 2)
    }

    @Test func movingFromFloor2ToFloor1() {
        var engine = SimulationEngine()
        _ = engine.apply(.moveUp)

        let result = engine.apply(.moveDown)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.currentFloor == 1)
    }

    @Test func movingDownAtFloor1IsRejectedWithoutMutation() {
        var engine = SimulationEngine()
        let stateBefore = engine.state

        let result = engine.apply(.moveDown)

        #expect(result == .rejected(.atMinimumFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func movingUpAtFloor8IsRejectedWithoutMutation() {
        var engine = SimulationEngine()
        for _ in 1...7 {
            _ = engine.apply(.moveUp)
        }
        let stateBefore = engine.state

        let result = engine.apply(.moveUp)

        #expect(result == .rejected(.atMaximumFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func movingWithTheDoorOpenIsRejectedWithoutMutation() {
        var engine = SimulationEngine()
        _ = engine.apply(.openDoor)
        let stateBefore = engine.state

        let upResult = engine.apply(.moveUp)
        let downResult = engine.apply(.moveDown)

        #expect(upResult == .rejected(.doorOpen))
        #expect(downResult == .rejected(.doorOpen))
        #expect(engine.state == stateBefore)
    }

    @Test func openingTheDoor() {
        var engine = SimulationEngine()

        let result = engine.apply(.openDoor)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.doorState == .open)
    }

    @Test func closingTheDoor() {
        var engine = SimulationEngine()
        _ = engine.apply(.openDoor)

        let result = engine.apply(.closeDoor)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.doorState == .closed)
    }

    @Test func openingAnAlreadyOpenDoorIsRejected() {
        var engine = SimulationEngine()
        _ = engine.apply(.openDoor)

        let result = engine.apply(.openDoor)

        #expect(result == .rejected(.doorAlreadyOpen))
    }

    @Test func closingAnAlreadyClosedDoorIsRejected() {
        var engine = SimulationEngine()

        let result = engine.apply(.closeDoor)

        #expect(result == .rejected(.doorAlreadyClosed))
    }

    @Test func repeatedOpenCommandLeavesTheEntireStateUnchanged() {
        var engine = SimulationEngine()
        _ = engine.apply(.openDoor)
        let stateBefore = engine.state

        let result = engine.apply(.openDoor)

        #expect(result == .rejected(.doorAlreadyOpen))
        #expect(engine.state == stateBefore)
    }

    @Test func repeatedCloseCommandLeavesTheEntireStateUnchanged() {
        var engine = SimulationEngine()
        let stateBefore = engine.state

        let result = engine.apply(.closeDoor)

        #expect(result == .rejected(.doorAlreadyClosed))
        #expect(engine.state == stateBefore)
    }

    @Test func everyReachableInvalidCommandLeavesTheEntireStateUnchanged() {
        var engine = SimulationEngine()

        let bottomState = engine.state
        #expect(engine.apply(.moveDown) == .rejected(.atMinimumFloor))
        #expect(engine.state == bottomState)

        _ = engine.apply(.openDoor)
        let openState = engine.state
        #expect(engine.apply(.openDoor) == .rejected(.doorAlreadyOpen))
        #expect(engine.state == openState)
        #expect(engine.apply(.moveUp) == .rejected(.doorOpen))
        #expect(engine.state == openState)
        #expect(engine.apply(.moveDown) == .rejected(.doorOpen))
        #expect(engine.state == openState)

        _ = engine.apply(.closeDoor)
        let closedState = engine.state
        #expect(engine.apply(.closeDoor) == .rejected(.doorAlreadyClosed))
        #expect(engine.state == closedState)

        for _ in 1...7 {
            _ = engine.apply(.moveUp)
        }
        let topState = engine.state
        #expect(engine.apply(.moveUp) == .rejected(.atMaximumFloor))
        #expect(engine.state == topState)
    }

    @Test
    @MainActor
    func viewModelForwardsValidCommands() {
        let viewModel = GameViewModel()

        viewModel.send(.moveUp)
        #expect(viewModel.gameState.elevator.currentFloor == 2)
        #expect(viewModel.lastResult == .accepted(viewModel.gameState))

        viewModel.send(.openDoor)
        #expect(viewModel.gameState.elevator.doorState == .open)
        #expect(viewModel.lastResult == .accepted(viewModel.gameState))
    }

    @Test
    @MainActor
    func rejectedViewModelCommandDoesNotChangeState() {
        let viewModel = GameViewModel()
        viewModel.send(.openDoor)
        let stateBefore = viewModel.gameState

        viewModel.send(.moveUp)

        #expect(viewModel.lastResult == .rejected(.doorOpen))
        #expect(viewModel.gameState == stateBefore)
    }

    @Test
    @MainActor
    func viewModelForwardsPauseAndResumeCommands() {
        let viewModel = GameViewModel()

        viewModel.send(.pauseSimulation)
        #expect(viewModel.gameState.simulationRunState == .paused)
        #expect(viewModel.lastResult == .accepted(viewModel.gameState))

        viewModel.send(.resumeSimulation)
        #expect(viewModel.gameState.simulationRunState == .running)
        #expect(viewModel.lastResult == .accepted(viewModel.gameState))
    }

    @Test
    @MainActor
    func viewModelAdvancesAutomaticSimulationState() {
        let configuration = GameConfiguration(
            minimumPassengerSpawnInterval: 1,
            maximumPassengerSpawnInterval: 1,
            maximumDeltaTime: 1
        )
        let viewModel = GameViewModel(
            configuration: configuration,
            randomSource: SequenceRandomSource(
                integers: [1, 2],
                doubles: [1, 1]
            )
        )

        viewModel.advanceSimulation(by: 1)

        #expect(viewModel.gameState.simulationElapsedTime == 1)
        #expect(viewModel.gameState.passengers.count == 1)
    }

    @Test
    @MainActor
    func rejectedViewModelCommandWhilePausedDoesNotMutateState() {
        let viewModel = GameViewModel()
        viewModel.send(.pauseSimulation)
        let stateBefore = viewModel.gameState

        viewModel.send(.moveUp)

        #expect(viewModel.lastResult == .rejected(.simulationPaused))
        #expect(viewModel.gameState == stateBefore)
    }
}
