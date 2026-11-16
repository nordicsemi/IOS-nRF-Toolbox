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
    
    // MARK: init
    
    init(name: String?, services: Set<Service>, showProgress: Bool = false, isScanner: Bool = true) {
        self.name = name
        self.services = services
        self.inProgress = showProgress
        self.isScanner = isScanner
        self.hasSupportedServices = services.contains(where: \.isSupported)
    }
    
    // MARK: view
    
    var body: some View {
        HStack(spacing: 12) {
            IconTile(systemName: "cpu", tint: isScanner ? .accentColor : .nordicLake, size: 36)

            VStack(alignment: .leading, spacing: 6) {
                Text(name ?? "Unnamed Device")
                    .font(.body.weight(.medium))
                    .foregroundStyle(isScanner && name == nil ? .secondary : .primary)
                    .lineLimit(1)

                if hasSupportedServices {
                    ServiceBadgeGroup(services)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if inProgress {
                ProgressView()
            } else if isScanner {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
