//
//  PassengerFlowTests.swift
//  LiftLineTests
//

import Testing
@testable import LiftLine

@MainActor
struct PassengerFlowTests {
    @Test func passengerCreationUsesDifferentFloorsAndStartsWaiting() {
        let passenger = Passenger(id: 1, originFloor: 1, destinationFloor: 4)

        #expect(passenger.id == 1)
        #expect(passenger.originFloor == 1)
        #expect(passenger.destinationFloor == 4)
        #expect(passenger.state == .waiting(currentFloor: 1))
    }

    @Test func spawnedPassengerAppearsAtTheCorrectWaitingFloor() {
        var engine = makeEngine()

        let result = engine.spawnPassenger(originFloor: 2, destinationFloor: 5)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.waitingPassengers(at: 2).map(\.id) == [1])
        #expect(engine.state.waitingPassengers(at: 1).isEmpty)
    }

    @Test func debugSpawnUsesTheConfiguredFixedRoute() {
        var engine = makeEngine()

        _ = engine.spawnDebugPassenger()

        #expect(engine.state.passengers.first?.originFloor == 1)
        #expect(engine.state.passengers.first?.destinationFloor == 4)
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 1))
    }

    @Test func downwardDebugSpawnUsesTheConfiguredFixedRoute() {
        var engine = makeEngine()

        _ = engine.spawnDebugDownwardPassenger()

        #expect(engine.state.passengers.first?.originFloor == 6)
        #expect(engine.state.passengers.first?.destinationFloor == 2)
    }

    @Test func downwardDebugPassengerWaitsOnFloor6() {
        var engine = makeEngine()
        _ = engine.spawnDebugDownwardPassenger()

        #expect(engine.state.waitingPassengers(at: 6).map(\.id) == [1])
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 6))
    }

    @Test func downwardDebugPassengerBoardsAtFloor6() {
        var engine = makeEngine()
        _ = engine.spawnDebugDownwardPassenger()

        engine.dispatch(to: 6)

        #expect(engine.state.elevator.passengerIDs == [1])
        #expect(engine.state.passengers.first?.state == .riding)
    }

    @Test func downwardDebugPassengerExitsAtFloor2() {
        var engine = engineWithDownwardPassengerAboard()

        engine.dispatch(to: 2)

        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func downwardPassengerDeliveryIsCountedExactlyOnce() {
        var engine = engineWithDownwardPassengerAboard()
        engine.dispatch(to: 2)
        let stateAfterDelivery = engine.state

        let repeatedResult = engine.apply(.selectFloor(2))

        #expect(repeatedResult == .rejected(.destinationIsCurrentFloor))
        #expect(engine.state == stateAfterDelivery)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func fourWaitingPassengersHaveNoDisplayOverflow() {
        let display = WaitingPassengerDisplay(passengers: makeWaitingPassengers(count: 4))
        #expect(display.visiblePassengers.count == 4)
        #expect(display.overflowCount == 0)
    }

    @Test func fiveWaitingPassengersHaveOneDisplayOverflow() {
        let display = WaitingPassengerDisplay(passengers: makeWaitingPassengers(count: 5))
        #expect(display.visiblePassengers.count == 4)
        #expect(display.overflowCount == 1)
    }

    @Test func twelveWaitingPassengersHaveEightDisplayOverflow() {
        let display = WaitingPassengerDisplay(passengers: makeWaitingPassengers(count: 12))
        #expect(display.visiblePassengers.count == 4)
        #expect(display.overflowCount == 8)
    }

    @Test func hiddenOverflowPassengerRemainsAuthoritativeAndCanBoard() {
        var engine = makeEngine(capacity: 5)
        for _ in 0..<5 {
            _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        }
        let display = WaitingPassengerDisplay(
            passengers: engine.state.waitingPassengers(at: 1)
        )

        engine.serviceFloor(1)

        #expect(display.visiblePassengers.map(\.id) == [1, 2, 3, 4])
        #expect(display.overflowCount == 1)
        #expect(engine.state.elevator.passengerIDs == [1, 2, 3, 4, 5])
        #expect(engine.state.waitingPassengerCount == 0)
    }

    @Test func rejectedCommandLeavesDownwardPassengerStateUnchanged() {
        var engine = makeEngine()
        _ = engine.spawnDebugDownwardPassenger()
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(1))

        #expect(result == .rejected(.destinationIsCurrentFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func routeWithMatchingOriginAndDestinationIsRejected() {
        var engine = makeEngine()
        let stateBefore = engine.state

        let result = engine.spawnPassenger(originFloor: 3, destinationFloor: 3)

        #expect(result == .rejected(.passengerOriginMatchesDestination))
        #expect(engine.state == stateBefore)
    }

    @Test func passengerBoardsWhenDoorOpensAtOrigin() {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)

        engine.serviceFloor(1)

        #expect(engine.state.elevator.passengerIDs == [1])
        #expect(engine.state.passengers.first?.state == .riding)
        #expect(engine.state.waitingPassengerCount == 0)
    }

    @Test func passengerDoesNotBoardFromIntermediateFloor() {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)

        engine.dispatch(to: 3)

        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 2))
    }

    @Test func passengerRemainsWaitingWhenElevatorIsFull() {
        var engine = makeEngine(capacity: 1)
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 5)

        engine.serviceFloor(1)

        #expect(engine.state.elevator.passengerIDs == [1])
        #expect(engine.state.elevator.occupancy == 1)
        #expect(engine.state.passengers.first(where: { $0.id == 2 })?.state == .waiting(currentFloor: 1))
    }

    @Test func passengerExitsWhenDoorOpensAtDestination() {
        var engine = engineWithPassengerAboard()

        engine.dispatch(to: 4)

        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func deliveredCountIncrementsExactlyOnce() {
        var engine = engineWithPassengerAboard()
        engine.dispatch(to: 4)
        let stateAfterDelivery = engine.state

        _ = engine.apply(.selectFloor(4))

        #expect(engine.state == stateAfterDelivery)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func deliveredPassengerIsRemovedFromActiveTransportationState() {
        var engine = engineWithPassengerAboard()

        engine.dispatch(to: 4)

        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.waitingPassengerCount == 0)
    }

    @Test func rejectedRequestDoesNotBoardPassengerTwice() {
        var engine = engineWithPassengerAboard()
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(engine.state.elevator.currentFloor))

        #expect(result == .rejected(.destinationIsCurrentFloor))
        #expect(engine.state == stateBefore)
        #expect(engine.state.elevator.passengerIDs == [1])
    }

    @Test func rejectedRequestDoesNotDeliverPassengerTwice() {
        var engine = engineWithPassengerAboard()
        engine.dispatch(to: 4)
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(4))

        #expect(result == .rejected(.destinationIsCurrentFloor))
        #expect(engine.state == stateBefore)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func rejectedBusyRequestDoesNotChangePassengerState() {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)
        _ = engine.apply(.selectFloor(3))
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(2))

        #expect(result == .rejected(.elevatorBusy))
        #expect(engine.state == stateBefore)
    }

    @Test func exitingOccursBeforeBoardingAtTheSameFloor() {
        var engine = makeEngine(capacity: 1)
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        engine.serviceFloor(1)
        _ = engine.spawnPassenger(originFloor: 4, destinationFloor: 6)

        engine.dispatch(to: 4)

        #expect(engine.state.deliveredPassengerCount == 1)
        #expect(engine.state.elevator.passengerIDs == [2])
        #expect(engine.state.passengers.first?.state == .riding)
    }

    @Test func completeStateIsUnchangedAfterRejectedCommandWithPassengers() {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)
        let stateBefore = engine.state

        let result = engine.apply(.selectFloor(0))

        #expect(result == .rejected(.invalidDestinationFloor))
        #expect(engine.state == stateBefore)
    }

    private func engineWithPassengerAboard() -> SimulationEngine {
        var engine = makeEngine()
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        engine.serviceFloor(1)
        return engine
    }

    private func engineWithDownwardPassengerAboard() -> SimulationEngine {
        var engine = makeEngine()
        _ = engine.spawnDebugDownwardPassenger()
        engine.dispatch(to: 6)
        return engine
    }

    private func makeWaitingPassengers(count: Int) -> [Passenger] {
        (1...count).map {
            Passenger(id: $0, originFloor: 1, destinationFloor: 4)
        }
    }

    private func makeEngine(capacity: Int = 4) -> SimulationEngine {
        SimulationEngine(
            configuration: dispatchTestConfiguration(capacity: capacity),
            randomSource: SequenceRandomSource(doubles: [100])
        )
    }
}
