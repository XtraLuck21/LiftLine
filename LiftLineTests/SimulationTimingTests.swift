//
//  SimulationTimingTests.swift
//  LiftLineTests
//

import Testing
@testable import LiftLine

struct SequenceRandomSource: RandomSource {
    private let integers: [Int]
    private let doubles: [Double]
    private var integerIndex = 0
    private var doubleIndex = 0

    init(integers: [Int] = [], doubles: [Double]) {
        self.integers = integers
        self.doubles = doubles
    }

    mutating func nextInt(in range: ClosedRange<Int>) -> Int {
        precondition(integerIndex < integers.count)
        let value = integers[integerIndex]
        integerIndex += 1
        precondition(range.contains(value))
        return value
    }

    mutating func nextDouble(in range: ClosedRange<Double>) -> Double {
        precondition(doubleIndex < doubles.count)
        let value = doubles[doubleIndex]
        doubleIndex += 1
        precondition(range.contains(value))
        return value
    }
}

@MainActor
struct SimulationTimingTests {

    @Test func sameRandomSequenceProducesTheSameSpawnSequence() {
        let source = SequenceRandomSource(
            integers: [1, 2, 6, 1],
            doubles: [1, 1, 1]
        )
        var firstEngine = SimulationEngine(
            configuration: configuration(),
            randomSource: source
        )
        var secondEngine = SimulationEngine(
            configuration: configuration(),
            randomSource: source
        )

        firstEngine.advance(by: 2)
        secondEngine.advance(by: 2)

        #expect(firstEngine.state == secondEngine.state)
        #expect(firstEngine.state.passengers.map(\.originFloor) == [1, 6])
        #expect(firstEngine.state.passengers.map(\.destinationFloor) == [4, 2])
    }

    @Test func automaticPassengerSpawnsAtTheConfiguredInterval() {
        var engine = SimulationEngine(
            configuration: configuration(spawnInterval: 3),
            randomSource: SequenceRandomSource(
                integers: [2, 4],
                doubles: [3, 3]
            )
        )

        engine.advance(by: 3)

        #expect(engine.state.passengers.count == 1)
        #expect(engine.state.simulationElapsedTime == 3)
        #expect(engine.state.timeUntilNextPassengerSpawn == 3)
    }

