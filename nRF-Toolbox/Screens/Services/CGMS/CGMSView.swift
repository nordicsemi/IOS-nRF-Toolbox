//
//  CGMSView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 1/4/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - CGMSView

struct CGMSView: View {
    
    // MARK: EnvironmentObject
    
    @Environment(CGMSViewModel.self) private var viewModel: CGMSViewModel
    
    // MARK: Properties
    
    @State private var mode: GlucoseView.ViewMode = .all
    
    // MARK: view
    
    var body: some View {
        switch mode {
        case .all:
            if viewModel.records.hasItems {
                CGMSAllRecordsChartView()
            } else {
                noDataView()
            }
        case .first:
            if let firstRecord = viewModel.firstRecord {
                GlucoseMeasurementView(sequenceNumber: firstRecord.timeOffset,
                                       measurement: firstRecord.measurement,
                                       dateString: firstRecord.toStringDate())
            } else {
                noDataView()
            }
        case .last:
            if let lastRecord = viewModel.lastRecord {
                GlucoseMeasurementView(sequenceNumber: lastRecord.timeOffset,
                                       measurement: lastRecord.measurement,
                                       dateString: lastRecord.toStringDate())
            } else {
                noDataView()
            }
        }
        
        InlinePicker(title: "Mode", systemImage: "square.on.square", selectedValue: $mode)
            .onChange(of: mode) {
                Task {
                    await viewModel.requestRecords(mode.recordOperator)
                }
            }
    }
    
    @ViewBuilder
    func noDataView() -> some View {
        if viewModel.inFlightRequest != nil {
            ProgressView()
                .tint(.nordicGlow)
                .controlSize(.large)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .listRowSeparator(.hidden)
        } else {
            OceanEmptyState(symbol: "waveform.path", tint: .yellow, title: "No Data", message: "No Continuous Glucose Measurement Data Available.", code: "CGM Measurement · 0x2AA7")
                .listRowSeparator(.hidden)
        }
    }
}

private struct OceanEmptyState: View {
    
    let symbol: String
    let tint: Color
    let title: LocalizedStringKey
    let message: LocalizedStringKey?
    var code: String?
    
    var body: some View {
        VStack(spacing: 10) {
            IconTile(systemName: symbol, tint: tint, size: 52)
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
            }
            if let code {
                SilkscreenLabel(text: code)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }
}
