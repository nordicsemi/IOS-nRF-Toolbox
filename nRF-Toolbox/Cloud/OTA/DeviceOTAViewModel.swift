//
//  DeviceOTAViewModel.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 29/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import Foundation
import iOSMcuManagerLibrary
import iOSOtaLibrary
import iOS_Common_Libraries

@MainActor
@Observable
final class DeviceOTAViewModel: NSObject {

    enum State {
        case idle
        case checking
        case upToDate
        case manualUpdate
        case available(LatestReleaseInfo)
        case downloading(LatestReleaseInfo)
        case updating(step: String, progress: Double?)
        case verifying
        case failed(String)
    }

    private static let verificationAttempts = 4
    private static let firstVerificationDelay: Duration = .seconds(4)
    private static let retryVerificationDelay: Duration = .seconds(3)

    private(set) var state: State = .idle {
        didSet {
            if !isBusy { settledState = state }
        }
    }
    private(set) var settledState: State = .idle
    private(set) var installedVersion: String?
    private(set) var updatedFromVersion: String?
    private(set) var updatedToVersion: String?
    private(set) var lastCheckedDate: Date?

    var isBusy: Bool {
        switch state {
        case .checking, .downloading, .updating, .verifying: true
        default: false
        }
    }

    @ObservationIgnored private var transport: McuMgrBleTransport?
    @ObservationIgnored private var upgradeManager: FirmwareUpgradeManager?
    @ObservationIgnored private var upgradeController: FirmwareUpgradeController?
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var pendingRelease: LatestReleaseInfo?
    @ObservationIgnored private var currentPeripheral: UUID?
    @ObservationIgnored private var hasAutoChecked = false
    @ObservationIgnored private var hasLoggedSMPProfile = false
    @ObservationIgnored private let otaManager = OTAManager()
    @ObservationIgnored private let log = NordicLog.cloud("DeviceOTAViewModel")

    func autoCheck(peripheral identifier: UUID) {
        guard !isBusy, !hasAutoChecked else { return }
        hasAutoChecked = true
        checkForUpdate(peripheral: identifier)
    }

    func checkForUpdate(peripheral identifier: UUID) {
        guard !isBusy else { return }
        currentPeripheral = identifier
        state = .checking
        task = Task { [weak self] in
            await self?.performCheck(peripheral: identifier)
        }
    }

    private func logSMPProfile(otaSupported: Bool) {
        guard !hasLoggedSMPProfile else { return }
        hasLoggedSMPProfile = true
        NordicAnalytics.logEvent(ProfileConnectedEvent(dfuType: .smp, otaSupported: otaSupported))
    }

