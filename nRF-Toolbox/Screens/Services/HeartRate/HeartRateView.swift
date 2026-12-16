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

    private let tint = Color.red.mix(with: .nordicPink, by: 0.25)

    var body: some View {
        let bpm = Int(viewModel.data.last?.measurement.heartRateValue ?? 0)
        VStack(spacing: 14) {
            VStack(spacing: 2) {
                BeatingHeart(bpm: bpm)
                
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(bpm)")
                        .font(.system(size: 58, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .contentTransition(.numericText(value: Double(bpm)))
                    
                    Text("BPM")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.inkMuted)
                }
                
                HeartRateZonePill(bpm: bpm)
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
        
            @Bindable var bindableVM = viewModel
            let peak = viewModel.data.max(by: { $0.measurement.heartRateValue < $1.measurement.heartRateValue })
            Chart {
                ForEach(viewModel.data, id: \.date) { value in
                    AreaMark(
                        x: .value("Date", value.date),
                        yStart: .value("Minimum", viewModel.lowest),
                        yEnd: .value("Heart Rate", value.measurement.heartRateValue)
                    )
                    .foregroundStyle(LinearGradient(colors: [tint.opacity(0.42), tint.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                    .interpolationMethod(.catmullRom)
                    
                    LineMark(
                        x: .value("Date", value.date),
                        y: .value("Heart Rate", value.measurement.heartRateValue)
                    )
                    .foregroundStyle(tint.mix(with: .white, by: 0.3))
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.catmullRom)

                    if value.date == viewModel.data.last?.date {
                        PointMark(
                            x: .value("Date", value.date),
                            y: .value("Heart Rate", value.measurement.heartRateValue)
                        )
                        .symbol {
                            Circle()
                                .fill(.white)
                                .frame(width: 11, height: 11)
                                .overlay(Circle().stroke(tint, lineWidth: 3))
                                .shadow(color: tint, radius: 6)
                        }
                    }
                }

                if let peak, viewModel.data.count > 2 {
                    PointMark(
                        x: .value("Date", peak.date),
                        y: .value("Heart Rate", peak.measurement.heartRateValue)
                    )
                    .symbolSize(40)
                    .foregroundStyle(.white)
                    .annotation(position: .top, spacing: 4, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        VStack(spacing: 0) {
                            Text("\(peak.measurement.heartRateValue)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                            Text("peak")
                                .font(.caption2)
                                .foregroundStyle(Color.inkMuted)
                        }
                    }
                }
            }
            .shadow(color: tint.opacity(0.5), radius: 6)
            .frame(height: 170)
            .chartXScale(domain: [viewModel.minDate, viewModel.maxDate], range: .plotDimension(padding: 8))
            .chartXAxis(.hidden)
            .chartYScale(domain: [viewModel.lowest, viewModel.highest], range: .plotDimension(padding: 8))
            .chartYAxis {
                AxisMarks(position: .trailing) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.white.opacity(0.08))
                    AxisValueLabel()
                        .font(.caption2)
                        .foregroundStyle(Color.inkMuted)
                }
            }
            .chartScrollableAxes(.horizontal)
            .chartXVisibleDomain(length: viewModel.visibleDomain)
            .chartScrollPosition(x: $bindableVM.scrollPosition)
            
            HStack {
                SilkscreenLabel(text: "HR Measurement · 0x2A37")
                Spacer()
                SilkscreenLabel(text: "\(viewModel.data.count) samples", tint: tint.mix(with: .white, by: 0.3))
            }
            
            let lastMeasurement = viewModel.data.last
            let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
            LazyVGrid(columns: columns, spacing: 10) {
                if let lastMeasurement {
                    StatTile(title: "Sensor Contact",
                             value: lastMeasurement.measurement.sensorContact.description,
                             systemImage: "hand.rays.fill", tint: .nordicGlow, compact: true)
                    
                    StatTile(title: "Burnt Calories",
                             value: "\(lastMeasurement.measurement.energyExpended ?? 0)",
                             systemImage: "bolt.fill", tint: .nordicSand)
                    
                    StatTile(title: "RR Intervals",
                             value: "\(lastMeasurement.measurement.intervals?.count ?? 0)",
                             systemImage: "arrow.left.and.right.circle", tint: tint)
                }
                
                if let sensorLocation = viewModel.location {
                    StatTile(title: "Location", value: sensorLocation.description,
                             systemImage: "figure.dance", tint: .nordicPink, compact: true)
                }
            }
            
            RefreshCaloriesCounterView()
        }
        .padding(.vertical, 6)
    }
}

struct RefreshCaloriesCounterView: View {
    
    @Environment(HeartRateViewModel.self) private var viewModel: HeartRateViewModel
    
    @State var showAlert = false
    
    var body: some View {
        if (viewModel.caloriesResetState != .unavailable) {
            HStack {
                Spacer()
                
                if viewModel.caloriesResetState == .inProgress {
                    ProgressView()
                        .tint(Color.nordicSand)
                        .frame(height: 36)
                } else if viewModel.caloriesResetState == .available {
                    Button {
                        viewModel.resetMeasurement()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Reset calories")
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.nordicSand)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background {
                            Capsule(style: .continuous)
                                .fill(Color.nordicSand.opacity(0.14))
                                .overlay(Capsule(style: .continuous).strokeBorder(Color.nordicSand.opacity(0.35), lineWidth: 0.75))
                        }
                    }
                    .buttonStyle(PressableCardStyle())
                }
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
            HeartRateEmptyState()
        } else {
            HeartRateChart()
        }
    }
}


private struct BeatingHeart: View {
    
    let bpm: Int
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: reduceMotion || bpm <= 0)) { timeline in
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
        case ..<1: ("Waiting for data", "hourglass", .nordicGlow)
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

private struct HeartRateEmptyState: View {
    
    var body: some View {
        VStack(spacing: 10) {
            IconTile(systemName: "waveform.path.ecg.rectangle", tint: .red, size: 52)
            Text("No Heart Rate Data")
                .font(.headline)
                .foregroundStyle(.white)
            SilkscreenLabel(text: "Waiting for notifications · 0x2A37")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
}
