//
//  GameViewModel.swift
//  LiftLine
//

import Observation

@MainActor
@Observable
final class GameViewModel {
    private var engine: SimulationEngine
    private(set) var lastResult: SimulationResult?

    var gameState: GameState {
        engine.state
    }

    init() {
        engine = SimulationEngine(configuration: .standard)
    }

    init(configuration: GameConfiguration) {
        engine = SimulationEngine(configuration: configuration)
    }

    init(
        configuration: GameConfiguration,
        randomSource: any RandomSource
    ) {
        engine = SimulationEngine(
            configuration: configuration,
            randomSource: randomSource
        )
    }

    func send(_ command: PlayerCommand) {
        lastResult = engine.apply(command)
    }

    func selectFloor(_ floor: Int) {
        send(.selectFloor(floor))
    }

    func spawnDebugPassenger() {
        lastResult = engine.spawnDebugPassenger()
    }

    func spawnDebugDownwardPassenger() {
        lastResult = engine.spawnDebugDownwardPassenger()
    }

    func advanceSimulation(by deltaTime: Double) {
        engine.advance(by: deltaTime)
    }

    func togglePause() {
        send(gameState.isPaused ? .resumeSimulation : .pauseSimulation)
    }
}
