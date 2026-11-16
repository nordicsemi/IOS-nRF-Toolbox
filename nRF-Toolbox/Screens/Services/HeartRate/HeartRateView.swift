//
//  HeartRateView.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 25/10/2023.
//  Created by Dinesh Harjani on 5/12/24.
//  Copyright © 2024 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import Charts
import iOS_Common_Libraries

// MARK: - HeartRateChart

struct HeartRateChart: View {
    
    @Environment(HeartRateViewModel.self) private var viewModel: HeartRateViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(viewModel.data.last?.measurement.heartRateValue ?? 0)")
                    .font(.system(size: 52, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                
                Text("BPM")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                BeatingHeart(bpm: Int(viewModel.data.last?.measurement.heartRateValue ?? 0))
            }
            
            HeartRateZonePill(bpm: Int(viewModel.data.last?.measurement.heartRateValue ?? 0))
        
            @Bindable var bindableVM = viewModel
            Chart {
                ForEach(viewModel.data, id: \.date) { value in
                    AreaMark(
                        x: .value("Date", value.date),
                        y: .value("Heart Rate", value.measurement.heartRateValue)
                    )
                    .foregroundStyle(LinearGradient(colors: [Color.nordicRed.opacity(0.3), Color.nordicRed.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                    
                    LineMark(
                        x: .value("Date", value.date),
                        y: .value("Heart Rate", value.measurement.heartRateValue)
                    )
                    .foregroundStyle(Color.nordicRed)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                }
                .interpolationMethod(.catmullRom)
            }
            .frame(height: 160)
            .chartXScale(domain: [viewModel.minDate, viewModel.maxDate], range: .plotDimension(padding: 8))
            .chartXAxis(.hidden)
            .chartYScale(domain: [viewModel.lowest, viewModel.highest], range: .plotDimension(padding: 8))
            .chartYAxis {
                AxisMarks(position: .trailing) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 3]))
                        .foregroundStyle(.quaternary)
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            .chartScrollableAxes(.horizontal)
            .chartXVisibleDomain(length: viewModel.visibleDomain)
            .chartScrollPosition(x: $bindableVM.scrollPosition)
            
            let lastMeasurement = viewModel.data.last
            let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            LazyVGrid(columns: columns, spacing: 12) {
                if let lastMeasurement {
                    StatTile(title: "Sensor Contact",
                             value: lastMeasurement.measurement.sensorContact.description,
                             systemImage: "hand.rays.fill", tint: .nordicLake, compact: true)
                    
                    StatTile(title: "Burnt Calories",
                             value: "\(lastMeasurement.measurement.energyExpended ?? 0)",
                             systemImage: "bolt.fill", tint: .nordicFall)
                    
                    StatTile(title: "RR Intervals",
                             value: "\(lastMeasurement.measurement.intervals?.count ?? 0)",
                             systemImage: "arrow.left.and.right.circle", tint: .nordicRed)
                }
                
                if let sensorLocation = viewModel.location {
                    StatTile(title: "Location", value: sensorLocation.description,
                             systemImage: "figure.dance", tint: .nordicPink, compact: true)
                }
            }
            
            RefreshCaloriesCounterView()
        }
        .padding(.vertical, 4)
    }
}

struct RefreshCaloriesCounterView: View {
    
    @Environment(HeartRateViewModel.self) private var viewModel: HeartRateViewModel
    
    @State var showAlert = false
    
    var body: some View {
        if (viewModel.caloriesResetState != .unavailable) {
            HStack {
                Spacer() // Pushes the button to the right
                
                ZStack {
                    ProgressView()
                        .fixedCircularProgressView()
                        .centered()
                        .listRowSeparator(.hidden)
                        .hidden(viewModel.caloriesResetState != .inProgress)
                    
                    Button("Reset calories") {
                        viewModel.resetMeasurement()
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .controlSize(.small)
                    .hidden(viewModel.caloriesResetState != .available)
                }.fixedSize()
            }.alert("Error occured",isPresented: $showAlert, actions: {
                Button("OK") {
                    viewModel.clearControlPointError()
                }
            })
            
        }
    }
}

extension View {
    
    @ViewBuilder
    func hidden(_ shouldHide: Bool) -> some View {
        if shouldHide {
            self.hidden()
        } else {
            self
        }
    }
}

// MARK: - HeartRateView

struct HeartRateView: View {
    
    // MARK: Environment
    
    @Environment(HeartRateViewModel.self) private var viewModel: HeartRateViewModel
    
    // MARK: view
    
    var body: some View {
        if viewModel.data.isEmpty {
            NoContentView(title: "No Heart Rate Data", systemImage: "waveform.path.ecg.rectangle")
        } else {
            HeartRateChart()
        }
    }
}


private struct BeatingHeart: View {
    
    let bpm: Int
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        TimelineView(.animation(paused: reduceMotion || bpm <= 0)) { timeline in
            let beat = beatScale(at: timeline.date.timeIntervalSinceReferenceDate)
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.18 * beat))
                    .frame(width: 64, height: 64)
                    .scaleEffect(0.8 + beat * 0.5)
                    .blur(radius: 4)
                Image(systemName: "heart.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(LinearGradient(colors: [.pink, .red], startPoint: .top, endPoint: .bottom))
                    .scaleEffect(1 + beat * 0.16)
                    .shadow(color: .red.opacity(0.45 * beat), radius: 10)
            }
        }
        .frame(width: 64, height: 64)
        .accessibilityHidden(true)
    }
    
    private func beatScale(at time: TimeInterval) -> Double {
        guard bpm > 0 else { return 0 }
        let phase = (time * Double(bpm) / 60).truncatingRemainder(dividingBy: 1)
        let first = exp(-pow((phase - 0.08) / 0.05, 2))
        let second = 0.6 * exp(-pow((phase - 0.26) / 0.06, 2))
        return first + second
    }
}

private struct HeartRateZonePill: View {
    
    let bpm: Int
    
    private var zone: (String, String, Color) {
        switch bpm {
        case ..<1: ("Waiting for data", "hourglass", .secondary)
        case ..<60: ("Resting", "moon.zzz.fill", .indigo)
        case ..<100: ("Normal", "checkmark.circle.fill", .green)
        case ..<140: ("Fat burn", "flame.fill", .orange)
        case ..<170: ("Cardio", "bolt.heart.fill", .red)
        default: ("Peak", "exclamationmark.triangle.fill", .pink)
        }
    }
    
    var body: some View {
        StatusPill(text: LocalizedStringKey(zone.0), systemImage: zone.1, tint: zone.2)
            .contentTransition(.interpolate)
            .animation(.smooth, value: zone.0)
    }
}
