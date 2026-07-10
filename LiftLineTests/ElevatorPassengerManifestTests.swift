//
//  ElevatorPassengerManifestTests.swift
//  LiftLineTests
//

import Testing
@testable import LiftLine

@MainActor
struct ElevatorPassengerManifestTests {

    @Test func passengerIDsResolveToPassengersInManifestOrder() {
        let firstPassenger = ridingPassenger(id: 1, destinationFloor: 4)
        let secondPassenger = ridingPassenger(id: 2, destinationFloor: 7)
        let state = gameState(
            passengers: [firstPassenger, secondPassenger],
            passengerIDs: [2, 1]
        )

        let manifest = ElevatorPassengerManifest(gameState: state)

        #expect(manifest.passengers.map(\.id) == [2, 1])
        #expect(manifest.passengers.map(\.destinationFloor) == [7, 4])
    }

    @Test func emptyElevatorProducesEmptyManifest() {
        let manifest = ElevatorPassengerManifest(gameState: GameState())

        #expect(manifest.passengers.isEmpty)
    }

    @Test func oneRidingPassengerProducesOneManifestItem() {
        let passenger = ridingPassenger(id: 1, destinationFloor: 4)
        let state = gameState(passengers: [passenger], passengerIDs: [1])

        let manifest = ElevatorPassengerManifest(gameState: state)

        #expect(manifest.passengers == [passenger])
    }

    @Test func fourRidingPassengersProduceFourManifestItems() {
        let passengers = (1...4).map { passengerID in
            ridingPassenger(
                id: passengerID,
                destinationFloor: passengerID + 1
            )
        }
        let state = gameState(
            passengers: passengers,
            passengerIDs: [1, 2, 3, 4]
        )

        let manifest = ElevatorPassengerManifest(gameState: state)

        #expect(manifest.passengers.count == 4)
        #expect(manifest.passengers.map(\.destinationFloor) == [2, 3, 4, 5])
    }

    @Test func deliveredPassengerIsExcludedFromManifest() {
        var passenger = ridingPassenger(id: 1, destinationFloor: 4)
        passenger.state = .delivered
        let state = gameState(passengers: [passenger], passengerIDs: [1])

        let manifest = ElevatorPassengerManifest(gameState: state)

        #expect(manifest.passengers.isEmpty)
    }

    @Test func waitingPassengerIsExcludedFromManifest() {
        let passenger = Passenger(id: 1, originFloor: 1, destinationFloor: 4)
        let state = gameState(passengers: [passenger], passengerIDs: [1])

        let manifest = ElevatorPassengerManifest(gameState: state)

        #expect(manifest.passengers.isEmpty)
    }

    @Test func validManifestCountMatchesAuthoritativeOccupancy() {
        let passengers = [
            ridingPassenger(id: 1, destinationFloor: 4),
            ridingPassenger(id: 2, destinationFloor: 7),
            ridingPassenger(id: 3, destinationFloor: 2)
        ]
        let state = gameState(
            passengers: passengers,
            passengerIDs: [1, 2, 3]
        )

        let manifest = ElevatorPassengerManifest(gameState: state)

        #expect(manifest.passengers.count == state.elevator.occupancy)
    }

    private func ridingPassenger(
        id: Passenger.ID,
        destinationFloor: Int
    ) -> Passenger {
        var passenger = Passenger(
            id: id,
            originFloor: 1,
            destinationFloor: destinationFloor
        )
        passenger.state = .riding
        return passenger
    }

    private func gameState(
        passengers: [Passenger],
        passengerIDs: [Passenger.ID]
    ) -> GameState {
        var state = GameState()
        state.passengers = passengers
        state.elevator.passengerIDs = passengerIDs
        return state
    }
}
