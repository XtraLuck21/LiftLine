//
//  WaitingPassengerDisplay.swift
//  LiftLine
//

struct WaitingPassengerDisplay: Equatable {
    static let maximumVisiblePassengerCount = 4

    let visiblePassengers: [Passenger]
    let overflowCount: Int

    init(passengers: [Passenger]) {
        visiblePassengers = Array(
            passengers.prefix(Self.maximumVisiblePassengerCount)
        )
        overflowCount = max(
            0,
            passengers.count - Self.maximumVisiblePassengerCount
        )
    }
}
