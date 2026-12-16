//
//  ConnectedDevicesViewModel.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 11/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries
import iOS_BLE_Library_Mock
import Combine
import iOS_Bluetooth_Numbers_Database

// MARK: - ConnectedDevicesViewModel

@MainActor
@Observable
final class ConnectedDevicesViewModel {
    
    // MARK: ScannerState
    
    enum ScannerState {
        case scanning, unsupported, disabled, unauthorized
    }
    
    // MARK: Properties
    
    fileprivate(set) var devices: [ConnectedDevicesViewModel.ScanResult]
    var connectingDevice: ConnectedDevicesViewModel.ScanResult?
    fileprivate(set) var scannerState: ScannerState
    
    fileprivate(set) var connectedDevices: [Device]
    var selectedDevice: Device? {
        didSet {
            if let d = connectedDevices.first(where: { $0 == selectedDevice }) {
                print(d.name ?? "")
            } else {
                print("no selection")
            }
        }
    }
    
    var showUnexpectedDisconnectionAlert: Bool = false
    fileprivate(set) var unexpectedDisconnectionMessage: String = ""
    
    // MARK: Private Properties
    
    private let centralManager: CentralManager

    private var cancelledConnectionAttempts: Set<UUID> = []
    private var ongoingConnectionAttempts: Set<UUID> = []
    private var autoReconnectBlockedDevices: Set<UUID> = []
    private var deviceViewModels: [UUID: DeviceDetailsViewModel] = [:]
    private var discoveryTasks: [UUID: Task<Void, Never>] = [:]
    private var cancellables = Set<AnyCancellable>()
    private var scannerCancellables = Set<AnyCancellable>()
    private let seenAdvertisements = SeenAdvertisements()
    
    private let log = NordicLog(category: "ConnectedDevicesViewModel", subsystem: "com.nordicsemi.nrf-toolbox")

    // MARK: init
    
    init(centralManager: CentralManager, restoredPeripherals: CurrentValueSubject<[CBPeripheral], Never>? = nil) {
        self.centralManager = centralManager
        self.connectedDevices = []
        self.selectedDevice = nil
        self.devices = []
        self.connectingDevice = nil
        self.scannerState = .disabled
        observeStateChange()
        observeConnections()
        observeDisconnections()
        if let restoredPeripherals {
            observeRestoredPeripherals(restoredPeripherals)
        }
        log.debug("\(type(of: self)).\(#function)")
    }
}

extension ConnectedDevicesViewModel {
    
    // MARK: deviceViewModel(for:)
    
    func deviceViewModel(for deviceID: Device.ID) -> DeviceDetailsViewModel? {
        guard let deviceViewModel = deviceViewModels[deviceID] else {
            // Can return 'nil' after disconnect
            return nil
        }
        return deviceViewModel
    }
    
    // MARK: disconnectAndRemoveViewModel()
    
    func disconnectAndRemoveViewModel(_ device: Device) async throws {
        log.debug("\(type(of: self)).\(#function)")
        let deviceID = device.id
        log.info("Disconnecting from the device: \(device.logName)")
        guard let peripheral = centralManager.retrievePeripherals(withIdentifiers: [deviceID]).first else { return }
        guard let deviceViewModel = deviceViewModels[deviceID] else { return }
        
        await deviceViewModel.onDisconnect()
        if let i = connectedDevices.firstIndex(where: \.id, equals: deviceID) {
            let device = connectedDevices[i]
            connectedDevices[i].status = .userInitiatedDisconnection
            deviceViewModels[device.id]?.device = connectedDevices[i]
        }
        
        defer {
            clearViewModel(device)
        }
        
        guard peripheral.state != .disconnected else {
            log.info("Device already disconnected: \(device.logName)")
            return
        }
        
        do {
            _ = try await centralManager.cancelPeripheralConnection(peripheral).firstValue
        } catch {
            log.error(error.localizedDescription)
        }
    }
    
    // MARK: clearViewModel(:)

    func clearViewModel(_ device: Device) {
        log.debug("\(type(of: self)).\(#function)")
        connectedDevices.removeAll(where: { $0.id == device.id })
        discoveryTasks.removeValue(forKey: device.id)?.cancel()
        deviceViewModels.removeValue(forKey: device.id)?.tearDown()
        log.info("Device successfully removed: \(device.logName)")
    }

    // MARK: reconnect(:)

