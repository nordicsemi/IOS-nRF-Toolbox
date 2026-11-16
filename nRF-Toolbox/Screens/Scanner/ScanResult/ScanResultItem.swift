//
//  ScanResultItem.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 10/07/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries
import iOS_Bluetooth_Numbers_Database

// MARK: - ScanResultItem

struct ScanResultItem: View {
    
    // MARK: Properties
    
    private let name: String?
    private let services: Set<Service>
    private let inProgress: Bool
    private let isScanner: Bool
    private let hasSupportedServices: Bool
    private let rssi: Int?
    
    // MARK: init
    
    init(name: String?, services: Set<Service>, showProgress: Bool = false, isScanner: Bool = true, rssi: Int? = nil) {
        self.rssi = rssi
        self.name = name
        self.services = services
        self.inProgress = showProgress
        self.isScanner = isScanner
        self.hasSupportedServices = services.contains(where: \.isSupported)
    }
    
    // MARK: view
    
    var body: some View {
        HStack(spacing: 14) {
            GlyphTile(appearance: ServiceAppearance(services: services), size: 44)

            VStack(alignment: .leading, spacing: 6) {
                Text(name ?? "Unnamed Device")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(isScanner && name == nil ? .secondary : .primary)
                    .lineLimit(1)

                if hasSupportedServices {
                    ServiceBadgeGroup(services)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if inProgress {
                ProgressView()
                    .transition(.scale.combined(with: .opacity))
            } else if let rssi, rssi < 0 {
                SignalBars(rssi: rssi)
                    .transition(.opacity)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .animation(.snappy, value: inProgress)
    }
}
