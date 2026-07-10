//
//  ContentView.swift
//  LiftLine
//
//  Created by Castro on 2026-07-10.
//

import SwiftUI

private enum LiftLineLayout {
    static let floorNumbers = Array(stride(from: 8, through: 1, by: -1))
    static let shaftWidth: CGFloat = 92
    static let horizontalPadding: CGFloat = 16
}

private enum LiftLinePalette {
    static let canvas = Color(red: 0.055, green: 0.070, blue: 0.075)
    static let panel = Color(red: 0.105, green: 0.135, blue: 0.140)
    static let shaft = Color(red: 0.075, green: 0.095, blue: 0.100)
    static let line = Color(red: 0.235, green: 0.300, blue: 0.300)
    static let text = Color(red: 0.925, green: 0.950, blue: 0.935)
    static let mutedText = Color(red: 0.560, green: 0.635, blue: 0.625)
    static let teal = Color(red: 0.300, green: 0.820, blue: 0.725)
    static let amber = Color(red: 1.000, green: 0.660, blue: 0.260)
}

struct ContentView: View {
    @State private var viewModel = GameViewModel()

    var body: some View {
        GeometryReader { proxy in
            let controlPanelHeight = min(190, max(156, proxy.size.height * 0.24))

            VStack(spacing: 0) {
                DashboardHeader(
                    gameState: viewModel.gameState,
                    lastResult: viewModel.lastResult
                )
                BuildingView(gameState: viewModel.gameState)
                    .frame(maxHeight: .infinity)
                ControlPanel(
                    onCommand: viewModel.send,
                    onSpawnUpwardPassenger: viewModel.spawnDebugPassenger,
                    onSpawnDownwardPassenger: viewModel.spawnDebugDownwardPassenger
                )
                    .frame(height: controlPanelHeight)
            }
        }
        .background(LiftLinePalette.canvas.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

private struct DashboardHeader: View {
    let gameState: GameState
    let lastResult: SimulationResult?

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                HUDMetric(title: "SCORE", value: "1,240")
                HUDMetric(
                    title: "DELIVERED",
                    value: "\(gameState.deliveredPassengerCount)"
                )
                HUDMetric(
                    title: "WAITING",
                    value: "\(gameState.waitingPassengerCount)"
                )
            }

            Rectangle()
                .fill(LiftLinePalette.line)
                .frame(height: 1)

            HStack(spacing: 10) {
                HUDStatusMetric(
                    title: "FLOOR",
                    value: "\(gameState.elevator.currentFloor)",
                    valueColor: LiftLinePalette.text
                )
                HUDStatusMetric(
                    title: "DOORS",
                    value: gameState.elevator.doorState == .open ? "OPEN" : "CLOSED",
                    valueColor: LiftLinePalette.teal
                )
                HUDStatusMetric(
                    title: "LOAD",
                    value: "\(gameState.elevator.occupancy)/\(gameState.elevator.capacity)",
                    valueColor: LiftLinePalette.text
                )
                HUDStatusMetric(
                    title: "STATUS",
                    value: statusText,
                    valueColor: statusColor
                )
            }
        }
        .padding(.horizontal, LiftLineLayout.horizontalPadding)
        .padding(.top, 12)
        .padding(.bottom, 14)
        .background(LiftLinePalette.panel)
    }

    private var statusText: String {
        guard let lastResult else {
            return "READY"
        }

        switch lastResult {
        case .accepted(_):
            return "OK"
        case .rejected(let reason):
            switch reason {
            case .atMinimumFloor:
                return "AT BOTTOM"
            case .atMaximumFloor:
                return "AT TOP"
            case .doorOpen:
                return "CLOSE DOOR"
            case .elevatorNotAlignedWithValidFloor:
                return "NOT ALIGNED"
            case .doorAlreadyOpen:
                return "ALREADY OPEN"
            case .doorAlreadyClosed:
                return "ALREADY CLOSED"
            case .invalidPassengerFloor:
                return "BAD FLOOR"
            case .passengerOriginMatchesDestination:
                return "BAD ROUTE"
            }
        }
    }

    private var statusColor: Color {
        guard let lastResult else {
            return LiftLinePalette.mutedText
        }

        switch lastResult {
        case .accepted(_):
            return LiftLinePalette.teal
        case .rejected(_):
            return LiftLinePalette.amber
        }
    }
}

private struct HUDMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.mutedText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(LiftLinePalette.text)
                .contentTransition(.identity)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title.capitalized): \(value)")
    }
}

private struct HUDStatusMetric: View {
    let title: String
    let value: String
    let valueColor: Color

    var body: some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.mutedText)

            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title.capitalized): \(value)")
    }
}

private struct BuildingView: View {
    let gameState: GameState

    @Namespace private var elevatorAnimation

    var body: some View {
        GeometryReader { proxy in
            let rowHeight = min(
                78,
                max(38, proxy.size.height / CGFloat(LiftLineLayout.floorNumbers.count))
            )

            VStack(spacing: 0) {
                ForEach(LiftLineLayout.floorNumbers, id: \.self) { floor in
                    FloorRow(
                        floor: floor,
                        rowHeight: rowHeight,
                        elevator: gameState.elevator,
                        passengers: gameState.waitingPassengers(at: floor),
                        elevatorAnimation: elevatorAnimation
                    )
                }
            }
            .padding(.horizontal, LiftLineLayout.horizontalPadding)
            .padding(.vertical, 4)
            .animation(
                .easeInOut(duration: 0.35),
                value: gameState.elevator.currentFloor
            )
        }
    }
}

