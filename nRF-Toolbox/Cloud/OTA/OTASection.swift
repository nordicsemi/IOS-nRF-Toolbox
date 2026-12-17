//
//  OTASection.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 29/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOSOtaLibrary
import iOS_Common_Libraries

struct OTASection: View {

    let viewModel: DeviceOTAViewModel
    let peripheral: UUID
    var isConnected = true

    var body: some View {
        OTAContent(
            state: viewModel.state,
            settledState: viewModel.settledState,
            installedVersion: viewModel.installedVersion,
            updatedFromVersion: viewModel.updatedFromVersion,
            updatedToVersion: viewModel.updatedToVersion,
            lastCheckedDate: showsLastCheckedDate ? viewModel.lastCheckedDate : nil,
            isConnected: isConnected,
            onCheck: {
                NordicAnalytics.logEvent(OTACheckEvent(supported: true))
                viewModel.checkForUpdate(peripheral: peripheral)
            },
            onInstall: { viewModel.install($0) },
            onCancel: { viewModel.cancel() }
        )
    }

    private var showsLastCheckedDate: Bool {
        if case .checking = viewModel.state { return true }
        return !viewModel.isBusy
    }
}

struct OTAContent: View {

    let state: DeviceOTAViewModel.State
    var settledState: DeviceOTAViewModel.State = .idle
    let installedVersion: String?
    let updatedFromVersion: String?
    let updatedToVersion: String?
    let lastCheckedDate: Date?
    let isConnected: Bool
    let onCheck: () -> Void
    let onInstall: (LatestReleaseInfo) -> Void
    let onCancel: () -> Void

    @State private var showsManualUpdateDialog = false

    var body: some View {
        Section {
            FirmwareStatusCard(
                phase: phase,
                title: statusTitle,
                installedVersion: installedVersion,
                newVersion: newVersion,
                progress: progress,
                step: step
            )

            content
        } header: {
            ServiceSectionHeader(title: "Firmware Update", appearance: .firmware)
        } footer: {
            if let lastCheckedDate {
                Text("Last checked \(lastCheckedDate.formatted(.relative(presentation: .named)))")
            }
        }
        .animation(.smooth, value: phase)
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .checking:
            recheckingContent
        case .idle where isChecking, .verifying, .updating:
            if case .updating = state {
                cancelButton
            }
        case .idle:
            checkButton(title: "Check for Updates", prominent: false)
        case .manualUpdate:
            CloudSecondaryButton(title: "Check for Updates", systemImage: "arrow.clockwise", tint: .indigo) {
                NordicAnalytics.logEvent(OTACheckEvent(supported: false))
                showsManualUpdateDialog = true
            }
            .disabled(!isConnected)
            // Attached to this row only. A modifier on the Section would be applied to every row of it.
            .manualUpdateDialog(isPresented: $showsManualUpdateDialog)
        case .upToDate:
            updatedBanner

            checkButton(title: "Check Again", prominent: false)
        case .available(let release):
            releaseNotes(release)

            CloudPrimaryButton(title: "Install \(release.version)", systemImage: "arrow.down.circle.fill", tint: .indigo) {
                onInstall(release)
            }
        case .downloading(let release):
            releaseNotes(release)

            cancelButton
        case .failed(let message):
            CloudErrorRow(message: message)

            checkButton(title: "Try Again", prominent: true)
        }
    }

    @ViewBuilder
    private var recheckingContent: some View {
        switch settledState {
        case .upToDate:
            updatedBanner

            checkButton(title: "Check Again", prominent: false, isWorking: true)
        case .failed(let message):
            CloudErrorRow(message: message)

            checkButton(title: "Try Again", prominent: true, isWorking: true)
        default:
            EmptyView()
        }
    }

    private func checkButton(title: String, prominent: Bool, isWorking: Bool = false) -> some View {
        Group {
            if prominent {
                CloudPrimaryButton(title: title, systemImage: "arrow.clockwise", tint: .indigo, isWorking: isWorking, action: onCheck)
            } else {
                CloudSecondaryButton(title: title, systemImage: "arrow.clockwise", tint: .indigo, isWorking: isWorking, action: onCheck)
            }
        }
        .disabled(!isConnected || isWorking)
    }

    private var cancelButton: some View {
        CloudSecondaryButton(title: "Cancel", systemImage: "xmark", tint: .nordicRed, action: onCancel)
    }

    @ViewBuilder
    private func releaseNotes(_ release: LatestReleaseInfo) -> some View {
        if !release.notes.trimmed.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Label("What's new", systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .labelStyle(TintedIconLabelStyle(tint: .indigo))
                Text(release.notes)
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .listRowSeparator(.hidden)
        }
    }

    @ViewBuilder
    private var updatedBanner: some View {
        if let to = updatedToVersion {
            let matches = installedVersion == to
            let text = matches
                ? "Updated from \(updatedFromVersion ?? "previous version") to \(to)"
                : "Update to \(to) was sent, but the device reports \(installedVersion ?? "an unknown version")"
            let tint: Color = matches ? .green : .nordicFall
            Label(text, systemImage: matches ? "checkmark.seal.fill" : "questionmark.circle.fill")
                .font(.subheadline)
                .labelStyle(TintedIconLabelStyle(tint: tint))
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .listRowSeparator(.hidden)
        }
    }

    private var isChecking: Bool {
        switch state {
        case .checking: true
        case .idle: isConnected
        default: false
        }
    }

    private var phase: OTAPhase {
        isChecking ? .checking : OTAPhase(state)
    }

    private var statusTitle: String {
        if case .available = state, phase == .available {
            return "Update available"
        }
        return phase.title
    }

    private var newVersion: String? {
        switch state {
        case .available(let release), .downloading(let release): release.version
        default: nil
        }
    }

    private var progress: Double? {
        if case .updating(_, let progress) = state { return progress }
        return nil
    }

    private var step: String? {
        switch state {
        case .downloading: "Downloading firmware…"
        case .updating(let step, _): step
        case .verifying: "Device is restarting. Reading the new version…"
        default: nil
        }
    }
}
