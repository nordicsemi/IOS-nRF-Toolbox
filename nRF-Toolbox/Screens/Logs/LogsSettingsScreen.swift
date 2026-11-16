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
            Group {
            Section {
                LogsUsageHero(count: viewModel.logsMeta?.count, maxCount: viewModel.logsMeta?.maxCount ?? 100,
                              used: viewModel.logsMeta?.percentageUsed ?? 0, free: viewModel.logsMeta?.percentageLeft ?? 100)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 4, trailing: 0))
            }
            
            Section {
                Toggle(isOn: $appViewModel.logsSettings.isEnabled) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Logs collection")
                                .foregroundStyle(.white)
                            
                            Text("Automatically save device logs.")
                                .font(.caption)
                                .foregroundStyle(Color.inkMuted)
                        }
                    } icon: {
                        IconTile(systemName: "tray.and.arrow.down.fill")
                    }
                }
                .tint(Color.nordicBlue)
            } header: {
                Text("Configuration")
            }
            
            Section {
                HStack(alignment: .top, spacing: 12) {
                    IconTile(systemName: "exclamationmark.triangle.fill", tint: .nordicSun)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Disk space warning")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.nordicSand)
                        
                        Text("Logging can consume significant disk space over time and may impact performance. Logs will be automatically cleaned once they reach 100 000 records. It is recommended to clean the logs before performing any import task to ensure there is enough space available for new log entries.")
                            .font(.footnote)
                            .foregroundStyle(Color.inkMuted)
                    }
                }
                .padding(.vertical, 4)
                .listRowBackground(Color.nordicSun.opacity(0.12))
            }
            
            Section("Actions") {
                ShareLink(
                    item: LogsTransfarable(),
                    preview: SharePreview(
                        "nRF Toolbox Logs",
                        image: Image("AppIconPreview")
                    )) {
                        TileLabel(title: "Share logs", systemImage: "square.and.arrow.up")
                            .foregroundStyle(.white)
                    }
                    .disabled(viewModel.logs == nil)
                
                Button(role: .destructive) {
                    isDeleteDialogShown = true
                } label: {
                    TileLabel(title: "Clear All Logs", systemImage: "trash.fill", tint: .nordicRed)
                        .foregroundStyle(Color.nordicRed.mix(with: .white, by: 0.25))
                }
            }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen()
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

private struct LogsUsageHero: View {
    
    let count: Int?
    let maxCount: Int
    let used: Int
    let free: Int
    
    private var fraction: Double {
        guard let count, maxCount > 0 else { return 0 }
        return min(Double(count) / Double(maxCount), 1)
    }
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: max(fraction, 0.005))
                    .stroke(
                        AngularGradient(colors: [Color.nordicBlue, Color.nordicGlow], center: .center),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .shadow(color: Color.nordicGlow.opacity(0.6), radius: 8)
                VStack(spacing: 0) {
                    Text(count.map { "\($0)" } ?? "—")
                        .font(.system(size: 34, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .contentTransition(.numericText(value: Double(count ?? 0)))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text("records")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.inkMuted)
                }
                .padding(.horizontal, 18)
            }
            .frame(width: 150, height: 150)
            
            HStack(spacing: 20) {
                VStack(spacing: 2) {
                    Text("Used: \(used)%")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                }
                Rectangle()
                    .fill(Color.glassStroke)
                    .frame(width: 0.75, height: 16)
                Text("Free \(free)%")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.inkMuted)
            }
            
            SilkscreenLabel(text: "Capacity \(maxCount) records · SwiftData")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .animation(.smooth, value: fraction)
    }
}
