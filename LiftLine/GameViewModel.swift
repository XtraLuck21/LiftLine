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

    func send(_ command: PlayerCommand) {
        lastResult = engine.apply(command)
    }

    func spawnDebugPassenger() {
        lastResult = engine.spawnDebugPassenger()
    }

    func spawnDebugDownwardPassenger() {
        lastResult = engine.spawnDebugDownwardPassenger()
    }
}
