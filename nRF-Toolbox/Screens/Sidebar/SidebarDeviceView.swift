//
//  ConnectedDeviceView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 2/12/24.
//  Copyright © 2024 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries
import iOS_Bluetooth_Numbers_Database

// MARK: - SidebarDeviceView

struct SidebarDeviceView: View {
    
    // MARK: Environment
    
    @Environment(ConnectedDevicesViewModel.self) var connectedDevicesViewModel: ConnectedDevicesViewModel
    
    // MARK: Properties
    
    private let device: Device
    
    // MARK: Init
    
    init(_ device: Device) {
        self.device = device
    }
    
    // MARK: view
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 0) {
                ScanResultItem(name: device.name ?? "Unnamed", services: device.services, isScanner: false)
                
                statusIndicator
                    .padding(.leading, 8)
            }
            
            if case .error(let error) = device.status {
                Text(error.localizedDescription)
                    .font(.caption)
                    .foregroundStyle(Color.nordicRed)
                    .padding(.leading, 58)
                    .padding(.bottom, 4)
            }
        }
    }
    
    @ViewBuilder
    private var statusIndicator: some View {
        switch device.status {
        case .connected:
            PulseDot(tint: .green)
                .accessibilityLabel("Connected")
        case .connecting, .userInitiatedDisconnection:
            ProgressView()
                .controlSize(.small)
        case .error:
            Image(systemName: "exclamationmark.triangle.fill")
                .symbolRenderingMode(.multicolor)
                .accessibilityLabel("Disconnected")
        }
    }
}
