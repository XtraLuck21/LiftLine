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
    var body: some View {
        GeometryReader { proxy in
            let controlPanelHeight = min(190, max(156, proxy.size.height * 0.24))

            VStack(spacing: 0) {
                DashboardHeader()
                BuildingView()
                    .frame(maxHeight: .infinity)
                ControlPanel()
                    .frame(height: controlPanelHeight)
            }
        }
        .background(LiftLinePalette.canvas.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

private struct DashboardHeader: View {
    var body: some View {
        HStack(spacing: 10) {
            HUDMetric(title: "SCORE", value: "1,240")
            HUDMetric(title: "DELIVERED", value: "6")
            HUDMetric(title: "WAITING", value: "4")
        }
        .padding(.horizontal, LiftLineLayout.horizontalPadding)
        .padding(.top, 12)
        .padding(.bottom, 14)
        .background(LiftLinePalette.panel)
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
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title.capitalized): \(value)")
    }
}

private struct BuildingView: View {
    var body: some View {
        GeometryReader { proxy in
            let rowHeight = min(
                78,
                max(38, proxy.size.height / CGFloat(LiftLineLayout.floorNumbers.count))
            )

            VStack(spacing: 0) {
                ForEach(LiftLineLayout.floorNumbers, id: \.self) { floor in
                    FloorRow(floor: floor, rowHeight: rowHeight)
                }
            }
            .padding(.horizontal, LiftLineLayout.horizontalPadding)
            .padding(.vertical, 4)
        }
    }
}

private struct FloorRow: View {
    let floor: Int
    let rowHeight: CGFloat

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
                    FloorPassengers(floor: floor)
                    Spacer(minLength: 4)
                    ElevatorShaftCell(isCarFloor: floor == 1, rowHeight: rowHeight)
                }
            }
        }
        .frame(height: rowHeight)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Floor \(floor)")
    }
}

private struct FloorPassengers: View {
    let floor: Int

    @ViewBuilder
    var body: some View {
        switch floor {
        case 8:
            PassengerMarker(destination: 2)
        case 6:
            PassengerMarker(destination: 4)
        case 5:
            PassengerMarker(destination: 8)
        case 3:
            HStack(spacing: 8) {
                PassengerMarker(destination: 7)
                PassengerMarker(destination: 1)
            }
        case 2:
            PassengerMarker(destination: 6)
        case 1:
            PassengerMarker(destination: 5)
        default:
            EmptyView()
        }
    }
}

private struct PassengerMarker: View {
    let destination: Int

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(LiftLinePalette.teal)
                .frame(width: 18, height: 18)
                .overlay {
                    Circle()
                        .stroke(LiftLinePalette.canvas, lineWidth: 2)
                }

            Text("\(destination)")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.teal)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Passenger going to floor \(destination)")
    }
}

private struct ElevatorShaftCell: View {
    let isCarFloor: Bool
    let rowHeight: CGFloat

    var body: some View {
        ZStack {
            Rectangle()
                .fill(LiftLinePalette.shaft)
                .overlay {
                    Rectangle()
                        .stroke(LiftLinePalette.line, lineWidth: 1)
                }

            if isCarFloor {
                ElevatorCar(rowHeight: rowHeight)
            }
        }
        .frame(width: LiftLineLayout.shaftWidth, height: rowHeight - 2)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(isCarFloor ? "Elevator car at floor 1" : "Elevator shaft")
    }
}

private struct ElevatorCar: View {
    let rowHeight: CGFloat

    var body: some View {
        VStack(spacing: 2) {
            Text("LIFT")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
            Rectangle()
                .fill(LiftLinePalette.canvas.opacity(0.75))
                .frame(height: 2)
        }
        .foregroundStyle(LiftLinePalette.canvas)
        .frame(width: 68, height: max(26, min(54, rowHeight * 0.78)))
        .background(LiftLinePalette.amber)
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .stroke(LiftLinePalette.text.opacity(0.45), lineWidth: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Elevator car at floor 1")
    }
}

private struct ControlPanel: View {
    var body: some View {
        VStack(spacing: 10) {
            Rectangle()
                .fill(LiftLinePalette.line)
                .frame(height: 1)

            Text("CONTROLS")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(LiftLinePalette.mutedText)

            HStack(spacing: 8) {
                ControlButton(title: "UP", systemImage: "chevron.up")
                ControlButton(title: "DOWN", systemImage: "chevron.down")
                ControlButton(title: "OPEN", systemImage: "arrow.left.and.right")
                ControlButton(title: "CLOSE", systemImage: "xmark")
            }
        }
        .padding(.horizontal, LiftLineLayout.horizontalPadding)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(LiftLinePalette.panel)
    }
}

private struct ControlButton: View {
    let title: String
    let systemImage: String

    var body: some View {
        Button(action: {}) {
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
