//
//  DeviceScreen.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 25/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - DeviceScreen

struct DeviceScreen: View {

    // MARK: Environment
    
    @Environment(\.dismiss) var dismiss
    
    @Environment(DeviceDetailsViewModel.self) private var deviceViewModel: DeviceDetailsViewModel
    @Environment(RootNavigationViewModel.self) var navigationViewModel: RootNavigationViewModel
    @Environment(ConnectedDevicesViewModel.self) private var connectedDevicesViewModel: ConnectedDevicesViewModel
    @Environment(NRFCloudViewModel.self) private var cloudViewModel: NRFCloudViewModel
    
    // MARK: Properties
    
    @State private var crashes = DeviceCrashesViewModel()
    @State private var ota = DeviceOTAViewModel()
    
    private let log = NordicLog(category: "DeviceScreen", subsystem: "com.nordicsemi.nrf-toolbox")
    
    // MARK: view

    var body: some View {
        @Bindable var deviceViewModel = deviceViewModel
        @Bindable var crashes = crashes
        List {
            Group {
            Section {
                DeviceHeroView()
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 4, trailing: 4))
            }
            
            switch deviceViewModel.screenState {
            case .disconnected:
                DeviceDisconnectedView()
                    .logAppearance("DeviceDisconnectedView", log)

                switch deviceViewModel.device.status {
                case .error(let error):
                    if (error as? ConnectedDevicesViewModel.ConnectionError) != .connectionLost {
                        Section("Error") {
                            Label(error.localizedDescription, systemImage: "exclamationmark.circle.fill")
                                .foregroundStyle(Color.nordicRed)
                                .logAppearance("Disconnected error label", log)
                        }
                    }
                    
                    Section {
                        Button {
                            reconnect()
                        } label: {
                            Label("Reconnect", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(PrimaryCapsuleButtonStyle())
                        .floatingActionRow()
                        .accessibilityIdentifier("reconnect_button")
                        .logAppearance("Reconnect button", log)
                    }
                default:
                    progressSection("Disconnected progress")
                }
            case .discovering:
                ServiceDiscoveryProgressView()
                    .logAppearance("ServiceDiscoveryProgressView", log)
            case .discoveryFailed:
                ServiceDiscoveryErrorView()
                    .logAppearance("ServiceDiscoveryErrorView", log)
                
                Section {
                    disconnectButton
                        .logAppearance("Disconnect button (discovery failed)", log)
                }
            case .ready:
                deviceViewModel.supportedServiceViews(afterObservability: crashesSection)
                    .disabled(deviceViewModel.device.status.hashValue != Device.Status.connected.hashValue)
                    .disabled(!deviceViewModel.isInitialized)
                    .logAppearance("Supported service views", log)
                
                if let error = deviceViewModel.errors.warning {
                    Section("Warning") {
                        Label(error.errorDescription ?? "An unknown problem has occurred.", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.nordicFall)
                            .logAppearance("Warning", log)
                    }
                }
                
                if let error = deviceViewModel.errors.error {
                    Section("Error") {
                        Label(error.errorDescription ?? "An unknown error has occurred.", systemImage: "xmark.octagon.fill")
                            .foregroundStyle(Color.nordicRed)
                            .logAppearance("Error", log)
                    }
                }
                
                Section("Device") {
                    NavigationStyledButton(title: "Open Inspector", systemImage: "info.circle.fill", tint: .nordicLake) {
                        deviceViewModel.showDeviceSheet = true
                    }
                    .logAppearance("Open Inspector button", log)
                    
                    DisclosureGroup {
                        Text("Turn off and on Bluetooth from Settings (not Control Center) to clear the cache.")
                            .foregroundStyle(Color.secondary)
                    } label: {
                        TileLabel(title: "Can't find your service?", systemImage: "questionmark", tint: .nordicFall)
                    }
                    .logAppearance("Troubleshooting", log)
                }
                
                Section {
                    switch deviceViewModel.device.status {
                    case .userInitiatedDisconnection, .connecting:
                        connectionProgress
                    case .connected where !deviceViewModel.isInitialized:
                        connectionProgress
                    case .connected:
                        disconnectButton
                            .logAppearance("Disconnect button", log)
                    case .error(let error):
                        Label(error.localizedDescription, systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(Color.nordicRed)
                            .logAppearance("Connection error label", log)
                    }
                }
            }
        }
        .task {
            log.debug("DeviceScreen.task()")
            connectedDevicesViewModel.selectedDevice = deviceViewModel.device
        }
        .onDisappear {
            log.debug("DeviceScreen.onDisappear()")
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen(glow: ServiceAppearance(services: deviceViewModel.device.services).color)
        .oceanNavigationTitle(deviceViewModel.device.name ?? "Unnamed", systemImage: ServiceAppearance(services: deviceViewModel.device.services).symbol, tint: ServiceAppearance(services: deviceViewModel.device.services).color.mix(with: .white, by: 0.3))
        .animation(.smooth, value: deviceViewModel.isInitialized)
        .sensoryFeedback(.success, trigger: deviceViewModel.isInitialized) { _, new in new }
        .task(id: crashLoadTrigger) {
            guard crashLoadTrigger.isConnected else { return }
            if deviceViewModel.supportsSMP {
                await crashes.resolveMemfaultIdentity(peripheral: deviceViewModel.id)
                if let serial = crashes.memfaultIdentity?.deviceSerialNumber {
                    cloudViewModel.remember(serial: serial, for: deviceViewModel.id)
                }
            }
            crashes.deviceConnected(identifiers: crashIdentifiers, cloud: cloudViewModel)
            if deviceViewModel.supportsSMP {
                ota.autoCheck(peripheral: deviceViewModel.id)
            }
        }
        .onChange(of: deviceViewModel.observabilityViewModel?.largeUploadsCompleted) { _, completed in
            guard let completed, completed > 0 else { return }
            log.info("Large Observability upload completed. Reloading crashes.")
            crashes.request(identifiers: crashIdentifiers, cloud: cloudViewModel, reason: "large upload completed")
        }
        .navigationDestination(isPresented: $crashes.showsAllCrashes) {
            CrashListScreen(viewModel: crashes)
        }
        .sheet(item: $crashes.selectedCrash) { crash in
            NavigationStack {
                CrashDetailScreen(crash: crash)
            }
            .oceanSheet()
        }
        .sheet(isPresented: $deviceViewModel.showDeviceSheet) {
            NavigationStack {
                InspectorScreen(deviceViewModel.device)
                    .navigationBarTitleDisplayMode(.inline)
            }
            .oceanSheet()
        }
        .onChange(of: connectedDevicesViewModel.connectedDevices) {
            guard connectedDevicesViewModel.connectedDevices.firstIndex(where: \.id, equals: deviceViewModel.device.id) == nil else { return }
            log.debug("Device \(deviceViewModel.device) not found in Connected Devices anymore. Dismissing.")
            dismiss()
        }
        .toolbar { LogsToolbarItem() }
    }
    
    // MARK: crashesSection
    
    private var crashesSection: some View {
        Group {
            if deviceViewModel.supportsSMP {
                OTASection(viewModel: ota, peripheral: deviceViewModel.id, isConnected: crashLoadTrigger.isConnected)
            }
            
            CrashesSection(viewModel: crashes, onRefresh: {
                crashes.request(identifiers: crashIdentifiers, cloud: cloudViewModel, reason: "manual refresh")
            }, onAddDevice: crashLoadTrigger.isConnected ? { await addDeviceToCloud() } : nil)
        }
    }
    
    private var crashIdentifiers: [String?] {
        [crashes.memfaultIdentity?.deviceSerialNumber] + baseIdentifiers
    }
    
    private var baseIdentifiers: [String?] {
        [deviceViewModel.deviceInfo?.serialNumber, deviceViewModel.device.name]
    }
    
    private func addDeviceToCloud() async {
        let identity = crashes.memfaultIdentity
        guard let serial = identity?.deviceSerialNumber.trimmed.nonEmpty
                ?? deviceViewModel.deviceInfo?.serialNumber?.trimmed.nonEmpty
                ?? deviceViewModel.device.name?.trimmed.nonEmpty else { return }
        let name = deviceViewModel.device.name?.trimmed.nonEmpty
        await crashes.addDevice(serial: serial,
                                hardwareVersion: identity?.hardwareVersion.trimmed.nonEmpty
                                    ?? deviceViewModel.deviceInfo?.hardwareRevision?.trimmed.nonEmpty ?? "unknown",
                                nickname: name == serial ? nil : name,
                                identifiers: crashIdentifiers, cloud: cloudViewModel)
    }
    
    private var crashLoadTrigger: CrashLoadTrigger {
        CrashLoadTrigger(identifiers: baseIdentifiers.compactMap { $0 },
                         isConnected: deviceViewModel.device.status.hashValue == Device.Status.connected.hashValue
                             && deviceViewModel.isInitialized)
    }
    
    private var disconnectButton: some View {
        Button(role: .destructive) {
            disconnect()
        } label: {
            Label("Disconnect", systemImage: "xmark.circle.fill")
        }
        .buttonStyle(GlassCapsuleButtonStyle(tint: .nordicRed))
        .floatingActionRow()
        .accessibilityIdentifier("disconnect_button")
    }
    
    // MARK: connectionProgress

    private var connectionProgress: some View {
        Section {
            ProgressView()
                .progressViewStyle(.circular)
                .centered()
                .id(UUID()) // This fix issue with loader not being displayed when appears for the second time.
                .logAppearance("Connection progress", log)
        }
    }

    // MARK: progressSection
    
    private func progressSection(_ name: String) -> some View {
        Section {
            ProgressView()
                .progressViewStyle(.circular)
                .centered()
                .id(UUID()) // This fix issue with loader not being displayed when appears for the second time.
                .logAppearance(name, log)
        }
    }
    
    // MARK: reconnect()
    
    func reconnect() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            Task { @MainActor in
                await connectedDevicesViewModel.reconnect(deviceViewModel.device, userInitiated: true)
            }
        }
    }
    
    // MARK: disconnect()
    
    func disconnect() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            Task { @MainActor in
                try await connectedDevicesViewModel.disconnectAndRemoveViewModel(deviceViewModel.device)
                dismiss()
            }
        }
    }
}

// MARK: - CrashLoadTrigger

private struct CrashLoadTrigger: Hashable {
    
    let identifiers: [String]
    let isConnected: Bool
}

// MARK: - logAppearance

private extension View {

    func logAppearance(_ name: String, _ log: NordicLog) -> some View {
        onAppear {
            log.debug("\(name) displayed.")
        }
    }
}
