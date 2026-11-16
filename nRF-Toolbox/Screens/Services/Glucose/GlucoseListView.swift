//
//  GlucoseListView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 12/6/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - GlucoseListView

struct GlucoseListView: View {
    
    // MARK: Environment
    
    @Environment(GlucoseViewModel.self) private var viewModel: GlucoseViewModel
    
    // MARK: Private Properties
    
    private let measurements: [GlucoseMeasurement]
    
    // MARK: init
    
    init(_ measurements: [GlucoseMeasurement]) {
        self.measurements = measurements
    }
    
    // MARK: view
    
    var body: some View {
        List {
            Group {
                Section {
                    ForEach(measurements, id: \.sequenceNumber) { value in
                        GlucoseMeasurementView(sequenceNumber: value.sequenceNumber,
                                               measurement: value.measurement,
                                               sensor: value.sensorString(),
                                               location: value.locationString(),
                                               status: value.statusString(),
                                               dateString: value.toStringDate())
                    }
                
                    if viewModel.inFlightRequest != nil {
                        ProgressView()
                            .tint(.nordicGlow)
                            .controlSize(.large)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                    } else if measurements.isEmpty {
                        OceanEmptyState(symbol: "syringe.fill", tint: .orange, title: "No Records", message: "No Glucose Data has been received yet.", code: "Record Access · 0x2A52")
                    }
                } footer: {
                    HStack {
                        SilkscreenLabel(text: "\(measurements.count) Records")
                        Spacer()
                        SilkscreenLabel(text: "RACP · 0x2A52")
                    }
                    .padding(.top, 4)
                }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen(glow: .orange)
        .navigationTitle("Glucose Records")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.requestRecords(.allRecords)
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
            }
        }
    }
}

private struct OceanEmptyState: View {
    
    let symbol: String
    let tint: Color
    let title: LocalizedStringKey
    let message: LocalizedStringKey?
    var code: String?
    
    var body: some View {
        VStack(spacing: 10) {
            IconTile(systemName: symbol, tint: tint, size: 52)
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
            }
            if let code {
                SilkscreenLabel(text: code)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }
}
