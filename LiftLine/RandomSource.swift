//
//  RandomSource.swift
//  LiftLine
//

protocol RandomSource {
    mutating func nextInt(in range: ClosedRange<Int>) -> Int
    mutating func nextDouble(in range: ClosedRange<Double>) -> Double
}

struct SystemRandomSource: RandomSource {
    mutating func nextInt(in range: ClosedRange<Int>) -> Int {
        Int.random(in: range)
    }

    mutating func nextDouble(in range: ClosedRange<Double>) -> Double {
        Double.random(in: range)
    }
}
