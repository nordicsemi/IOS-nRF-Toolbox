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
                
                if #available(iOS 18.0, *) {
                    Image(systemName: "heart.fill")
                        .font(.title)
                        .foregroundStyle(Color.nordicRed)
                        .symbolEffect(.bounce.up, options: .repeat(.periodic(delay: 0.1)))
                } else {
                    Image(systemName: "heart.fill")
                        .font(.title)
                        .foregroundStyle(Color.nordicRed)
                }
            }
        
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
                             systemImage: "hand.rays.fill", tint: .nordicLake)
                    
                    StatTile(title: "Burnt Calories",
                             value: "\(lastMeasurement.measurement.energyExpended ?? 0)",
                             systemImage: "bolt.fill", tint: .nordicFall)
                    
                    StatTile(title: "RR Intervals",
                             value: "\(lastMeasurement.measurement.intervals?.count ?? 0)",
                             systemImage: "arrow.left.and.right.circle", tint: .nordicRed)
                }
                
                if let sensorLocation = viewModel.location {
                    StatTile(title: "Location", value: sensorLocation.description,
                             systemImage: "figure.dance", tint: .nordicPink)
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
