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
        var engine = SimulationEngine()

        let result = engine.spawnPassenger(originFloor: 2, destinationFloor: 5)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.waitingPassengers(at: 2).map(\.id) == [1])
        #expect(engine.state.waitingPassengers(at: 1).isEmpty)
    }

    @Test func debugSpawnUsesTheConfiguredFixedRoute() {
        var engine = SimulationEngine()

        let result = engine.spawnDebugPassenger()

        #expect(result == .accepted(engine.state))
        #expect(engine.state.passengers.first?.originFloor == 1)
        #expect(engine.state.passengers.first?.destinationFloor == 4)
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 1))
    }

    @Test func downwardDebugSpawnUsesTheConfiguredFixedRoute() {
        var engine = SimulationEngine()

        let result = engine.spawnDebugDownwardPassenger()

        #expect(result == .accepted(engine.state))
        #expect(engine.state.passengers.first?.originFloor == 6)
        #expect(engine.state.passengers.first?.destinationFloor == 2)
    }

    @Test func downwardDebugPassengerWaitsOnFloor6() {
        var engine = SimulationEngine()

        _ = engine.spawnDebugDownwardPassenger()

        #expect(engine.state.waitingPassengers(at: 6).map(\.id) == [1])
        #expect(engine.state.waitingPassengers(at: 2).isEmpty)
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 6))
    }

    @Test func downwardDebugPassengerBoardsAtFloor6() {
        var engine = SimulationEngine()
        _ = engine.spawnDebugDownwardPassenger()
        moveElevator(&engine, to: 6)

        let result = engine.apply(.openDoor)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.passengerIDs == [1])
        #expect(engine.state.passengers.first?.state == .riding)
    }

    @Test func downwardDebugPassengerExitsAtFloor2() {
        var engine = engineWithDownwardPassengerAboard()
        _ = engine.apply(.closeDoor)
        moveElevator(&engine, to: 2)

        let result = engine.apply(.openDoor)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func downwardPassengerDeliveryIsCountedExactlyOnce() {
        var engine = engineWithDownwardPassengerAboard()
        _ = engine.apply(.closeDoor)
        moveElevator(&engine, to: 2)
        _ = engine.apply(.openDoor)
        let stateAfterDelivery = engine.state

        let repeatedResult = engine.apply(.openDoor)

        #expect(repeatedResult == .rejected(.doorAlreadyOpen))
        #expect(engine.state == stateAfterDelivery)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func fourWaitingPassengersHaveNoDisplayOverflow() {
        let display = WaitingPassengerDisplay(
            passengers: makeWaitingPassengers(count: 4)
        )

        #expect(display.visiblePassengers.count == 4)
        #expect(display.overflowCount == 0)
    }

    @Test func fiveWaitingPassengersHaveOneDisplayOverflow() {
        let display = WaitingPassengerDisplay(
            passengers: makeWaitingPassengers(count: 5)
        )

        #expect(display.visiblePassengers.count == 4)
        #expect(display.overflowCount == 1)
    }

    @Test func twelveWaitingPassengersHaveEightDisplayOverflow() {
        let display = WaitingPassengerDisplay(
            passengers: makeWaitingPassengers(count: 12)
        )

        #expect(display.visiblePassengers.count == 4)
        #expect(display.overflowCount == 8)
    }

    @Test func hiddenOverflowPassengerRemainsAuthoritativeAndCanBoard() {
        var engine = SimulationEngine(
            configuration: GameConfiguration(elevatorCapacity: 5)
        )
        for _ in 0..<5 {
            _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        }
        let display = WaitingPassengerDisplay(
            passengers: engine.state.waitingPassengers(at: 1)
        )

        _ = engine.apply(.openDoor)

        #expect(display.visiblePassengers.map(\.id) == [1, 2, 3, 4])
        #expect(display.overflowCount == 1)
        #expect(engine.state.passengers.count == 5)
        #expect(engine.state.elevator.passengerIDs == [1, 2, 3, 4, 5])
        #expect(engine.state.waitingPassengerCount == 0)
    }

    @Test func rejectedCommandLeavesDownwardPassengerStateUnchanged() {
        var engine = SimulationEngine()
        _ = engine.spawnDebugDownwardPassenger()
        let stateBefore = engine.state

        let result = engine.apply(.moveDown)

        #expect(result == .rejected(.atMinimumFloor))
        #expect(engine.state == stateBefore)
    }

    @Test func routeWithMatchingOriginAndDestinationIsRejected() {
        var engine = SimulationEngine()
        let stateBefore = engine.state

        let result = engine.spawnPassenger(originFloor: 3, destinationFloor: 3)

        #expect(result == .rejected(.passengerOriginMatchesDestination))
        #expect(engine.state == stateBefore)
    }

    @Test func passengerBoardsWhenDoorOpensAtOrigin() {
        var engine = SimulationEngine()
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)

        let result = engine.apply(.openDoor)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.passengerIDs == [1])
        #expect(engine.state.passengers.first?.state == .riding)
        #expect(engine.state.waitingPassengerCount == 0)
    }

    @Test func passengerDoesNotBoardFromAnotherFloor() {
        var engine = SimulationEngine()
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)

        _ = engine.apply(.openDoor)

        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 2))
    }

    @Test func passengerRemainsWaitingWhenElevatorIsFull() {
        var engine = SimulationEngine(
            configuration: GameConfiguration(elevatorCapacity: 1)
        )
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 5)

        _ = engine.apply(.openDoor)

        #expect(engine.state.elevator.passengerIDs == [1])
        #expect(engine.state.elevator.occupancy == 1)
        #expect(engine.state.passengers.first(where: { $0.id == 2 })?.state == .waiting(currentFloor: 1))
    }

    @Test func passengerExitsWhenDoorOpensAtDestination() {
        var engine = engineWithPassengerAtDestination()

        let result = engine.apply(.openDoor)

        #expect(result == .accepted(engine.state))
        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func deliveredCountIncrementsExactlyOnce() {
        var engine = engineWithPassengerAtDestination()
        _ = engine.apply(.openDoor)
        let deliveredCount = engine.state.deliveredPassengerCount

        let repeatedResult = engine.apply(.openDoor)

        #expect(repeatedResult == .rejected(.doorAlreadyOpen))
        #expect(deliveredCount == 1)
        #expect(engine.state.deliveredPassengerCount == deliveredCount)
    }

    @Test func deliveredPassengerIsRemovedFromActiveTransportationState() {
        var engine = engineWithPassengerAtDestination()

        _ = engine.apply(.openDoor)

        #expect(engine.state.passengers.isEmpty)
        #expect(engine.state.elevator.passengerIDs.isEmpty)
        #expect(engine.state.waitingPassengerCount == 0)
    }

    @Test func repeatedOpenDoesNotBoardPassengerTwice() {
        var engine = SimulationEngine()
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        _ = engine.apply(.openDoor)
        let stateBefore = engine.state

        let result = engine.apply(.openDoor)

        #expect(result == .rejected(.doorAlreadyOpen))
        #expect(engine.state == stateBefore)
        #expect(engine.state.elevator.passengerIDs == [1])
    }

    @Test func repeatedOpenDoesNotDeliverPassengerTwice() {
        var engine = engineWithPassengerAtDestination()
        _ = engine.apply(.openDoor)
        let stateBefore = engine.state

        let result = engine.apply(.openDoor)

        #expect(result == .rejected(.doorAlreadyOpen))
        #expect(engine.state == stateBefore)
        #expect(engine.state.deliveredPassengerCount == 1)
    }

    @Test func rejectedOpenAndMovementDoNotChangePassengerState() {
        var engine = SimulationEngine()
        _ = engine.apply(.openDoor)
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        let stateBefore = engine.state

        let openResult = engine.apply(.openDoor)
        let moveResult = engine.apply(.moveUp)

        #expect(openResult == .rejected(.doorAlreadyOpen))
        #expect(moveResult == .rejected(.doorOpen))
        #expect(engine.state == stateBefore)
        #expect(engine.state.passengers.first?.state == .waiting(currentFloor: 1))
    }

    @Test func exitingOccursBeforeBoardingAtTheSameFloor() {
        var engine = SimulationEngine(
            configuration: GameConfiguration(elevatorCapacity: 1)
        )
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        _ = engine.apply(.openDoor)
        _ = engine.apply(.closeDoor)
        moveElevator(&engine, to: 4)
        _ = engine.spawnPassenger(originFloor: 4, destinationFloor: 6)

        _ = engine.apply(.openDoor)

        #expect(engine.state.deliveredPassengerCount == 1)
        #expect(engine.state.elevator.passengerIDs == [2])
        #expect(engine.state.passengers.count == 1)
        #expect(engine.state.passengers.first?.state == .riding)
    }

    @Test func completeStateIsUnchangedAfterRejectedCommandWithPassengers() {
        var engine = SimulationEngine()
        _ = engine.spawnPassenger(originFloor: 2, destinationFloor: 4)
        let stateBefore = engine.state

        let result = engine.apply(.moveDown)

        #expect(result == .rejected(.atMinimumFloor))
        #expect(engine.state == stateBefore)
    }

    private func engineWithPassengerAtDestination() -> SimulationEngine {
        var engine = SimulationEngine()
        _ = engine.spawnPassenger(originFloor: 1, destinationFloor: 4)
        _ = engine.apply(.openDoor)
        _ = engine.apply(.closeDoor)
        moveElevator(&engine, to: 4)
        return engine
    }

    private func engineWithDownwardPassengerAboard() -> SimulationEngine {
        var engine = SimulationEngine()
        _ = engine.spawnDebugDownwardPassenger()
        moveElevator(&engine, to: 6)
        _ = engine.apply(.openDoor)
        return engine
    }

    private func makeWaitingPassengers(count: Int) -> [Passenger] {
        (1...count).map { passengerID in
            Passenger(
                id: passengerID,
                originFloor: 1,
                destinationFloor: 4
            )
        }
    }

    private func moveElevator(_ engine: inout SimulationEngine, to floor: Int) {
        while engine.state.elevator.currentFloor < floor {
            _ = engine.apply(.moveUp)
        }
        while engine.state.elevator.currentFloor > floor {
            _ = engine.apply(.moveDown)
        }
    }
}
