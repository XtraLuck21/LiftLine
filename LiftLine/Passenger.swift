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
    var waitingTime: Double

    init(
        id: ID,
        originFloor: Int,
        destinationFloor: Int,
        waitingTime: Double = 0
    ) {
        precondition(originFloor != destinationFloor)
        precondition(waitingTime >= 0)

        self.id = id
        self.originFloor = originFloor
        self.destinationFloor = destinationFloor
        self.state = .waiting(currentFloor: originFloor)
        self.waitingTime = waitingTime
    }
}
