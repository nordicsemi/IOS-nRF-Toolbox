//
//  StateViews.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 10/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import CoreBluetooth
import iOS_Common_Libraries

// MARK: - StateViews

struct StateViews {
    
    // MARK: Unsupported
    
    struct Unsupported: View {
        
        var body: some View {
            NoContentView(
                title: "Bluetooth is Unavailable",
                systemImage: "hand.thumbsdown",
                description: "It looks like your device doesn't support bluetooth"
            )
            .padding()
        }
    }
    
    // MARK: Unauthorized
    
    struct Unauthorized: View {
        
        var body: some View {
            VStack {
                NoContentView(
                    title: "No Permission Granted",
                    systemImage: "xmark.seal",
                    description: "Bluetooth is not authorized. Open settings and give access the application to use Bluetooth."
                )
                
                Button("Open Settings") {
                    guard let settingsURL = URL(string: "App-Prefs:root=General") else { return }
                    UIApplication.shared.open(settingsURL) { _ in
                        // No-op.
                    }
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
            }
            .padding()
        }
    }
    
    // MARK: Disabled
    
    struct Disabled: View {
        
        var body: some View {
            VStack {
                NoContentView(
                    title: "Bluetooth is Turned Off",
                    systemImage: "gear",
                    description: "It looks like Bluetooth is turnd off. You can turn it on in Settings."
                )
                Button("Open Settings") {
                    guard let settingsURL = URL(string: "App-Prefs:root=General") else { return }
                    UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
            }
            .padding()
        }
    }
    
    // MARK: EmptyResults
    
    struct EmptyResults: View {
        
        // MARK: view
        
        var body: some View {
            List {
                Section {
                    ScannerHeroView(count: 0)
                }
                Section {
                    ScanResultItem(
                        name: "Two Words",
                        services: [.heartRate, .runningSpeedAndCadence]
                    )
                    ScanResultItem(
                        name: "Three Words Name",
                        services: []
                    )
                    ScanResultItem(
                        name: "Two Words",
                        services: [.runningSpeedAndCadence]
                    )
                }
                .redacted(reason: .placeholder)
                .glassRows()
            }
            .listStyle(.insetGrouped)
            .oceanListStyle()
        }
    }
}
