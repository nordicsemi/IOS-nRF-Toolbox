//
//  PeripheralScannerScreen.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 07/07/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_BLE_Library_Mock

// MARK: - PeripheralScannerScreen

struct PeripheralScannerScreen: View {
    
    // MARK: Properties
    
    @Environment(ConnectedDevicesViewModel.self) private var viewModel: ConnectedDevicesViewModel
    @Environment(NRFCloudViewModel.self) private var cloud: NRFCloudViewModel
    
    // MARK: view
    
    var body: some View {
        ZStack {
            switch viewModel.scannerState {
            case .disabled:
                StateViews.Disabled()
            case .scanning:
                if viewModel.devices.isEmpty && cloud.devices.isEmpty {
                    StateViews.EmptyResults()
                } else {
                    ScanResultList()
                }
            case .unsupported:
                StateViews.Unsupported()
            case .unauthorized:
                StateViews.Unauthorized()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(OceanBackground())
        .toolbarBackground(.hidden, for: .navigationBar)
        .oceanNavigationTitle("Scanner", systemImage: "dot.radiowaves.left.and.right")
        .refreshable {
            viewModel.refresh()
            await cloud.refresh()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.refresh()
                    Task { await cloud.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
        .onAppear {
            viewModel.refresh()
        }
        .task {
            await cloud.refresh()
        }
        .onDisappear {
            viewModel.stopScanning()
        }
    }
}
