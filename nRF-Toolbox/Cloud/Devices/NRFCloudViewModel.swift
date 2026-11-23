//
//  NRFCloudViewModel.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 26/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import Foundation
import iOS_Common_Libraries

@MainActor
@Observable
final class NRFCloudViewModel {
    
    struct Grouping {
        let inRange: [ConnectedDevicesViewModel.ScanResult]
        let other: [ConnectedDevicesViewModel.ScanResult]
        let offline: [NRFCloudDevice]
        let inRangeCloudCount: Int
    }
    
    struct CrashPaging: Equatable {
        var lastPage: Int
        var hasMore: Bool
        var totalCount: Int?
        var isExpanded = false
        var isLoadingMore = false
        var errorMessage: String?
    }
    
    enum LoadState<Value: Equatable>: Equatable {
        case loading
        case loaded(Value)
        case failed(String)
    }
    
    private(set) var devices: [NRFCloudDevice] = []
    private(set) var crashStates: [String: LoadState<[NRFCloudCrash]>] = [:]
    private(set) var crashPaging: [String: CrashPaging] = [:]
    private(set) var rebootStates: [String: LoadState<[NRFCloudReboot]>] = [:]
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var selection: NRFCloudSelection?
    private(set) var organizations: [NRFCloudOrganization] = []
    private(set) var projects: [NRFCloudProject] = []
    private(set) var isLoadingProjects = false
    private(set) var projectsErrorMessage: String?
    
    var isConfigured: Bool {
        identity.isSignedIn && selection != nil
    }
    
    @ObservationIgnored private var lastGroupingSignature = ""
    private var knownSerials: [String: String] = UserDefaults.standard.dictionary(forKey: "nrfcloud.knownSerials") as? [String: String] ?? [:]
    
    private let identity: NordicIdentityRepository
    private let repository: NRFCloudRepository
    private let log = NordicLog.cloud("NRFCloudViewModel")
    
    init(identity: NordicIdentityRepository) {
        self.identity = identity
        repository = NRFCloudRepository(identity: identity)
        selection = repository.selection
    }
    
    func start() async {
        guard identity.isSignedIn else { return }
        async let devicesLoad: () = refresh()
        async let projectsLoad: () = loadOrganizations()
        _ = await (devicesLoad, projectsLoad)
    }
    
    func didSignIn() async {
        guard identity.isSignedIn else { return }
        resetData()
        await loadOrganizations()
        await refresh()
    }
    
    func didSignOut() {
        repository.reset()
        organizations = []
        projects = []
        resetData()
        select(nil)
    }
    
    func loadOrganizations() async {
        guard identity.isSignedIn, !isLoadingProjects else { return }
        isLoadingProjects = true
        projectsErrorMessage = nil
        defer { isLoadingProjects = false }
        do {
            let loaded = try await repository.listOrganizations()
            organizations = loaded
            let slug = selection?.organization ?? loaded.first?.slug
            if let slug {
                projects = try await repository.listProjects(organization: slug)
                if selection == nil, projects.count == 1, let project = projects.first {
                    selectProject(organization: slug, project: project.slug)
                }
            }
        } catch {
            log.error("Loading organizations failed: \(error.localizedDescription)")
            projectsErrorMessage = error.localizedDescription
        }
    }
    
    func loadProjects(organization: String) async {
        isLoadingProjects = true
        projectsErrorMessage = nil
        defer { isLoadingProjects = false }
        do {
            projects = try await repository.listProjects(organization: organization)
        } catch {
            log.error("Loading projects failed: \(error.localizedDescription)")
            projectsErrorMessage = error.localizedDescription
        }
    }
    
    func selectProject(organization: String, project: String) {
        let newSelection = NRFCloudSelection(organization: organization, project: project)
        guard newSelection != selection else { return }
        log.info("Selected project \(organization)/\(project)")
        resetData()
        select(newSelection)
        Task { await refresh() }
    }
    