    func reconnect(_ device: Device, userInitiated: Bool = false) async {
        log.debug("\(type(of: self)).\(#function)")
        guard let peripheral = centralManager.retrievePeripherals(withIdentifiers: [device.id]).first else {
            if let i = connectedDevices.firstIndex(where: \.id, equals: device.id) {
                connectedDevices[i].status = .error(ConnectionError.connectionLost)
                deviceViewModels[device.id]?.device = connectedDevices[i]
            }
            return
        }

        guard ongoingConnectionAttempts.insert(device.id).inserted else {
            log.info("Reconnection already in progress, ignoring: \(device.logName)")
            return
        }

        defer { ongoingConnectionAttempts.remove(device.id) }

        log.info("Reconnecting to the device: \(device.logName)")
        autoReconnectBlockedDevices.insert(device.id)
        log.info("Auto reconnect blocked: \(device.logName)")

        if let i = connectedDevices.firstIndex(where: \.id, equals: device.id) {
            connectedDevices[i].status = .connecting
            deviceViewModels[device.id]?.device = connectedDevices[i]
            deviceViewModels[device.id]?.errors = ErrorsHolder()
            if userInitiated {
                deviceViewModels[device.id]?.prepareForManualReconnect()
            }
        }

        do {
            _ = try await centralManager.connect(peripheral)
                .timeout(.seconds(5), scheduler: DispatchQueue.main, customError: {
                    ConnectionError.reconnectionTimeout
                })
                .first()
                .firstValue
        } catch {
            log.error("\(#function) Error: \(error.localizedDescription)")

            cancelledConnectionAttempts.insert(peripheral.identifier)
            centralManager.centralManager.cancelPeripheralConnection(peripheral)
            if let i = connectedDevices.firstIndex(where: \.id, equals: device.id) {
                connectedDevices[i].status = .error(error)
                deviceViewModels[device.id]?.device = connectedDevices[i]
            }
        }
    }
}

extension ConnectedDevicesViewModel {
    
    // MARK: observeStateChange()
    
