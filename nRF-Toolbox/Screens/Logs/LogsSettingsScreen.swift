//
//  LogsSettingsScreen.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 08/01/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import LinkPresentation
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
                Button {
                    viewModel.exportLogs()
                } label: {
                    HStack {
                        TileLabel(title: viewModel.isExporting ? "Preparing logs…" : "Share logs", systemImage: "square.and.arrow.up")
                            .foregroundStyle(.white)
                        Spacer()
                        if viewModel.isExporting {
                            ProgressView()
                                .tint(.white)
                        }
                    }
                }
                .disabled(viewModel.logs == nil || viewModel.isExporting)
                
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
        .onChange(of: viewModel.exportedLogs?.id) {
            guard let exported = viewModel.exportedLogs else { return }
            viewModel.exportedLogs = nil
            LogsSharePresenter.present(exported.url)
        }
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

@MainActor
private enum LogsSharePresenter {
    
    static func present(_ url: URL) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first,
              var top = scene.keyWindow?.rootViewController else { return }
        while let presented = top.presentedViewController {
            top = presented
        }
        
        let controller = UIActivityViewController(activityItems: [LogsFileItem(url: url)], applicationActivities: nil)
        if let popover = controller.popoverPresentationController {
            popover.sourceView = top.view
            popover.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        top.present(controller, animated: true)
    }
}

private final class LogsFileItem: NSObject, UIActivityItemSource {
    
    let url: URL
    
    init(url: URL) {
        self.url = url
    }
    
    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        url
    }
    
    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        url
    }
    
    func activityViewController(_ activityViewController: UIActivityViewController, subjectForActivityType activityType: UIActivity.ActivityType?) -> String {
        "nRF Toolbox Logs"
    }
    
    func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = "nRF Toolbox Logs"
        if let icon = UIImage(named: "AppIconPreview") {
            metadata.iconProvider = NSItemProvider(object: icon)
        }
        return metadata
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
