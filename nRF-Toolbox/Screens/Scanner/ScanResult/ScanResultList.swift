//
//  ScanResultList.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 10/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - ScanResultList

struct ScanResultList: View {
    
    // MARK: Environment
    
    @Environment(ConnectedDevicesViewModel.self) private var viewModel: ConnectedDevicesViewModel
    @Environment(RootNavigationViewModel.self) private var rootViewModel: RootNavigationViewModel
    // @Environment(NRFCloudViewModel.self) private var cloud: NRFCloudViewModel
    @Environment(\.dismiss) var dismiss

    private let log = NordicLog(category: "ScanResultList", subsystem: "com.nordicsemi.nrf-toolbox")

    // MARK: view

    var body: some View {
        // let groups = cloud.group(viewModel.devices)
        // let ordered = groups.inRange + groups.other
        let ordered = viewModel.devices
        List {
            Group {
            Section {
                ScannerHeroView(count: viewModel.devices.count)
            }
            .listSectionSpacing(.compact)
            
            // if cloud.isConfigured {
                // Section {
                    // TileLabel(title: "\(groups.inRangeCloudCount) of \(cloud.devices.count) nRF Cloud devices in range",
                              // systemImage: "cloud.fill", tint: .nordicLake)
                    
                    // if let errorMessage = cloud.errorMessage {
                        // Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            // .foregroundStyle(Color.nordicRed)
                    // }
                // }
            // }
            
            // if !groups.inRange.isEmpty {
                // Section("nRF Cloud - online devices") {
                    // ForEach(groups.inRange) { device in
                        // deviceRow(device, index: ordered.firstIndex(where: { $0.id == device.id }) ?? 0)
                    // }
                // }
            // }
            
            Section {
                // ForEach(groups.other) { device in
                ForEach(ordered) { device in
                    deviceRow(device, index: ordered.firstIndex(where: { $0.id == device.id }) ?? 0)
                }

            // } header: {
                // if cloud.isConfigured {
                    // Text("Other Devices")
                // }
            } footer: {
                Label("Tap a device to connect", systemImage: "hand.tap.fill")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 4)
            }
            
            // if !groups.offline.isEmpty {
                // Section("nRF Cloud - offline devices") {
                    // ForEach(groups.offline) { device in
                        // HStack(spacing: 14) {
                            // GlyphTile(appearance: ServiceAppearance(symbol: "icloud.slash.fill", color: .nordicMiddleGrey), size: 44)
                            
                            // VStack(alignment: .leading, spacing: 2) {
                                // Text(device.displayName)
                                
                                // if device.displayName != device.id {
                                    // Text(device.id)
                                        // .font(.caption)
                                        // .foregroundStyle(.tertiary)
                                // }
                            // }
                        // }
                        // .foregroundStyle(.secondary)
                        // .padding(.vertical, 4)
                    // }
                // }
            // }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanListStyle()
        .animation(.snappy, value: viewModel.devices.map(\.id))
        .sensoryFeedback(.success, trigger: viewModel.connectedDevices.count) { old, new in new > old }
    }
    
    private func deviceRow(_ device: ConnectedDevicesViewModel.ScanResult, index: Int) -> some View {
        Button {
            Task {
                let result = await viewModel.connect(to: device)

                if case .success = result {
                    await navigateToConnectedDevice(id: device.id)
                } else {
                    dismiss() // Dismiss first before showing error.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        viewModel.handleError(result: result)
                    }
                }
                
                viewModel.connectingDevice = nil
            }
        } label: {
            ScanResultItem(name: device.name, services: device.services,
                           showProgress: viewModel.connectingDevice == device, rssi: device.rssi)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("scanner_item_\(index)")
    }

    private enum SetupOutcome {
        case pending(seen: Bool)
        case ready(Device)
        case failed
    }

    private func navigateToConnectedDevice(id: UUID) async {
        let (changes, continuation) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
        defer { continuation.finish() }
        var iterator = changes.makeAsyncIterator()
        var seen = false

        while true {
            let outcome = withObservationTracking {
                setupOutcome(for: id, seen: seen)
            } onChange: {
                continuation.yield()
            }

            switch outcome {
            case .ready(let device):
                rootViewModel.selectedCategory = RootNavigationView.MenuCategory.device(device)
                return
            case .failed:
                log.error("Device disconnected before service discovery completed for id: \(id)")
                return
            case .pending(let isSeen):
                seen = isSeen
                guard await iterator.next() != nil else { return }
            }
        }
    }

    private func setupOutcome(for id: UUID, seen: Bool) -> SetupOutcome {
        guard let device = viewModel.connectedDevices.first(where: { $0.id == id }) else {
            return seen ? .failed : .pending(seen: false)
        }
        switch device.status {
        case .error, .userInitiatedDisconnection:
            return .failed
        case .connected, .connecting:
            break
        }
        if let deviceViewModel = viewModel.deviceViewModel(for: id),
           deviceViewModel.isInitialized || deviceViewModel.errors.error != nil {
            return .ready(device)
        }
        return .pending(seen: true)
    }
}
