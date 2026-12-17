//
//  DFUViewModel.swift
//  nRF-Toolbox
//
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import Combine
import CoreBluetoothMock
import iOS_BLE_Library_Mock
import iOS_Common_Libraries

// MARK: - CBUUID

extension CBUUID {

    static let legacyDFU = CBUUID(string: "00001530-1212-EFDE-1523-785FEABCD123")
    static let secureDFU = CBUUID(string: "FE59")
    static let experimentalButtonlessDFU = CBUUID(string: "8E400001-F315-4F60-9FB8-838830DAEA50")
}

// MARK: - DFUService

/// The DFU services of nRF5 devices. This app does not support them, the nRF DFU app does.
enum DFUService {

    case legacy
    case secure

    // MARK: init

    init?(uuid: CBUUID) {
        switch uuid {
        case .legacyDFU:
            self = .legacy
        case .secureDFU, .experimentalButtonlessDFU:
            self = .secure
        default:
            return nil
        }
    }

    // MARK: name

    var name: String {
        switch self {
        case .legacy:
            return "Legacy DFU"
        case .secure:
            return "Secure DFU"
        }
    }
}

// MARK: - DFUViewModel

/// Says that the DFU service of the device is not supported and points to the app which supports it.
final class DFUViewModel: SupportedServiceViewModel {

    // MARK: Properties

    let service: DFUService
    var errors: CurrentValueSubject<ErrorsHolder, Never> = CurrentValueSubject<ErrorsHolder, Never>(ErrorsHolder())

    // MARK: Private Properties

    private let log = NordicLog(category: "DFUViewModel", subsystem: "com.nordicsemi.nrf-toolbox")

    // MARK: init

    init(service: DFUService) {
        self.service = service
        log.debug("\(type(of: self)).\(#function)")
    }

    // MARK: deinit

    deinit {
        log.debug("\(type(of: self)).\(#function)")
    }

    // MARK: description

    var description: String {
        service.name
    }

    // MARK: attachedView

    var attachedView: any View {
        DFUView(service: service)
    }

    // MARK: onConnect() / onDisconnect()

    func onConnect() async { }

    func onDisconnect() { }
}
