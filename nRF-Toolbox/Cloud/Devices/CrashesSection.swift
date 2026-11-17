//
//  CrashesSection.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 26/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

struct CrashesSection: View {
    
    private static let displayLimit = 20
    
    @Environment(NRFCloudViewModel.self) private var cloud
    
    let viewModel: DeviceCrashesViewModel
    let onRefresh: () -> Void
    let onAddDevice: (() async -> Void)?
    
    private var cloudDevice: NRFCloudDevice? {
        viewModel.cloudDevice
    }
    
    var body: some View {
        if cloud.isConfigured {
            Group {
                Section {
                    crashes
                } header: {
                    ServiceSectionHeader(title: "nRF Cloud Crashes", appearance: .crashes)
                }
                
                if DeviceCrashesViewModel.showsReboots {
                    Section {
                        reboots
                    } header: {
                        ServiceSectionHeader(title: "nRF Cloud Reboots", appearance: .reboots)
                    }
                }
            }
            .animation(.snappy, value: viewModel.isLoading)
        }
    }
    
    @ViewBuilder
    private var crashes: some View {
        if let cloudDevice {
            switch cloud.crashStates[cloudDevice.id] {
            case .none, .loading:
                CloudLoadingRow(text: "Downloading crashes…")
            case .failed(let message):
                failure(message) {
                    onRefresh()
                }
            case .loaded(let items):
                let total = cloud.crashPaging[cloudDevice.id]?.totalCount ?? items.count
                CrashHealthRow(count: total, latest: items.first?.capturedDate, isLoading: viewModel.isLoading, onRefresh: onRefresh)
                
                if let latest = items.first {
                    CrashRow(crash: latest) {
                        viewModel.selectedCrash = latest
                    }
                }
                
                if total > 1 {
                    NavigationStyledButton(title: "See all \(total) crashes", systemImage: "list.bullet.rectangle.fill", tint: .nordicRed) {
                        viewModel.showsAllCrashes = true
                    }
                }
            }
        } else {
            notRegistered
        }
    }
    
    @ViewBuilder
    private var reboots: some View {
        if let cloudDevice {
            switch cloud.rebootStates[cloudDevice.id] {
            case .none, .loading:
                CloudLoadingRow(text: "Downloading reboots…")
            case .failed(let message):
                failure(message) {
                    await cloud.loadReboots(for: cloudDevice)
                }
            case .loaded(let items):
                CrashHealthRow(count: items.count, latest: items.first?.time, noun: ("reboot", "reboots"), appearance: .reboots, isLoading: false, onRefresh: nil)
                
                ForEach(items.prefix(Self.displayLimit)) { reboot in
                    HStack(spacing: 14) {
                        GlyphTile(appearance: .reboots, size: 36)
                        ReportRow(title: reboot.reasonName, date: reboot.time, release: reboot.release)
                    }
                }
                
                overflow(items.count)
            }
        } else {
            notRegistered
        }
    }
    
    @ViewBuilder
    private var notRegistered: some View {
        if viewModel.lookupFinished {
            CloudUnregisteredRow(isLoading: viewModel.isLoading, onRefresh: onRefresh)
            
            if let onAddDevice {
                CloudPrimaryButton(title: "Add to Project", systemImage: "plus.circle.fill", isWorking: viewModel.isAddingDevice) {
                    Task { await onAddDevice() }
                }
                .disabled(viewModel.isAddingDevice)
            }
            
            if let error = viewModel.addDeviceError {
                CloudErrorRow(message: error)
            }
        } else {
            CloudLoadingRow(text: "Looking up device in nRF Cloud…")
        }
    }
    
    @ViewBuilder
    private func overflow(_ count: Int) -> some View {
        if count > Self.displayLimit {
            Text("and \(count - Self.displayLimit) older")
                .font(.footnote)
                .foregroundStyle(Color.inkMuted)
                .frame(maxWidth: .infinity)
        }
    }
    
    @ViewBuilder
    private func failure(_ message: String, retry: @escaping () async -> Void) -> some View {
        CloudErrorRow(message: message)
        
        CloudSecondaryButton(title: "Retry", systemImage: "arrow.clockwise") {
            Task { await retry() }
        }
    }
}