    private func observeStateChange() {
        log.debug("\(type(of: self)).\(#function)")
        centralManager.stateChannel
            .receive(on: DispatchQueue.main)
            .sink { [log, weak self] state in
                log.debug("BLE State changed to \(state).")
                switch state {
                case .poweredOff, .unauthorized, .unsupported:
                    log.error("Bluetooth is off.")
                    guard let self else { return }
                    for i in connectedDevices.indices {
                        let device = connectedDevices[i]
                        connectedDevices[i].status = .error(ConnectionError.bluetoothUnavailable)
                        deviceViewModels[device.id]?.device = connectedDevices[i]
                    }
                case .poweredOn:
                    log.info("Bluetooth is on.")
                default:
                    break
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: observeConnections()
    
    private func observeConnections() {
        log.debug("\(type(of: self)).\(#function)")
        centralManager.connectedPeripheralChannel
            .map { $0 } // Remove <Never> as $1
            .filter { $0.1 == nil } // No connection error
            .receive(on: DispatchQueue.main)
            .map { [weak self] (peripheral: CBPeripheral, error: Error?) -> Device in
                let device = self?.devices.first(where: \.id, isEqualsTo: peripheral.identifier)
                let advertisedServices = device?.services ?? Set<Service>()
                let name = device?.name ?? peripheral.name
                
                return Device(
                    name: name,
                    id: peripheral.identifier,
                    services: advertisedServices,
                    status: .connected
                )
            }
            .sink { [unowned self] device in
                handleConnection(device: device)
            }
            .store(in: &cancellables)
    }
    
    private func handleConnection(device: Device) {
        log.info("Connecting to the device: \(device.logName)")

        cancelledConnectionAttempts.remove(device.id)
        if let i = connectedDevices.firstIndex(where: \.id, equals: device.id) {
            connectedDevices[i] = device
        } else {
            connectedDevices.append(device)
        }

        if let peripheral = centralManager.retrievePeripherals(withIdentifiers: [device.id]).first {

            let previousViewModel = deviceViewModels[device.id]
            let isManualReconnect = previousViewModel?.isManualReconnect == true
            let previousServiceViewModels = previousViewModel?.screenState == .ready
                ? previousViewModel?.supportedServiceViewModels
                : nil
            discoveryTasks[device.id]?.cancel()
            deviceViewModels[device.id]?.tearDown()
            let viewModel = DeviceDetailsViewModel(
                cbPeripheral: peripheral,
                centralManager: centralManager,
                device: device,
                previousServiceViewModels: previousServiceViewModels
            )
            viewModel.isManualReconnect = isManualReconnect
            viewModel.validatesAdvertisedServices = previousViewModel == nil
            viewModel.previouslySupportedSMP = previousServiceViewModels != nil && previousViewModel?.supportsSMP == true
            deviceViewModels[device.id] = viewModel
            
            if autoReconnectBlockedDevices.insert(device.id).inserted {
                log.info("Auto reconnect blocked: \(device.logName)")
            }
            discoveryTasks[device.id] = Task {
                let services = await viewModel.discoverSupportedServices()
                guard !Task.isCancelled else { return }
                if let i = connectedDevices.firstIndex(where: \.id, equals: device.id) {
                    var connectedDevice = connectedDevices[i]
                    connectedDevice.services.formUnion(Set(services))
                    connectedDevices[i] = connectedDevice
                    deviceViewModels[device.id]?.device = connectedDevices[i]
                }
                guard viewModel.isInitialized else { return }
                if deviceViewModels[device.id] === viewModel, viewModel.peripheral.peripheral.state == .connected {
                    autoReconnectBlockedDevices.remove(device.id)
                    log.info("Auto reconnect unlocked: \(device.logName)")
                }
            }
        }
    }
    
    // MARK: observeRestoredPeripherals(:)
    
    private func observeRestoredPeripherals(_ subject: CurrentValueSubject<[CBPeripheral], Never>) {
        subject
            .filter { !$0.isEmpty }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peripherals in
                guard let self else { return }
                for peripheral in peripherals {
                    log.info("Restored peripheral: \(peripheral.identifier)")
                    switch peripheral.state {
                    case .connected:
                        handleConnection(device: Device(
                            name: peripheral.name,
                            id: peripheral.identifier,
                            services: [],
                            status: .connected
                        ))
                    case .connecting:
                        break
                    default:
                        Task { await self.reconnect(Device(
                            name: peripheral.name,
                            id: peripheral.identifier,
                            services: [],
                            status: .connecting
                        )) }
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: observeDisconnections()
    
    private func observeDisconnections() {
        log.debug("\(type(of: self)).\(#function)")
        centralManager.disconnectedPeripheralsChannel
            .receive(on: DispatchQueue.main)
            .sink { [unowned self] (peripheral, error) in
                if self.cancelledConnectionAttempts.remove(peripheral.identifier) != nil {
                    self.log.debug("Device already diconnected.")
                    return
                }

                guard let i = self.connectedDevices.firstIndex(where: \.id, equals: peripheral.identifier) else {
                    return
                }
                
                let disconnectedDevice = self.connectedDevices[i]
                self.log.debug("Disconnected Device Status: \(disconnectedDevice.status)")
                let isUserInitiated = disconnectedDevice.status.hashValue == Device.Status.userInitiatedDisconnection.hashValue
                let shouldAutoReconnect = !isUserInitiated
                    && (error as? CBError)?.code == .connectionTimeout
                    && self.centralManager.centralManager.state == .poweredOn
                    && !self.autoReconnectBlockedDevices.contains(peripheral.identifier)

                if let error {
                    if !shouldAutoReconnect {
                        let statusError: Error = (error as? CBError)?.code == .connectionTimeout
                            ? ConnectionError.connectionLost
                            : error
                        self.connectedDevices[i].status = .error(statusError)
                        deviceViewModels[disconnectedDevice.id]?.device = connectedDevices[i]
                    }
                } else {
                    self.connectedDevices.remove(at: i)
                }

                if !isUserInitiated, let error, (error as? CBError)?.code != .connectionTimeout {
                    self.log.info("Auto reconnect skipped, the device terminated the connection: \(disconnectedDevice.logName)")
                } else if !isUserInitiated, error != nil, self.autoReconnectBlockedDevices.contains(peripheral.identifier) {
                    self.log.info("Auto reconnect skipped, it is blocked: \(disconnectedDevice.logName)")
                }

                if shouldAutoReconnect {
                    self.log.info("Unexpected disconnection. Reconnecting to the device: \(disconnectedDevice.logName)")
                    Task { await self.reconnect(disconnectedDevice) }
                } else if !isUserInitiated {
                    self.showUnexpectedDisconnectionAlert = true
                    self.unexpectedDisconnectionMessage = "\(disconnectedDevice.name ?? "Unnamed Device") has disconnected."
                }
            }
            .store(in: &cancellables)
    }
}

// MARK: - ConnectionError

extension ConnectedDevicesViewModel {
    
    enum ConnectionError: LocalizedError {
        case bluetoothUnavailable
        case connectionTimeout
        case reconnectionTimeout
        case connectionLost
        case ongoingConnection
        
        var errorDescription: String? {
            switch self {
            case .bluetoothUnavailable:
                return "The connection was lost because Bluetooth was disabled."
            case .connectionTimeout:
                return "Timeout when attempting to connect."
            case .reconnectionTimeout:
                return "The device disconnected. Failed to reconnect."
            case .connectionLost:
                return "The connection to the device has been lost."
            case .ongoingConnection:
                return "Another connection is in progress."
            }
        }
    }
}

// MARK: - Scanner

extension ConnectedDevicesViewModel {
    
    // MARK: connect(to:)
    
    @MainActor
    func connect(to device: ConnectedDevicesViewModel.ScanResult) async -> Result<Void, Error> {
        log.debug("\(type(of: self)).\(#function)")
        if connectingDevice != nil {
            return Result.failure(ConnectionError.ongoingConnection)
        }
        
        connectingDevice = device
        if autoReconnectBlockedDevices.remove(device.id) != nil {
            log.info("Auto reconnect unlocked: \(device.id)")
        }

        // Get CBPeripheral's instance
        let peripheral = centralManager.retrievePeripherals(withIdentifiers: [device.id]).first!
        do {
            // `connect` method returns Publisher that sends connected CBPeripheral
            let connectedDevice = try await centralManager.connect(peripheral)
                .timeout(.seconds(2), scheduler: DispatchQueue.main, customError: {
                    return ConnectionError.connectionTimeout
                })
                .first()
                .firstValue
            log.debug("Connected to \(connectedDevice)")
        } catch let error {
            centralManager.centralManager.cancelPeripheralConnection(peripheral)
            return Result.failure(error)
        }
        return Result.success(Void())
    }
    
    @MainActor
    func handleError(result: Result<Void, Error>) {
        if case .failure(let error) = result {
            log.error("Error: \(error.localizedDescription)")
            self.unexpectedDisconnectionMessage = error.localizedDescription
            self.showUnexpectedDisconnectionAlert = true
        }
    }
    
    // MARK: setupManager()
    
    func setupManager() {
        log.debug("\(type(of: self)).\(#function)")
        guard scannerCancellables.isEmpty else { return }
        // Track state CBCentralManager's state changes
        centralManager.stateChannel
            .map { state -> ScannerState in
                switch state {
                case .poweredOff:
                    return .disabled
                case .unauthorized:
                    return .unauthorized
                case .unsupported:
                    return .unsupported
                default:
                    return .scanning
                }
            }
            .receive(on: DispatchQueue.main)
            .removeDuplicates()
            .sink(receiveValue: { [weak self] value in
                self?.scannerState = value
            })
            .store(in: &cancellables)
        
        guard centralManager.centralManager.state == .poweredOn else { return }
    }
    
    // MARK: startScanning()
    
    func startScanning() {
        log.debug("\(type(of: self)).\(#function)")
        Task {
            guard (try? await centralManager.isPoweredOn()) != nil else { return }

            centralManager.scanForPeripherals(withServices: nil)
                .handleEvents(receiveOutput: { [log, seenAdvertisements] result in
                    seenAdvertisements.logIfNew(id: result.peripheral.identifier,
                                                name: result.advertisementData.localName ?? result.name,
                                                advertisement: result.advertisementData, to: log)
                })
                .filter {
                    // Filter unconnectable devices
                    return $0.advertisementData.isConnectable == true
                }
                .map { result -> ConnectedDevicesViewModel.ScanResult in
                    ConnectedDevicesViewModel.ScanResult(
                        name: result.advertisementData.localName ?? result.name,
                        rssi: result.rssi.value,
                        id: result.peripheral.identifier,
                        services: result.advertisementData.serviceUUIDs?.compactMap { $0.uuidString } ?? []
                    )
                }
                .collect(.byTime(DispatchQueue.main, .milliseconds(200)))
                .sink { completion in
                    if case .failure(let error) = completion {
                        self.unexpectedDisconnectionMessage = error.localizedDescription
                    }
                } receiveValue: { results in
                    for result in results {
                        if let i = self.devices.firstIndex(where: \.id, equals: result.id) {
                            let existingDevice = self.devices[i]
                            self.devices[i] = existingDevice.extend(using: result)
                        } else {
                            self.devices.append(result)
                        }
                    }
                }
                .store(in: &scannerCancellables)
        }
    }
    
    // MARK: stopScanning()
    
    func stopScanning() {
        log.debug("\(type(of: self)).\(#function)")
        centralManager.stopScan()
        scannerCancellables.removeAll()
    }
    
    // MARK: refresh()
    
    func refresh() {
        stopScanning()
        devices.removeAll()
        setupManager()
        startScanning()
    }
}