private struct FloorRow: View {
    let floor: Int
    let rowHeight: CGFloat
    let elevator: ElevatorState
    let passengers: [Passenger]
    let elevatorAnimation: Namespace.ID

    var body: some View {
        HStack(spacing: 10) {
            Text("\(floor)")
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.mutedText)
                .frame(width: 22)

            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(LiftLinePalette.line)
                    .frame(height: 1)

                HStack(spacing: 8) {
                    FloorPassengers(passengers: passengers)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .clipped()
                    ElevatorShaftCell(
                        floor: floor,
                        rowHeight: rowHeight,
                        elevator: elevator,
                        elevatorAnimation: elevatorAnimation
                    )
                }
            }
        }
        .frame(height: rowHeight)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Floor \(floor)")
    }
}

private struct FloorPassengers: View {
    let passengers: [Passenger]

    var body: some View {
        let display = WaitingPassengerDisplay(passengers: passengers)

        HStack(spacing: 8) {
            ForEach(display.visiblePassengers) { passenger in
                PassengerMarker(passenger: passenger)
            }

            if display.overflowCount > 0 {
                Text("+\(display.overflowCount)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(LiftLinePalette.mutedText)
                    .fixedSize()
                    .accessibilityLabel(
                        "\(display.overflowCount) additional waiting passengers"
                    )
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}

private struct PassengerMarker: View {
    let passenger: Passenger

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(LiftLinePalette.teal)
                .frame(width: 18, height: 18)
                .overlay {
                    Circle()
                        .stroke(LiftLinePalette.canvas, lineWidth: 2)
                }

            Text("\(passenger.destinationFloor)")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.teal)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Passenger going to floor \(passenger.destinationFloor)"
        )
    }
}

private struct ElevatorShaftCell: View {
    let floor: Int
    let rowHeight: CGFloat
    let elevator: ElevatorState
    let elevatorAnimation: Namespace.ID

    private var isCarFloor: Bool {
        floor == elevator.currentFloor
    }

    var body: some View {
        ZStack {
            Rectangle()
                .fill(LiftLinePalette.shaft)
                .overlay {
                    Rectangle()
                        .stroke(LiftLinePalette.line, lineWidth: 1)
                }

            if isCarFloor {
                ElevatorCar(
                    floor: floor,
                    rowHeight: rowHeight,
                    doorState: elevator.doorState
                )
                .matchedGeometryEffect(id: "elevator-car", in: elevatorAnimation)
            }
        }
        .frame(width: LiftLineLayout.shaftWidth, height: rowHeight - 2)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(isCarFloor ? "Elevator car at floor \(floor)" : "Elevator shaft")
    }
}

private struct ElevatorCar: View {
    let floor: Int
    let rowHeight: CGFloat
    let doorState: DoorState

    var body: some View {
        ZStack {
            LiftLinePalette.canvas

            HStack(spacing: doorState == .open ? 18 : 1) {
                Rectangle()
                    .fill(LiftLinePalette.amber)
                Rectangle()
                    .fill(LiftLinePalette.amber)
            }
            .padding(3)

            if doorState == .closed {
                Text("LIFT")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(LiftLinePalette.canvas)
            }
        }
        .frame(width: 68, height: max(26, min(54, rowHeight * 0.78)))
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .stroke(LiftLinePalette.text.opacity(0.45), lineWidth: 1)
        }
        .animation(.easeInOut(duration: 0.2), value: doorState)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "Elevator car at floor \(floor), doors \(doorState == .open ? "open" : "closed")"
        )
    }
}

private struct ControlPanel: View {
    let onCommand: (PlayerCommand) -> Void
    let onSpawnUpwardPassenger: () -> Void
    let onSpawnDownwardPassenger: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Rectangle()
                .fill(LiftLinePalette.line)
                .frame(height: 1)

            Text("CONTROLS")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.mutedText)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                DebugSpawnButton(
                    title: "SPAWN 1 TO 4",
                    accessibilityLabel: "Spawn passenger from floor 1 to floor 4",
                    action: onSpawnUpwardPassenger
                )
                DebugSpawnButton(
                    title: "SPAWN 6 TO 2",
                    accessibilityLabel: "Spawn passenger from floor 6 to floor 2",
                    action: onSpawnDownwardPassenger
                )
            }

            HStack(spacing: 8) {
                ControlButton(
                    title: "UP",
                    systemImage: "chevron.up",
                    command: .moveUp,
                    onCommand: onCommand
                )
                ControlButton(
                    title: "DOWN",
                    systemImage: "chevron.down",
                    command: .moveDown,
                    onCommand: onCommand
                )
                ControlButton(
                    title: "OPEN",
                    systemImage: "arrow.left.and.right",
                    command: .openDoor,
                    onCommand: onCommand
                )
                ControlButton(
                    title: "CLOSE",
                    systemImage: "xmark",
                    command: .closeDoor,
                    onCommand: onCommand
                )
            }
        }
        .padding(.horizontal, LiftLineLayout.horizontalPadding)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(LiftLinePalette.panel)
    }
}

private struct DebugSpawnButton: View {
    let title: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: "person.badge.plus")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.teal)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 30)
                .background(LiftLinePalette.canvas)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(LiftLinePalette.line, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

private struct ControlButton: View {
    let title: String
    let systemImage: String
    let command: PlayerCommand
    let onCommand: (PlayerCommand) -> Void

    var body: some View {
        Button {
            onCommand(command)
        } label: {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .bold))
                Text(title)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(LiftLinePalette.text)
            .frame(maxWidth: .infinity, minHeight: 68)
            .background(LiftLinePalette.canvas)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(LiftLinePalette.line, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title.capitalized)
    }
}

#Preview("Static Interface") {
    ContentView()
}
