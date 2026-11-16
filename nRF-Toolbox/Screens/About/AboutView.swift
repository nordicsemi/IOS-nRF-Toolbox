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
            Group {
            Section {
                VStack(spacing: 12) {
                    AppIconView()
                        .frame(width: 104, height: 104)
                        .iridescence()
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 0.75))
                        .background {
                            ChipPins(count: 5, tint: .nordicGlow, length: 7)
                                .padding(.vertical, 22)
                                .frame(width: 104 + 14, height: 104)
                        }
                        .shadow(color: Color.nordicBlue.opacity(0.55), radius: 22, y: 8)
                        .background {
                            Circle()
                                .fill(RadialGradient(colors: [Color.nordicBlue.opacity(0.55), .clear], center: .center, startRadius: 4, endRadius: 100))
                                .frame(width: 220, height: 220)
                                .blur(radius: 12)
                        }
                        .padding(.top, 8)
                    
                    VStack(spacing: 4) {
                        Text("nRF Toolbox")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(.white)
                        
                        Text("Version \(Constant.appVersion(forBundleWithClass: DeviceDetailsViewModel.self))")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color.inkMuted)
                        
                        SilkscreenLabel(text: "Nordic Semiconductor ASA · Trondheim")
                            .padding(.top, 6)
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
                .foregroundStyle(Color.white.opacity(0.88))
                .lineSpacing(3)
                .padding(.vertical, 4)
            }
             
            Section("Requirements") {
                TileLabel(title: "Supported firmware flashed on device", systemImage: "cpu", tint: .nordicLake)
                
                TileLabel(title: "Device powered ON", systemImage: "bolt.fill", tint: .nordicSun)
                
                TileLabel(title: "Device in advertising range", systemImage: "wave.3.up", tint: .nordicPower)
            }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen()
        .presentationBackground {
            OceanBackground(showsTraces: false)
        }
        .presentationCornerRadius(34)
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
