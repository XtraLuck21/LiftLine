//
//  ElevatorPassengerManifest.swift
//  LiftLine
//

struct ElevatorPassengerManifest: Equatable {
    let passengers: [Passenger]

    init(gameState: GameState) {
        passengers = gameState.elevator.passengerIDs.compactMap { passengerID in
            guard let passenger = gameState.passengers.first(where: {
                $0.id == passengerID
            }), passenger.state == .riding else {
                return nil
            }
            return passenger
        }
    }
}
