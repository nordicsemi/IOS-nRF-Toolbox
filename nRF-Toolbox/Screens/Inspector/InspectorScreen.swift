//
//  InspectorScreen.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 30/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - InspectorScreen

struct InspectorScreen: View {
    
    // MARK: Environment
    
    @Environment(DeviceDetailsViewModel.self) private var deviceViewModel: DeviceDetailsViewModel
    @Environment(ConnectedDevicesViewModel.self) private var connectedDevicesViewModel: ConnectedDevicesViewModel
    
    // MARK: Private Properties
    
    @Environment(\.dismiss) var dismiss
    
    // MARK: Properties
    
    private let device: Device
        
    private var deviceIsConnected: Bool {
        switch device.status {
        case .connected:
            return true
        default:
            return false
        }
    }
    
    // MARK: init
    
    init(_ device: Device) {
        self.device = device
    }
    
    // MARK: view
    
    var body: some View {
        List {
            Group {
            Section {
                InspectorHeader(name: device.name ?? "Unnamed Device", uuid: device.id.uuidString, isConnected: deviceIsConnected)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 4, trailing: 0))
            }
            
            Section("GATT") {
                NavigationLink {
                    AttributeTableScreen(deviceViewModel.attributeTable)
                } label: {
                    TileLabel(title: "Attribute Table", systemImage: "list.bullet.indent", tint: .nordicLake)
                }
            }
            
            if let deviceVM = connectedDevicesViewModel.deviceViewModel(for: device.id) {
                if let signalViewModel = deviceVM.signalViewModel {
                    Section {
                        SignalChart()
                            .environment(signalViewModel.environment)
                    }
                    .disabled(!deviceIsConnected)
                }
                
                if let batteryServiceViewModel = deviceVM.batteryServiceViewModel {
                    Section {
                        BatteryView()
                            .environment(batteryServiceViewModel)
                    }
                    .disabled(!deviceIsConnected)
                }
                
                if let deviceInfo = deviceVM.deviceInfo {
                    Section("Device Info") {
                        DeviceInformationView(deviceInfo)
                    }
                }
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
        .navigationTitle("Device Inspector")
        .navigationBarTitleDisplayMode(.inline)
        .presentationDragIndicator(.visible)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Label("Close", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                }
            }
        }
    }
}

private struct InspectorHeader: View {
    
    let name: String
    let uuid: String
    let isConnected: Bool
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color.nordicBlue.opacity(0.45), .clear], center: .center, startRadius: 4, endRadius: 60))
                    .frame(width: 120, height: 120)
                    .blur(radius: 8)
                IconTile(systemName: "cpu", tint: .nordicBlue, size: 60)
            }
            .frame(height: 84)
            
            Text(name)
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            
            HStack(spacing: 6) {
                PulseDot(tint: isConnected ? .green : .red, isActive: isConnected)
                Text(isConnected ? "Connected" : "Disconnected")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.inkMuted)
            }
            
            SilkscreenLabel(text: uuid)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }
}
