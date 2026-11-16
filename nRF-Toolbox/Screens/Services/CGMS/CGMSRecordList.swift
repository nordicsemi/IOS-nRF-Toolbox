//
//  CGMSRecordList.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 8/4/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - CGMSRecordList

struct CGMSRecordList: View {
    
    // MARK: EnvironmentObject
    
    @Environment(CGMSViewModel.self) private var viewModel: CGMSViewModel
    
    // MARK: view
    
    var body: some View {
        List {
            Group {
                Section {
                    ForEach(viewModel.records, id: \.timeOffset) { value in
                        GlucoseMeasurementView(sequenceNumber: value.timeOffset,
                                               measurement: value.measurement,
                                               dateString: value.toStringDate())
                    }
                
                    if viewModel.inFlightRequest != nil {
                        ProgressView()
                            .tint(.nordicGlow)
                            .controlSize(.large)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                    } else if viewModel.records.isEmpty {
                        OceanEmptyState(symbol: "waveform.path", tint: .yellow, title: "No Records", message: "No Glucose Measurements have been received yet.", code: "Record Access · 0x2A52")
                    }
                } footer: {
                    HStack {
                        SilkscreenLabel(text: "\(viewModel.records.count) Records")
                        Spacer()
                        SilkscreenLabel(text: "RACP · 0x2A52")
                    }
                    .padding(.top, 4)
                }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen(glow: .yellow)
        .navigationTitle("Glucose Records")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await viewModel.requestRecords(.allRecords)
                    }
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .disabled(viewModel.inFlightRequest != nil)
            }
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
