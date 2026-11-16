//
//  SensorCalibrationScreen.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 21/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - SensorCalibrationScreen

struct SensorCalibrationScreen: View {
    
    // MARK: Environment
    
    @Environment(SensorCalibrationViewModel.self) private var viewModel: SensorCalibrationViewModel
    
    // MARK: Private Properties
    
    @Environment(\.dismiss) var dismiss
    
    @State private var resetCumulativeValueDisabled = false
    @State private var startSensorCalibrationDisabled = false
    
    // MARK: view
    
    var body: some View {
        @Bindable var viewModel = viewModel
        List {
            Group {
            Section {
                VStack(spacing: 8) {
                    ChipGlyph(image: Image(systemName: "lines.measurement.horizontal"), tint: .cyan, size: 60)
                    Text("Sensor Calibration")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    SilkscreenLabel(text: "SC Control Point · 0x2A55")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
            }
            
            if (viewModel.isOperationInProgress) {
                ProgressView()
                    .fixedCircularProgressView()
                    .centered()
                    .listRowSeparator(.hidden)
            } else {
                if viewModel.setCumulativeValueEnabled {
                    onlyButtonSection(
                        header: "Reset Distance",
                        footer: "Reset total distance to 0",
                        buttonTitle: "Reset Cumulative Value",
                        action: {
                            Task {
                                await viewModel.resetCumulativeValue()
                            }
                        },
                        buttonDisabled: $resetCumulativeValueDisabled)
                }
                
                if viewModel.startSensorCalibrationEnabled {
                    onlyButtonSection(
                        header: "Calibrate Sensor",
                        footer: "Initiate the sensor calibration procedure",
                        buttonTitle: "Start Sensor Calibration",
                        action: {
                            Task {
                                await viewModel.startSensorCalibration()
                            }
                        },
                        buttonDisabled: $startSensorCalibrationDisabled)
                }
                
                if viewModel.sensorLocationEnabled {
                    section(
                        header: "Sensor Location",
                        footer: "Update the value of the Sensor Location",
                        buttonTitle: "Update Location",
                        buttonDisabled: $viewModel.updateSensorLocationDisabled) {
                            viewModel.updateSensorLocationDisabled = true
                            Task {
                                await viewModel.updateSensorLocation()
                            }
                        } content: {
                            // TECHNICAL DEBT: Blinking Picker. Not critical but annoying.
                            Picker("Location", selection: $viewModel.pickerSensorLocation) {
                                ForEach(viewModel.availableSensorLocations, id: \.rawValue) {
                                    Text($0.description)
                                        .tag($0.rawValue)
                                }
                            }
                        }
                }
            }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen(glow: .cyan)
        .navigationTitle("Sensor Calibration")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.navigationStack)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
            }
        }
        
        //        .errorAlert(error: $environment.alertError)
    }
    
    @ViewBuilder
    private func onlyButtonSection(header: String, footer: String, buttonTitle: String,
                                   action: @escaping () async -> (),
                                   buttonDisabled: Binding<Bool>) -> some View {
        section(header: header, footer: footer, buttonTitle: buttonTitle,
                buttonDisabled: buttonDisabled) {
            buttonDisabled.wrappedValue = true
            Task {
                await action()
            }
            buttonDisabled.wrappedValue = false
        } content: {
            EmptyView()
        }
    }
    
    @ViewBuilder
    private func section<C: View>(header: String, footer: String, buttonTitle: String,
                                  buttonDisabled: Binding<Bool>, buttonAction: @escaping () -> (),
                                  content: () -> C) -> some View {
        Section {
            content()
            
            Button(buttonTitle, action: buttonAction)
                .buttonStyle(GlassCapsuleButtonStyle(tint: .nordicGlow))
                .disabled(buttonDisabled.wrappedValue)
                .listRowSeparator(.hidden)
        } header: {
            Text(header)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .textCase(nil)
        } footer: {
            Text(footer)
                .foregroundStyle(Color.inkMuted)
        }
    }
}
