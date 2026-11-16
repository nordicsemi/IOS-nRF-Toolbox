//
//  CrashListScreen.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 26/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

struct CrashListScreen: View {
    
    @Environment(NRFCloudViewModel.self) private var cloud
    
    let viewModel: DeviceCrashesViewModel
    
    private var crashes: [NRFCloudCrash] {
        guard let device = viewModel.cloudDevice,
              case .loaded(let items) = cloud.crashStates[device.id] else { return [] }
        return items
    }
    
    var body: some View {
        CrashListContent(crashes: crashes, isLoading: viewModel.isLoading) { crash in
            viewModel.selectedCrash = crash
        }
        .navigationTitle("Crashes")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct CrashListContent: View {
    
    let crashes: [NRFCloudCrash]
    let isLoading: Bool
    let onSelect: (NRFCloudCrash) -> Void
    
    private var groups: [(day: Date?, items: [NRFCloudCrash])] {
        let calendar = Calendar.current
        var order: [Date?] = []
        var buckets: [Date?: [NRFCloudCrash]] = [:]
        for crash in crashes {
            let day = crash.capturedDate.map { calendar.startOfDay(for: $0) }
            if buckets[day] == nil { order.append(day) }
            buckets[day, default: []].append(crash)
        }
        return order.map { ($0, buckets[$0] ?? []) }
    }
    
    var body: some View {
        List {
            Group {
                Section {
                    CrashHealthRow(count: crashes.count, latest: crashes.first?.capturedDate, isLoading: isLoading, onRefresh: nil)
                }
            
                ForEach(groups, id: \.day) { group in
                    Section {
                        ForEach(group.items) { crash in
                            CrashRow(crash: crash) {
                                onSelect(crash)
                            }
                        }
                    } header: {
                        Text(title(for: group.day))
                    }
                }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen()
        .overlay(alignment: .top) {
            if isLoading {
                ProgressView()
                    .padding(8)
                    .background(Color.glassFillStrong, in: Capsule())
            }
        }
        .animation(.snappy, value: crashes)
    }
    
    private func title(for day: Date?) -> String {
        guard let day else { return "Unknown date" }
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return "Today" }
        if calendar.isDateInYesterday(day) { return "Yesterday" }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }
}
