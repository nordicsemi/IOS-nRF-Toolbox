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
        VStack(alignment: .leading, spacing: 6) {
            ScanResultItem(name: device.name ?? "Unnamed", services: device.services, isScanner: false)
            
            switch device.status {
            case .connected:
                StatusPill(text: "Connected", systemImage: "checkmark.circle.fill", tint: .nordicPower)
            case .connecting:
                StatusPill(text: "Connecting", systemImage: "ellipsis.circle.fill", tint: .nordicSun)
            case .userInitiatedDisconnection:
                StatusPill(text: "Disconnecting", systemImage: "ellipsis.circle.fill", tint: .nordicSun)
            case .error(let error):
                Label("Error: \(error.localizedDescription)", systemImage: "exclamationmark.circle.fill")
                    .foregroundStyle(Color.nordicRed)
                    .font(.caption)
            }
        }
    }
}
