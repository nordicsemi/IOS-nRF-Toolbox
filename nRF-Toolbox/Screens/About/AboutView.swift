//
//  AboutView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 11/3/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - AboutView

struct AboutView: View {
    
    // MARK: Environment
    
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: view
    
    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    AppIconView()
                        .frame(width: 104, height: 104)
                        .iridescence()
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.white.opacity(0.3), lineWidth: 0.75))
                        .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
                        .background {
                            LivingGradient(colors: [.nordicBlue, .nordicLake, .nordicSky], speed: 0.4)
                                .frame(width: 190, height: 190)
                                .clipShape(Circle())
                                .blur(radius: 40)
                                .opacity(0.55)
                        }
                        .padding(.top, 8)
                    
                    VStack(spacing: 2) {
                        Text("nRF Toolbox")
                            .font(.title.weight(.bold))
                        
                        Text("Version \(Constant.appVersion(forBundleWithClass: DeviceDetailsViewModel.self))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .listRowBackground(Color.clear)
            }
            
            Section("Description") {
                Text("""
                nRF Toolbox is a multi-purpose container app providing access to multiple Bluetooh Low Energy profiles:
                
                • Quick Start
                • Monitoring & Diagnostic
                • Cycling Speed and Cadence
                • Running Speed and Cadence
                • Heart Rate Monitor
                • Blood Pressure Monitor
                • Health Thermometer Monitor
                • Glucose Monitor
                • Continuous Glucose Monitor
                • LED and Button Service
                • Battery Level
                • Throughput
                """)
                .font(.callout)
                .padding(.vertical, 4)
            }
             
            Section("Requirements") {
                TileLabel(title: "Supported firmware flashed on device", systemImage: "cpu", tint: .nordicLake)
                
                TileLabel(title: "Device powered ON", systemImage: "bolt.fill", tint: .nordicSun)
                
                TileLabel(title: "Device in advertising range", systemImage: "wave.3.up", tint: .nordicPower)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("About App")
        .navigationBarTitleDisplayMode(.inline)
        .presentationDragIndicator(.visible)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Label("Close", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                }
            }
        }
    }
}
