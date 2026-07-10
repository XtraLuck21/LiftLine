//
//  Passenger.swift
//  LiftLine
//

enum PassengerState: Equatable {
    case waiting(currentFloor: Int)
    case riding
    case delivered
}

struct Passenger: Identifiable, Equatable {
    typealias ID = Int

    let id: ID
    let originFloor: Int
    let destinationFloor: Int
    var state: PassengerState

    init(id: ID, originFloor: Int, destinationFloor: Int) {
        precondition(originFloor != destinationFloor)

        self.id = id
        self.originFloor = originFloor
        self.destinationFloor = destinationFloor
        self.state = .waiting(currentFloor: originFloor)
    }
}