    func install(_ release: LatestReleaseInfo) {
        guard !isBusy, let transport else { return }
        NordicAnalytics.logEvent(OTAUpdateEvent(result: .started))
        pendingRelease = release
        state = .downloading(release)
        task = Task { [weak self] in
            await self?.performInstall(release: release, transport: transport)
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        upgradeController?.cancel()
        if case .updating = state {
            return
        }
        state = .idle
    }

    func reset() {
        guard !isBusy else { return }
        state = .idle
    }

    private func performCheck(peripheral identifier: UUID) async {
        let transport = McuMgrBleTransport(identifier)
        self.transport = transport
        let deviceInfo: DeviceInfoToken
        do {
            log.info("Reading device info")
            deviceInfo = try await otaManager.getDeviceInfoToken(via: transport)
            logSMPProfile(otaSupported: true)
        } catch is CancellationError {
            state = .idle
            return
        } catch {
            log.error("Reading device info from Memfault Group failed: \(error.localizedDescription)")
            logSMPProfile(otaSupported: false)
            await fallBackToImageList(transport: transport, error: error)
            return
        }
        do {
            installedVersion = deviceInfo.currentVersion
            log.info("Installed firmware \(deviceInfo.currentVersion) (\(deviceInfo.softwareType), \(deviceInfo.hardwareVersion), serial \(deviceInfo.deviceSerialNumber))")
            let projectKey = try await otaManager.getProjectKey(via: transport)
            let release = try await otaManager.getLatestReleaseInfo(deviceInfo: deviceInfo, projectKey: projectKey)
            try Task.checkCancellation()
            log.info("Release \(release.version) is available")
            lastCheckedDate = Date()
            state = .available(release)
        } catch OTAManagerError.deviceIsUpToDate {
            lastCheckedDate = Date()
            state = .upToDate
        } catch is CancellationError {
            state = .idle
        } catch {
            log.error("Checking for update failed: \(error.localizedDescription)")
            state = .failed(error.localizedDescription)
        }
    }

    private func fallBackToImageList(transport: McuMgrBleTransport, error: Error) async {
        do {
            log.info("Reading image list")
            let response = try await ImageManager(transport: transport).list()
            try Task.checkCancellation()
            guard let slot = response.images?.first(where: \.active) else {
                state = .failed(error.localizedDescription)
                return
            }
            installedVersion = slot.version
            log.info("Installed firmware \(slot.version ?? "unknown") (image \(slot.image), slot \(slot.slot)). nRF Cloud OTA is not supported.")
            state = .manualUpdate
        } catch is CancellationError {
            state = .idle
        } catch {
            log.error("Reading image list failed: \(error.localizedDescription)")
            state = .failed(error.localizedDescription)
        }
    }

    private func performInstall(release: LatestReleaseInfo, transport: McuMgrBleTransport) async {
        do {
            guard let artifact = release.artifacts.first(where: { $0.type == "firmware" }) ?? release.artifacts.first else {
                throw OTAManagerError.invalidArtifactURL
            }
            let url = try await otaManager.download(artifact: artifact)
            try Task.checkCancellation()
            let package = try McuMgrPackage(from: url)
            let manager = FirmwareUpgradeManager(transport: transport, delegate: self)
            manager.logDelegate = self
            upgradeManager = manager
            state = .updating(step: "Starting", progress: nil)
            manager.start(package: package)
        } catch is CancellationError {
            state = .idle
        } catch {
            log.error("Installing update failed: \(error.localizedDescription)")
            NordicAnalytics.logEvent(OTAUpdateEvent(result: .failed))
            state = .failed(error.localizedDescription)
        }
    }

    private func verifyAfterUpdate() async {
        guard let peripheral = currentPeripheral else {
            state = .idle
            return
        }
        for attempt in 1...Self.verificationAttempts {
            try? await Task.sleep(for: attempt == 1 ? Self.firstVerificationDelay : Self.retryVerificationDelay)
            guard !Task.isCancelled else { return }
            state = .verifying
            await performCheck(peripheral: peripheral)
            if case .failed = state {
                log.info("Re-reading firmware version after the update failed (attempt \(attempt)). Retrying.")
                continue
            }
            NordicAnalytics.logEvent(OTAUpdateEvent(result: .success))
            return
        }
        NordicAnalytics.logEvent(OTAUpdateEvent(result: .failed))
    }

    private func finish(_ newState: State) {
        upgradeManager = nil
        upgradeController = nil
        state = newState
    }
}

extension DeviceOTAViewModel: FirmwareUpgradeDelegate {

    nonisolated func upgradeDidStart(controller: FirmwareUpgradeController) {
        Task { @MainActor in
            upgradeController = controller
        }
    }

    nonisolated func upgradeStateDidChange(from previousState: FirmwareUpgradeState, to newState: FirmwareUpgradeState) {
        Task { @MainActor in
            guard case .updating(_, let progress) = state else { return }
            state = .updating(step: newState.description.capitalized, progress: newState == .upload ? progress : nil)
        }
    }

    nonisolated func upgradeDidComplete() {
        Task { @MainActor in
            updatedFromVersion = installedVersion
            updatedToVersion = pendingRelease?.version
            finish(.verifying)
            task = Task { [weak self] in
                await self?.verifyAfterUpdate()
            }
        }
    }

    nonisolated func upgradeDidFail(inState state: FirmwareUpgradeState, with error: Error) {
        Task { @MainActor in
            NordicAnalytics.logEvent(OTAUpdateEvent(result: .failed))
            finish(.failed(error.localizedDescription))
        }
    }

    nonisolated func upgradeDidCancel(state: FirmwareUpgradeState) {
        Task { @MainActor in
            finish(.idle)
        }
    }

    nonisolated func uploadProgressDidChange(bytesSent: Int, imageSize: Int, timestamp: Date) {
        Task { @MainActor in
            guard case .updating(let step, _) = state, imageSize > 0 else { return }
            state = .updating(step: step, progress: Double(bytesSent) / Double(imageSize))
        }
    }
}

extension DeviceOTAViewModel: McuMgrLogDelegate {

    nonisolated func log(_ msg: String, ofCategory category: McuMgrLogCategory, atLevel level: McuMgrLogLevel) {
        let line = "[McuMgr \(category)] \(msg)"
        switch level {
        case .error, .warning:
            log.error("\(line)")
        default:
            log.info("\(line)")
        }
    }
}