    func refresh() async {
        guard identity.isSignedIn, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            devices = try await repository.listDevices()
            errorMessage = nil
        } catch is CancellationError {
        } catch let error as URLError where error.code == .cancelled {
        } catch {
            log.error("Refreshing devices failed: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }
    }
    
    func remember(serial: String, for peripheral: UUID) {
        let key = serial.trimmed.lowercased()
        guard !key.isEmpty, knownSerials[peripheral.uuidString] != key else { return }
        knownSerials[peripheral.uuidString] = key
        UserDefaults.standard.set(knownSerials, forKey: "nrfcloud.knownSerials")
        log.info("Remembered serial \(key) for peripheral \(peripheral.uuidString)")
    }
    
    private func matchKeys(of scanResult: ConnectedDevicesViewModel.ScanResult) -> Set<String> {
        Set([scanResult.name, knownSerials[scanResult.id.uuidString]].compactMap { $0?.trimmed.lowercased() }.filter { !$0.isEmpty })
    }
    
    func cloudDevice(matching identifiers: [String?]) -> NRFCloudDevice? {
        let keys = Set(identifiers.compactMap { $0?.trimmed.lowercased() }.filter { !$0.isEmpty })
        let match = devices.first { !$0.matchKeys.isDisjoint(with: keys) }
        log.info("Matching \(keys.sorted()) against cloud devices: \(match.map { "found \($0.id)" } ?? "no match")")
        return match
    }
    
    private static let previewCrashCount = 1
    
    func loadCrashes(for device: NRFCloudDevice) async {
        Self.markLoading(&crashStates, deviceID: device.id)
        let expanded = crashPaging[device.id]?.isExpanded ?? false
        do {
            let page = try await repository.listCrashes(serial: device.id, page: 1, perPage: expanded ? NRFCloudService.crashesPerPage : Self.previewCrashCount)
            crashStates[device.id] = .loaded(Self.sortedByDate(page.crashes))
            crashPaging[device.id] = CrashPaging(lastPage: page.page, hasMore: page.hasMore, totalCount: page.totalCount, isExpanded: expanded)
        } catch {
            log.error("Loading crashes for \(device.id) failed: \(error.localizedDescription)")
            crashStates[device.id] = .failed(error.localizedDescription)
            crashPaging[device.id] = nil
        }
    }
    
    func expandCrashes(for device: NRFCloudDevice) async {
        guard case .loaded = crashStates[device.id],
              var paging = crashPaging[device.id], !paging.isExpanded, !paging.isLoadingMore else { return }
        paging.isLoadingMore = true
        paging.errorMessage = nil
        crashPaging[device.id] = paging
        do {
            let page = try await repository.listCrashes(serial: device.id, page: 1, perPage: NRFCloudService.crashesPerPage)
            crashStates[device.id] = .loaded(Self.sortedByDate(page.crashes))
            crashPaging[device.id] = CrashPaging(lastPage: page.page, hasMore: page.hasMore, totalCount: page.totalCount ?? paging.totalCount, isExpanded: true)
        } catch {
            log.error("Loading all crashes for \(device.id) failed: \(error.localizedDescription)")
            paging.isLoadingMore = false
            paging.errorMessage = error.localizedDescription
            crashPaging[device.id] = paging
        }
    }
    
    func loadMoreCrashes(for device: NRFCloudDevice) async {
        guard case .loaded(let loaded) = crashStates[device.id],
              var paging = crashPaging[device.id], paging.hasMore, !paging.isLoadingMore else { return }
        paging.isLoadingMore = true
        paging.errorMessage = nil
        crashPaging[device.id] = paging
        do {
            let page = try await repository.listCrashes(serial: device.id, page: paging.lastPage + 1, perPage: NRFCloudService.crashesPerPage)
            let knownIDs = Set(loaded.map(\.id))
            let merged = loaded + page.crashes.filter { !knownIDs.contains($0.id) }
            crashStates[device.id] = .loaded(Self.sortedByDate(merged))
            crashPaging[device.id] = CrashPaging(lastPage: page.page, hasMore: page.hasMore, totalCount: page.totalCount ?? paging.totalCount, isExpanded: true)
        } catch {
            log.error("Loading more crashes for \(device.id) failed: \(error.localizedDescription)")
            paging.isLoadingMore = false
            paging.errorMessage = error.localizedDescription
            crashPaging[device.id] = paging
        }
    }
    
    private static func sortedByDate(_ crashes: [NRFCloudCrash]) -> [NRFCloudCrash] {
        crashes.sorted { ($0.capturedDate ?? .distantPast) > ($1.capturedDate ?? .distantPast) }
    }
    
    func crashDetail(for crash: NRFCloudCrash) async throws -> NRFCloudCrashDetail {
        try await repository.crashDetail(traceID: crash.id)
    }
    
    func loadReboots(for device: NRFCloudDevice) async {
        Self.markLoading(&rebootStates, deviceID: device.id)
        rebootStates[device.id] = await loadState(kind: "reboots", deviceID: device.id) {
            let reboots = try await self.repository.listReboots(serial: device.id)
            return reboots.sorted { ($0.time ?? .distantPast) > ($1.time ?? .distantPast) }
        }
    }
    
    private static func markLoading<Item: Equatable>(_ states: inout [String: LoadState<[Item]>], deviceID: String) {
        if case .loaded = states[deviceID] { return }
        states[deviceID] = .loading
    }
    
    private func loadState<Item: Equatable>(
        kind: String,
        deviceID: String,
        _ fetch: () async throws -> [Item]
    ) async -> LoadState<[Item]> {
        do {
            return .loaded(try await fetch())
        } catch {
            log.error("Loading \(kind) for \(deviceID) failed: \(error.localizedDescription)")
            return .failed(error.localizedDescription)
        }
    }
    
    private func resetData() {
        devices = []
        crashStates = [:]
        crashPaging = [:]
        rebootStates = [:]
        errorMessage = nil
    }
    
    private func select(_ newSelection: NRFCloudSelection?) {
        selection = newSelection
        repository.selection = newSelection
    }
    
    func group(_ scanned: [ConnectedDevicesViewModel.ScanResult]) -> Grouping {
        guard isConfigured, !devices.isEmpty else {
            return Grouping(inRange: [], other: scanned, offline: [], inRangeCloudCount: 0)
        }
        let cloudKeys = devices.reduce(into: Set<String>()) { $0.formUnion($1.matchKeys) }
        let scannedNames = scanned.reduce(into: Set<String>()) { $0.formUnion(matchKeys(of: $1)) }
        let inRange = scanned.filter { !matchKeys(of: $0).isDisjoint(with: cloudKeys) }
        let other = scanned.filter { !inRange.contains($0) }
        let offline = devices.filter { $0.matchKeys.isDisjoint(with: scannedNames) }
        logGrouping(scanned: scanned, inRange: inRange, offline: offline)
        return Grouping(inRange: inRange, other: other, offline: offline,
                        inRangeCloudCount: devices.count - offline.count)
    }
    
    private func logGrouping(scanned: [ConnectedDevicesViewModel.ScanResult],
                             inRange: [ConnectedDevicesViewModel.ScanResult],
                             offline: [NRFCloudDevice]) {
        let scannedNames = scanned.map { $0.name ?? "<no name>" }.sorted()
        let signature = "\(scannedNames)|\(devices.map(\.id))"
        guard signature != lastGroupingSignature else { return }
        lastGroupingSignature = signature
        log.info("Cloud devices (\(devices.count)): \(devices.map { "\($0.id) [\($0.nickname ?? "no nickname")]" }.sorted().joined(separator: ", "))")
        log.info("Scanned names (\(scanned.count)): \(scannedNames.joined(separator: ", "))")
        log.info("Matched (\(inRange.count)): \(inRange.map { $0.name ?? "<no name>" }.joined(separator: ", "))")
        log.info("Offline (\(offline.count)): \(offline.map(\.id).joined(separator: ", "))")
    }
}
