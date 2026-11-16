//
//  RunningServiceScreen.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 16/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - RunningServiceView

struct RunningServiceView: View {
    
    // MARK: Environment
    
    @Environment(RunningServiceViewModel.Environment.self) private var environment: RunningServiceViewModel.Environment
    
    // MARK: Properties
    
    private static let list = ListFormatter()
    
    @State private var showSensorCalibration = false
    
    // MARK: view
    
    var body: some View {
        GlowArcGauge(
            value: environment.instantaneousSpeed.map { String(format: "%.1f", $0.value) } ?? "-.-",
            unit: environment.instantaneousSpeed?.unit.symbol ?? "m/s",
            fraction: (environment.instantaneousSpeed?.converted(to: .metersPerSecond).value ?? 0) / 7,
            caption: environment.instantaneousCadence.map { "\($0) steps/min" } ?? "Waiting for data",
            code: "RSC 0x2A53",
            tint: Color.cyan.mix(with: .nordicGlow, by: 0.3)
        )
        .listRowSeparator(.hidden)
        
        RunningValuesGrid()
            .listRowSeparator(.hidden)
        
        if let featureList = Self.list.string(from: environment.features.toArray()) {
            VStack(alignment: .leading, spacing: 6) {
                SilkscreenLabel(text: "Supported features")
                Text(featureList)
                    .font(.caption)
                    .foregroundStyle(Color.inkMuted)
            }
            .padding(.vertical, 4)
        }
        
        if (environment.isSensorCalibrationAvailable == true) {
            Button("Sensor Calibration", systemImage: "lines.measurement.horizontal") {
                showSensorCalibration = true
            }
            .buttonStyle(GlassCapsuleButtonStyle(tint: .nordicGlow))
            .sheet(isPresented: $showSensorCalibration, content: {
                if let viewModel = environment.sensorCalibrationViewModel {
                    NavigationStack {
                        SensorCalibrationScreen()
                            .environment(viewModel)
                    }
                    .oceanSheet()
                }
            })
            .centered()
        }
    }
}