    @Test func automaticPassengerDoesNotSpawnBeforeTheInterval() {
        var engine = SimulationEngine(
            configuration: configuration(spawnInterval: 3),
            randomSource: SequenceRandomSource(doubles: [3])
        )

        engine.advance(by: 2.5)

        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.timeUntilNextPassengerSpawn == 0.5)
    }

    @Test func eachSpawnIntervalComesFromTheInjectedRandomSource() {
        let configuration = GameConfiguration(
            minimumPassengerSpawnInterval: 1,
            maximumPassengerSpawnInterval: 3,
            maximumDeltaTime: 10
        )
        var engine = SimulationEngine(
            configuration: configuration,
            randomSource: SequenceRandomSource(
                integers: [1, 2, 6, 1],
                doubles: [1, 3, 2]
            )
        )

        engine.advance(by: 1)
        #expect(engine.state.passengers.count == 1)
        #expect(engine.state.timeUntilNextPassengerSpawn == 3)

        engine.advance(by: 2)
        #expect(engine.state.passengers.count == 1)
        #expect(engine.state.timeUntilNextPassengerSpawn == 1)

        engine.advance(by: 1)
        #expect(engine.state.passengers.count == 2)
        #expect(engine.state.timeUntilNextPassengerSpawn == 2)
    }

    @Test func generatedOriginAndDestinationAlwaysDiffer() {
        var engine = SimulationEngine(
            configuration: configuration(),
            randomSource: SequenceRandomSource(
                integers: [4, 3],
                doubles: [1, 1]
            )
        )

        engine.advance(by: 1)

        let passenger = engine.state.passengers[0]
        #expect(passenger.originFloor == 4)
        #expect(passenger.destinationFloor == 5)
        #expect(passenger.originFloor != passenger.destinationFloor)
    }

    @Test func generatedPassengerCanTravelUpward() {
        var engine = SimulationEngine(
            configuration: configuration(),
            randomSource: SequenceRandomSource(
                integers: [1, 2],
                doubles: [1, 1]
            )
        )

        engine.advance(by: 1)

        #expect(engine.state.passengers[0].originFloor == 1)
        #expect(engine.state.passengers[0].destinationFloor == 4)
    }

    @Test func generatedPassengerCanTravelDownward() {
        var engine = SimulationEngine(
            configuration: configuration(),
            randomSource: SequenceRandomSource(
                integers: [6, 1],
                doubles: [1, 1]
            )
        )

        engine.advance(by: 1)

        #expect(engine.state.passengers[0].originFloor == 6)
        #expect(engine.state.passengers[0].destinationFloor == 2)
    }

    @Test func generatedFloorsRemainInsideTheBuilding() {
        var engine = SimulationEngine(
            configuration: configuration(),
            randomSource: SequenceRandomSource(
                integers: [1, 6, 8, 0],
                doubles: [1, 1, 1]
            )
        )

        engine.advance(by: 2)

        #expect(engine.state.passengers.map(\.originFloor) == [1, 8])
        #expect(engine.state.passengers.map(\.destinationFloor) == [8, 1])
        #expect(engine.state.passengers.allSatisfy {
            engine.state.building.contains($0.originFloor)
                && engine.state.building.contains($0.destinationFloor)
        })
    }

    @Test func multipleAutomaticSpawnsRemainDeterministic() {
        var engine = SimulationEngine(
            configuration: configuration(),
            randomSource: SequenceRandomSource(
                integers: [1, 0, 2, 1, 3, 2],
                doubles: [1, 1, 1, 1]
            )
        )

        engine.advance(by: 3)

        #expect(engine.state.passengers.map(\.id) == [1, 2, 3])
        #expect(engine.state.passengers.map(\.originFloor) == [1, 2, 3])
        #expect(engine.state.passengers.map(\.destinationFloor) == [2, 3, 4])
    }

    @Test func waitingTimeIncreasesOnlyForWaitingPassengers() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.spawnDebugPassenger()

        engine.advance(by: 2)

        #expect(engine.state.passengers[0].waitingTime == 2)
    }

    @Test func ridingPassengerDoesNotAccumulateWaitingTime() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.spawnDebugPassenger()
        engine.serviceFloor(1)
        let waitingTimeAfterBoarding = engine.state.passengers[0].waitingTime

        engine.advance(by: 2)

        #expect(engine.state.passengers[0].state == .riding)
        #expect(engine.state.passengers[0].waitingTime == waitingTimeAfterBoarding)
    }

    @Test func deliveredPassengerDoesNotAccumulateWaitingTime() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.spawnDebugPassenger()
        engine.serviceFloor(1)
        engine.dispatch(to: 4)

        engine.advance(by: 2)

        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func waitingTimeStopsAfterPassengerBoards() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.spawnDebugPassenger()
        engine.advance(by: 2)
        engine.serviceFloor(1)
        let waitingTimeAfterBoarding = engine.state.passengers[0].waitingTime

        engine.advance(by: 3)

        #expect(engine.state.passengers[0].state == .riding)
        #expect(engine.state.passengers[0].waitingTime == waitingTimeAfterBoarding)
    }

    @Test func averageCurrentWaitingTimeUsesOnlyWaitingPassengers() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.spawnDebugPassenger()
        engine.advance(by: 2)
        _ = engine.spawnDebugDownwardPassenger()
        engine.advance(by: 2)

        #expect(engine.state.passengers.map(\.waitingTime) == [4, 2])
        #expect(engine.state.averageCurrentWaitingTime == 3)
    }

    @Test func zeroWaitingPassengersHasZeroAverageWaitingTime() {
        let engine = engineWithLongSpawnInterval()

        #expect(engine.state.averageCurrentWaitingTime == 0)
    }

    @Test func pausingStopsSimulationElapsedTime() {
        var engine = engineWithLongSpawnInterval()
        engine.advance(by: 1)
        _ = engine.apply(.pauseSimulation)
        let elapsedTime = engine.state.simulationElapsedTime

        engine.advance(by: 5)

        #expect(engine.state.simulationElapsedTime == elapsedTime)
    }

    @Test func pausingStopsPassengerSpawnCountdown() {
        var engine = engineWithLongSpawnInterval()
        engine.advance(by: 1)
        _ = engine.apply(.pauseSimulation)
        let countdown = engine.state.timeUntilNextPassengerSpawn

        engine.advance(by: 5)

        #expect(engine.state.timeUntilNextPassengerSpawn == countdown)
    }

    @Test func pausingStopsWaitingTimeAccumulation() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.spawnDebugPassenger()
        engine.advance(by: 1)
        _ = engine.apply(.pauseSimulation)
        let waitingTime = engine.state.passengers[0].waitingTime

        engine.advance(by: 5)

        #expect(engine.state.passengers[0].waitingTime == waitingTime)
    }

    @Test func noAutomaticPassengerSpawnsWhilePaused() {
        var engine = SimulationEngine(
            configuration: configuration(),
            randomSource: SequenceRandomSource(doubles: [1])
        )
        _ = engine.apply(.pauseSimulation)

        engine.advance(by: 10)

        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.timeUntilNextPassengerSpawn == 1)
    }

    @Test func resumingContinuesFromThePriorCountdown() {
        var engine = SimulationEngine(
            configuration: configuration(spawnInterval: 3),
            randomSource: SequenceRandomSource(
                integers: [1, 2],
                doubles: [3, 3]
            )
        )
        engine.advance(by: 1)
        _ = engine.apply(.pauseSimulation)
        engine.advance(by: 10)
        _ = engine.apply(.resumeSimulation)

        engine.advance(by: 2)

        #expect(engine.state.simulationElapsedTime == 3)
        #expect(engine.state.passengers.count == 1)
    }

    @Test func resumingDoesNotCreateATimeJump() {
        var engine = engineWithLongSpawnInterval()
        engine.advance(by: 1)
        _ = engine.apply(.pauseSimulation)
        engine.advance(by: 100)
        _ = engine.apply(.resumeSimulation)
        let elapsedTimeBeforeNextUpdate = engine.state.simulationElapsedTime

        engine.advance(by: 0.5)

        #expect(elapsedTimeBeforeNextUpdate == 1)
        #expect(engine.state.simulationElapsedTime == 1.5)
    }

    @Test func commandsAndDebugSpawnsAreRejectedWhilePaused() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.apply(.pauseSimulation)
        let stateBefore = engine.state

        let commandResult = engine.apply(.selectFloor(2))
        let upwardSpawnResult = engine.spawnDebugPassenger()
        let downwardSpawnResult = engine.spawnDebugDownwardPassenger()

        #expect(commandResult == .rejected(.simulationPaused))
        #expect(upwardSpawnResult == .rejected(.simulationPaused))
        #expect(downwardSpawnResult == .rejected(.simulationPaused))
        #expect(engine.state == stateBefore)
    }

    @Test func rejectedPausedCommandLeavesCompleteStateUnchanged() {
        var engine = engineWithLongSpawnInterval()
        _ = engine.spawnDebugPassenger()
        engine.advance(by: 2)
        _ = engine.apply(.pauseSimulation)
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(2))

        #expect(result == .rejected(.simulationPaused))
        #expect(engine.state == stateBefore)
    }

    @Test func resumeWhileRunningIsRejectedWithoutMutation() {
        var engine = engineWithLongSpawnInterval()
        let stateBefore = engine.state

        let result = engine.apply(.resumeSimulation)

        #expect(result == .rejected(.simulationAlreadyRunning))
        #expect(engine.state == stateBefore)
    }

    @Test func identicalDeltaSequencesProduceIdenticalState() {
        let source = SequenceRandomSource(
            integers: [1, 2, 6, 1],
            doubles: [1, 1, 1]
        )
        var firstEngine = SimulationEngine(
            configuration: configuration(),
            randomSource: source
        )
        var secondEngine = SimulationEngine(
            configuration: configuration(),
            randomSource: source
        )

        for deltaTime in [0.25, 0.5, 0.75, 0.5] {
            firstEngine.advance(by: deltaTime)
            secondEngine.advance(by: deltaTime)
        }

        #expect(firstEngine.state == secondEngine.state)
    }

    @Test func largeDeltaIsClampedToConfiguredMaximum() {
        var engine = SimulationEngine(
            configuration: configuration(
                spawnInterval: 100,
                maximumDeltaTime: 0.25
            ),
            randomSource: SequenceRandomSource(doubles: [100])
        )

        engine.advance(by: 10)

        #expect(engine.state.simulationElapsedTime == 0.25)
        #expect(engine.state.timeUntilNextPassengerSpawn == 99.75)
    }

    @Test func spawnCountdownCarriesAcrossSmallUpdates() {
        var engine = SimulationEngine(
            configuration: configuration(),
            randomSource: SequenceRandomSource(
                integers: [1, 2],
                doubles: [1, 1]
            )
        )

        engine.advance(by: 0.25)
        engine.advance(by: 0.25)
        engine.advance(by: 0.25)
        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.timeUntilNextPassengerSpawn == 0.25)

        engine.advance(by: 0.25)
        #expect(engine.state.passengers.count == 1)
        #expect(engine.state.timeUntilNextPassengerSpawn == 1)
    }

    @Test func oneLargeUpdateMatchesEquivalentSmallUpdatesWhenUnclamped() {
        let source = SequenceRandomSource(
            integers: [1, 2, 6, 1],
            doubles: [1, 1, 1]
        )
        var largeUpdateEngine = SimulationEngine(
            configuration: configuration(),
            randomSource: source
        )
        var smallUpdateEngine = SimulationEngine(
            configuration: configuration(),
            randomSource: source
        )

        largeUpdateEngine.advance(by: 2.5)
        for _ in 0..<5 {
            smallUpdateEngine.advance(by: 0.5)
        }

        #expect(largeUpdateEngine.state == smallUpdateEngine.state)
        #expect(largeUpdateEngine.state.passengers.map(\.waitingTime) == [1.5, 0.5])
    }

    @Test func automaticPassengerBoardsAndExitsUsingExistingRules() {
        var engine = SimulationEngine(
            configuration: GameConfiguration(
                minimumPassengerSpawnInterval: 1,
                maximumPassengerSpawnInterval: 100,
                maximumDeltaTime: 10
            ),
            randomSource: SequenceRandomSource(
                integers: [1, 2],
                doubles: [1, 100]
            )
        )
        engine.advance(by: 1)

        engine.serviceFloor(1)
        #expect(engine.state.elevator.passengerIDs == [1])

        engine.dispatch(to: 4)

        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func automaticPassengerBoardingStillEnforcesCapacity() {
        var engine = SimulationEngine(
            configuration: GameConfiguration(
                minimumPassengerSpawnInterval: 1,
                maximumPassengerSpawnInterval: 100,
                maximumDeltaTime: 10
            ),
            randomSource: SequenceRandomSource(
                integers: Array(repeating: [1, 0], count: 5).flatMap { $0 },
                doubles: [1, 1, 1, 1, 1, 100]
            )
        )
        engine.advance(by: 5)

        engine.serviceFloor(1)

        #expect(engine.state.elevator.occupancy == 4)
        #expect(engine.state.waitingPassengerCount == 1)
        #expect(engine.state.passengers.first(where: { $0.id == 5 })?.state == .waiting(currentFloor: 1))
    }

    private func configuration(
        spawnInterval: Double = 1,
        maximumDeltaTime: Double = 10
    ) -> GameConfiguration {
        GameConfiguration(
            minimumPassengerSpawnInterval: spawnInterval,
            maximumPassengerSpawnInterval: spawnInterval,
            maximumDeltaTime: maximumDeltaTime
        )
    }

    private func engineWithLongSpawnInterval() -> SimulationEngine {
        SimulationEngine(
            configuration: configuration(spawnInterval: 100),
            randomSource: SequenceRandomSource(doubles: [100])
        )
    }

}
