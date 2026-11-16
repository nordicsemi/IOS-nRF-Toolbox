//
//  LogsSettingsScreen.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 08/01/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftData
import SwiftUI
import iOS_Common_Libraries

// MARK: - LogsScreen

struct LogsSettingsScreen: View {
    
    @Environment(LogsSettingsViewModel.self) var viewModel: LogsSettingsViewModel
    @Environment(AppViewModel.self) var appViewModel: AppViewModel
    @State private var isDeleteDialogShown = false

    var body: some View {
        @Bindable var appViewModel = appViewModel
        List {
            Section {
                Toggle(isOn: $appViewModel.logsSettings.isEnabled) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Logs collection")
                            
                            Text("Automatically save device logs.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        IconTile(systemName: "tray.and.arrow.down.fill")
                    }
                }
            } header: {
                Text("Configuration")
            }
            
            Section {
                HStack(alignment: .top, spacing: 12) {
                    IconTile(systemName: "exclamationmark.triangle.fill", tint: .nordicSun)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Disk space warning")
                            .font(.subheadline.weight(.semibold))
                        
                        Text("Logging can consume significant disk space over time and may impact performance. Logs will be automatically cleaned once they reach 100 000 records. It is recommended to clean the logs before performing any import task to ensure there is enough space available for new log entries.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
                .listRowBackground(Color.nordicSun.opacity(0.14))
            }
            
            let logsMeta = viewModel.logsMeta
            Section("Statistics") {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Number of records:")
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        let currentSize = (logsMeta != nil) ? "\(logsMeta!.count)" : "loading"
                        Text(currentSize)
                            .font(.body.monospacedDigit().weight(.semibold))
                    }
                    
                    ProgressView(value: Double(logsMeta?.count ?? 0), total: Double(logsMeta?.maxCount ?? 100))
                        .progressViewStyle(.linear)
                    
                    HStack {
                        Text("Used: \(logsMeta?.percentageUsed ?? 0)%")
                        
                        Spacer()
                        
                        Text("Free \(logsMeta?.percentageLeft ?? 100)%")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            
            Section("Actions") {
                ShareLink(
                    item: LogsTransfarable(),
                    preview: SharePreview(
                        "nRF Toolbox Logs",
                        image: Image("AppIconPreview")
                    )) {
                        TileLabel(title: "Share logs", systemImage: "square.and.arrow.up")
                    }
                    .disabled(viewModel.logs == nil)
                
                Button(role: .destructive) {
                    isDeleteDialogShown = true
                } label: {
                    TileLabel(title: "Clear All Logs", systemImage: "trash.fill", tint: .nordicRed)
                }
            }
        }
        .listStyle(.insetGrouped)
        .alert("Clear All Logs?", isPresented: $isDeleteDialogShown) {
            Button("Delete", role: .destructive) {
                appViewModel.clearLogs()
                isDeleteDialogShown = false
            }
            Button("Cancel", role: .cancel) {
                isDeleteDialogShown = false
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }
}
